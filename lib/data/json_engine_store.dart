import 'dart:convert';
import 'dart:io';

import '../domain/search_engine.dart';
import '../shared/atomic_write.dart';
import 'engine_collection_codec.dart';
import 'engine_store.dart';

/// [EngineStore] backed by a JSON file (`engines.json`).
///
/// Durability and safety guarantees:
/// - A missing file is an empty collection; the file and its directory are
///   only created on the first write.
/// - Writes go to `<file>.tmp` (flushed to disk), the current file is copied
///   to `<file>.bak`, then the temporary file is renamed over the original.
///   Rename is atomic on POSIX filesystems, so readers see either the old or
///   the new content, never a partial write.
/// - Updates are serialized inside the process with a queue, and across
///   processes with an exclusive advisory lock on `<file>.lock`. Each update
///   re-reads the file while holding the lock, so two running instances never
///   overwrite each other's changes.
/// - An unreadable or invalid file raises a [StorageException] and is never
///   overwritten.
final class JsonEngineStore implements EngineStore {
  JsonEngineStore(this.file, {this._now = DateTime.now});

  final File file;
  final DateTime Function() _now;

  File get _lockFile => File('${file.path}.lock');

  Future<void> _queueTail = Future<void>.value();

  @override
  Future<List<SearchEngine>> read() async {
    final List<int> bytes;
    try {
      bytes = await file.readAsBytes();
    } on PathNotFoundException {
      return const [];
    } on FileSystemException catch (e) {
      throw StorageReadException(file.path, e);
    }
    try {
      return EngineCollectionCodec.decode(utf8.decode(bytes));
    } on CollectionFormatException catch (e) {
      throw StorageFormatException(file.path, e);
    } on FormatException catch (e) {
      throw StorageFormatException(
        file.path,
        CollectionFormatException(
          CollectionFormatError.invalidJson,
          detail: e.message,
        ),
      );
    }
  }

  @override
  Future<List<SearchEngine>> update(
    List<SearchEngine> Function(List<SearchEngine> current) transform,
  ) => _serialized(
    () => _withFileLock(() async {
      final current = await read();
      final next = List<SearchEngine>.unmodifiable(
        transform(List.unmodifiable(current)),
      );
      await _write(next);
      return next;
    }),
  );

  @override
  Future<String?> moveAsideInvalid() => _serialized(
    () => _withFileLock(() async {
      try {
        await read();
        return null;
      } on StorageFormatException {
        // Invalid: move it aside below.
      }
      final stamp = _now().toUtc().toIso8601String().replaceAll(':', '-');
      final target = '${file.path}.invalid-$stamp';
      try {
        await file.rename(target);
      } on FileSystemException catch (e) {
        throw StorageWriteException(file.path, e);
      }
      return target;
    }),
  );

  Future<T> _serialized<T>(Future<T> Function() action) {
    final result = _queueTail.then((_) => action());
    _queueTail = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Future<T> _withFileLock<T>(Future<T> Function() action) async {
    final RandomAccessFile lock;
    try {
      await file.parent.create(recursive: true);
      lock = await _lockFile.open(mode: FileMode.append);
      await lock.lock(FileLock.blockingExclusive);
    } on FileSystemException catch (e) {
      throw StorageWriteException(file.path, e);
    }
    try {
      return await action();
    } finally {
      // The lock file is intentionally kept: deleting it would let another
      // process lock a different inode while this one still holds the old.
      await lock.unlock();
      await lock.close();
    }
  }

  Future<void> _write(List<SearchEngine> engines) async {
    try {
      await writeStringAtomically(file, EngineCollectionCodec.encode(engines));
    } on FileSystemException catch (e) {
      throw StorageWriteException(file.path, e);
    }
  }
}
