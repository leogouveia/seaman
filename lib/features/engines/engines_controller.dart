import 'package:flutter/foundation.dart';

import '../../data/engine_store.dart';
import '../../data/search_engine_repository.dart';
import '../../domain/engine_query.dart';
import '../../domain/import_plan.dart';
import '../../domain/search_engine.dart';
import '../../domain/search_engine_validator.dart';

sealed class EnginesState {
  const EnginesState();
}

final class EnginesLoading extends EnginesState {
  const EnginesLoading();
}

final class EnginesReady extends EnginesState {
  const EnginesReady(this.engines);

  final List<SearchEngine> engines;
}

/// The stored collection could not be loaded. Nothing can be changed until
/// the problem is resolved (retry, or move an invalid file aside).
final class EnginesLoadFailed extends EnginesState {
  const EnginesLoadFailed(this.error);

  final StorageException error;
}

sealed class OperationResult {
  const OperationResult();
}

final class OperationSucceeded extends OperationResult {
  const OperationSucceeded();
}

/// A failed operation. [error] is a [ValidationException],
/// [EngineNotFoundException], [ImportConflictException] or
/// [StorageException].
final class OperationFailed extends OperationResult {
  const OperationFailed(this.error);

  final Exception error;
}

/// State of the main window: the collection, the filter and sort order, and
/// whether a storage operation is running.
class EnginesController extends ChangeNotifier {
  EnginesController(this._repository);

  final SearchEngineRepository _repository;

  EnginesState _state = const EnginesLoading();
  String _filter = '';
  EngineSortOrder _sortOrder = EngineSortOrder.name;
  bool _busy = false;
  bool _disposed = false;
  List<SearchEngine>? _visibleCache;

  EnginesState get state => _state;
  String get filter => _filter;
  EngineSortOrder get sortOrder => _sortOrder;

  /// Whether a storage operation is in progress.
  bool get busy => _busy;

  /// All engines, in storage order; empty unless [state] is [EnginesReady].
  List<SearchEngine> get engines => switch (_state) {
    EnginesReady(:final engines) => engines,
    _ => const [],
  };

  /// [engines] filtered by [filter] and sorted by [sortOrder].
  List<SearchEngine> get visibleEngines =>
      _visibleCache ??= queryEngines(engines, text: _filter, order: _sortOrder);

  Future<void> load() async {
    _setState(const EnginesLoading());
    try {
      _setState(EnginesReady(await _repository.list()));
    } on StorageException catch (e) {
      _setState(EnginesLoadFailed(e));
    }
  }

  void setFilter(String value) {
    if (value == _filter) return;
    _filter = value;
    _visibleCache = null;
    _notify();
  }

  void setSortOrder(EngineSortOrder value) {
    if (value == _sortOrder) return;
    _sortOrder = value;
    _visibleCache = null;
    _notify();
  }

  Future<OperationResult> create(SearchEngineDraft draft) =>
      _mutate(() => _repository.create(draft));

  Future<OperationResult> update(String id, SearchEngineDraft draft) =>
      _mutate(() => _repository.update(id, draft));

  Future<OperationResult> delete(String id) =>
      _mutate(() => _repository.delete(id));

  /// Applies an import. On success also returns the counts of the import.
  Future<(OperationResult, ImportOutcome?)> applyImport(
    List<ImportItem> items,
  ) async {
    ImportOutcome? outcome;
    final result = await _mutate(() async {
      outcome = await _repository.applyImport(items);
      return outcome!.engines;
    });
    return (result, outcome);
  }

  /// Moves an invalid storage file aside and reloads. Returns the path the
  /// file was moved to, or `null` if there was nothing to move.
  Future<(OperationResult, String?)> moveAsideInvalidStorage() async {
    _setBusy(true);
    try {
      final movedTo = await _repository.moveAsideInvalidStorage();
      await load();
      return (const OperationSucceeded(), movedTo);
    } on StorageException catch (e) {
      return (OperationFailed(e), null);
    } finally {
      _setBusy(false);
    }
  }

  Future<OperationResult> _mutate(
    Future<List<SearchEngine>> Function() action,
  ) async {
    _setBusy(true);
    try {
      _setState(EnginesReady(await action()));
      return const OperationSucceeded();
    } on ValidationException catch (e) {
      return OperationFailed(e);
    } on ImportConflictException catch (e) {
      // The collection changed since the preview: show the current one so
      // the preview can be assessed again.
      await load();
      return OperationFailed(e);
    } on EngineNotFoundException catch (e) {
      // Removed elsewhere (another window): show the current collection.
      await load();
      return OperationFailed(e);
    } on StorageException catch (e) {
      if (e is! StorageWriteException) _setState(EnginesLoadFailed(e));
      return OperationFailed(e);
    } finally {
      _setBusy(false);
    }
  }

  void _setState(EnginesState state) {
    _state = state;
    _visibleCache = null;
    _notify();
  }

  void _setBusy(bool value) {
    _busy = value;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
