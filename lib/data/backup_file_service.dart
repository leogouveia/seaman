import 'dart:convert';
import 'dart:io';

import '../domain/search_engine.dart';
import '../shared/atomic_write.dart';
import 'engine_collection_codec.dart';

/// Upper bound for a backup file to import. A backup of thousands of engines
/// is well under a megabyte.
const maxBackupFileBytes = 16 * 1024 * 1024;

/// Reads and writes backups in the native collection format (see
/// `docs/format.md`), at locations chosen by the user.
class BackupFileService {
  const BackupFileService();

  Future<bool> exists(String path) => File(path).exists();

  /// Writes [engines] to [path] atomically. An existing file is kept as
  /// `<path>.bak`. Throws [BackupFileException].
  Future<void> write(String path, Iterable<SearchEngine> engines) async {
    try {
      await writeStringAtomically(
        File(path),
        EngineCollectionCodec.encode(engines),
      );
    } on FileSystemException catch (e) {
      throw BackupFileException(path, BackupFileError.unwritable, e);
    }
  }

  /// Throws [BackupFileException].
  Future<List<SearchEngine>> read(String path) async {
    final List<int> bytes;
    try {
      final file = File(path);
      if (await file.length() > maxBackupFileBytes) {
        throw BackupFileException(path, BackupFileError.tooLarge);
      }
      bytes = await file.readAsBytes();
    } on FileSystemException catch (e) {
      throw BackupFileException(path, BackupFileError.unreadable, e);
    }
    try {
      return EngineCollectionCodec.decode(utf8.decode(bytes));
    } on FormatException catch (e) {
      throw BackupFileException(path, BackupFileError.invalidContent, e);
    } on CollectionFormatException catch (e) {
      throw BackupFileException(path, BackupFileError.invalidContent, e);
    }
  }
}

enum BackupFileError { unreadable, tooLarge, invalidContent, unwritable }

final class BackupFileException implements Exception {
  const BackupFileException(this.path, this.error, [this.cause]);

  final String path;
  final BackupFileError error;

  /// For [BackupFileError.invalidContent], a [CollectionFormatException] or
  /// a [FormatException] (not UTF-8).
  final Exception? cause;

  @override
  String toString() => 'BackupFileException($path, ${error.name}: $cause)';
}
