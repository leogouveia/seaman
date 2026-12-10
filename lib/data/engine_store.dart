import '../domain/search_engine.dart';
import 'engine_collection_codec.dart';

/// Persistent storage for the engine collection.
abstract interface class EngineStore {
  /// Returns the persisted collection; an empty list when nothing has been
  /// stored yet.
  ///
  /// Throws a [StorageException] when the stored data cannot be read or is
  /// invalid. Invalid data is never replaced by an empty collection.
  Future<List<SearchEngine>> read();

  /// Applies [transform] to the latest persisted collection and stores the
  /// result as a single atomic operation, returning what was stored.
  ///
  /// Concurrent updates are serialized: [transform] always sees the result of
  /// the previous update. If [transform] throws, nothing is written and the
  /// error propagates unchanged.
  Future<List<SearchEngine>> update(
    List<SearchEngine> Function(List<SearchEngine> current) transform,
  );

  /// Moves invalid stored data out of the way so the collection can start
  /// over empty, returning where the data was moved to.
  ///
  /// Does nothing and returns `null` when the stored data is valid or absent,
  /// so valid data can never be discarded through this method.
  Future<String?> moveAsideInvalid();
}

/// Failure of the storage layer. [path] identifies the storage location for
/// diagnostics.
sealed class StorageException implements Exception {
  const StorageException(this.path);

  final String path;
}

/// The stored data could not be read (permissions, I/O error).
final class StorageReadException extends StorageException {
  const StorageReadException(super.path, this.cause);

  final Exception cause;

  @override
  String toString() => 'StorageReadException($path): $cause';
}

/// The stored data was read but is not a valid collection.
final class StorageFormatException extends StorageException {
  const StorageFormatException(super.path, this.cause);

  final CollectionFormatException cause;

  @override
  String toString() => 'StorageFormatException($path): $cause';
}

/// The collection could not be written. The previously stored data is left
/// intact.
final class StorageWriteException extends StorageException {
  const StorageWriteException(super.path, this.cause);

  final Exception cause;

  @override
  String toString() => 'StorageWriteException($path): $cause';
}
