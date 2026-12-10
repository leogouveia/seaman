import '../domain/id_generator.dart';
import '../domain/import_plan.dart';
import '../domain/search_engine.dart';
import '../domain/search_engine_validator.dart';
import 'engine_store.dart';

/// Thrown when a mutation targets an engine id that does not exist.
final class EngineNotFoundException implements Exception {
  const EngineNotFoundException(this.id);

  final String id;

  @override
  String toString() => 'EngineNotFoundException($id)';
}

/// CRUD operations over the engine collection.
///
/// Every mutation validates against the latest persisted state, inside the
/// store's atomic update, so business rules hold even with concurrent writers
/// and regardless of what the UI checked. Mutations return the full collection
/// as persisted, so callers can refresh without reading again.
final class SearchEngineRepository {
  SearchEngineRepository(this._store, {this._generateId = generateUuidV4});

  final EngineStore _store;
  final IdGenerator _generateId;

  Future<List<SearchEngine>> list() => _store.read();

  Future<SearchEngine?> findById(String id) async {
    for (final engine in await _store.read()) {
      if (engine.id == id) return engine;
    }
    return null;
  }

  /// Moves an invalid storage file aside so the collection can start empty.
  /// See [EngineStore.moveAsideInvalid].
  Future<String?> moveAsideInvalidStorage() => _store.moveAsideInvalid();

  /// Throws [ValidationException] if [draft] is invalid.
  Future<List<SearchEngine>> create(SearchEngineDraft draft) =>
      _store.update((current) {
        final normalized = _validated(draft, current, editingId: null);
        return [...current, normalized.toEngine(_uniqueId(current))];
      });

  /// Throws [EngineNotFoundException] if [id] does not exist and
  /// [ValidationException] if [draft] is invalid.
  Future<List<SearchEngine>> update(String id, SearchEngineDraft draft) =>
      _store.update((current) {
        final index = current.indexWhere((engine) => engine.id == id);
        if (index < 0) throw EngineNotFoundException(id);
        final normalized = _validated(draft, current, editingId: id);
        return [...current]..[index] = normalized.toEngine(id);
      });

  /// Throws [EngineNotFoundException] if [id] does not exist.
  Future<List<SearchEngine>> delete(String id) => _store.update((current) {
    if (!current.any((engine) => engine.id == id)) {
      throw EngineNotFoundException(id);
    }
    return [
      for (final engine in current)
        if (engine.id != id) engine,
    ];
  });

  /// Applies an import in a single atomic write, re-checking every item
  /// against the latest persisted collection. Throws
  /// [ImportConflictException] if an item cannot be applied (for example
  /// because another window changed the collection after the preview).
  Future<ImportOutcome> applyImport(List<ImportItem> items) async {
    late ImportOutcome outcome;
    await _store.update((current) {
      outcome = applyImportItems(current, items, generateId: _generateId);
      return outcome.engines;
    });
    return outcome;
  }

  static SearchEngineDraft _validated(
    SearchEngineDraft draft,
    List<SearchEngine> current, {
    required String? editingId,
  }) {
    final result = SearchEngineValidator.validate(
      draft,
      existing: current,
      editingId: editingId,
    );
    if (!result.isValid) throw ValidationException(result);
    return draft.normalized();
  }

  String _uniqueId(List<SearchEngine> current) {
    final taken = {for (final engine in current) engine.id};
    var id = _generateId();
    while (taken.contains(id)) {
      id = _generateId();
    }
    return id;
  }
}
