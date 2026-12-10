import 'package:seaman/data/engine_store.dart';
import 'package:seaman/domain/search_engine.dart';

/// [EngineStore] kept in memory, for tests that do not exercise the file
/// system.
///
/// Set [failNextWrite] to simulate a write failure, and [readFailure] to
/// simulate unreadable or invalid stored data (reads and updates throw it
/// until cleared or moved aside).
final class InMemoryEngineStore implements EngineStore {
  InMemoryEngineStore([Iterable<SearchEngine> initial = const []])
    : _engines = List.unmodifiable(initial);

  static const invalidMovedTo = '/memory/engines.json.invalid';

  List<SearchEngine> _engines;
  StorageException? failNextWrite;
  StorageException? readFailure;
  int writeCount = 0;

  List<SearchEngine> get engines => _engines;

  @override
  Future<List<SearchEngine>> read() async {
    final failure = readFailure;
    if (failure != null) throw failure;
    return _engines;
  }

  @override
  Future<List<SearchEngine>> update(
    List<SearchEngine> Function(List<SearchEngine> current) transform,
  ) async {
    final next = List<SearchEngine>.unmodifiable(transform(await read()));
    final failure = failNextWrite;
    if (failure != null) {
      failNextWrite = null;
      throw failure;
    }
    _engines = next;
    writeCount++;
    return next;
  }

  @override
  Future<String?> moveAsideInvalid() async {
    if (readFailure is! StorageFormatException) return null;
    readFailure = null;
    _engines = const [];
    return invalidMovedTo;
  }
}
