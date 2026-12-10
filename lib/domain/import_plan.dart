import 'alias.dart';
import 'id_generator.dart';
import 'search_engine.dart';
import 'search_engine_validator.dart';

/// What to do with one engine offered for import.
enum ImportAction {
  /// Add it as a new engine.
  create,

  /// Overwrite the existing engine that has the same alias, keeping that
  /// engine's id and position.
  replace,

  /// Leave it out.
  skip,
}

/// One engine offered for import and the action chosen for it.
final class ImportItem {
  const ImportItem({
    required this.draft,
    this.action = ImportAction.create,
    this.preferredId,
  });

  /// Values as they will be imported (after any edit made in the preview).
  final SearchEngineDraft draft;
  final ImportAction action;

  /// Id to use when the engine is created, if not already taken (used when
  /// restoring a backup). A new id is generated otherwise.
  final String? preferredId;

  bool get included => action != ImportAction.skip;

  ImportItem copyWith({SearchEngineDraft? draft, ImportAction? action}) =>
      ImportItem(
        draft: draft ?? this.draft,
        action: action ?? this.action,
        preferredId: preferredId,
      );
}

/// How an import item relates to the current collection. It depends only on
/// the item's values, not on its action.
sealed class ImportStatus {
  const ImportStatus();
}

/// No engine uses the alias.
final class ImportNew extends ImportStatus {
  const ImportNew();
}

/// An engine with the same alias and exactly the same values exists.
final class ImportIdentical extends ImportStatus {
  const ImportIdentical(this.existing);

  final SearchEngine existing;
}

/// An engine with the same alias (compared case-insensitively) but different
/// values exists.
final class ImportAliasConflict extends ImportStatus {
  const ImportAliasConflict(this.existing);

  final SearchEngine existing;
}

/// The values break a business rule (other than alias uniqueness).
final class ImportInvalid extends ImportStatus {
  const ImportInvalid(this.validation);

  final ValidationResult validation;
}

/// Why an included item cannot be applied with its current action.
enum ImportProblem {
  /// The values are invalid ([ImportInvalid]); fix them or skip the item.
  invalid,

  /// Created with an alias that an existing engine already uses; replace that
  /// engine, change the alias or skip the item.
  aliasInUse,

  /// Replace was chosen but no engine has the alias.
  nothingToReplace,

  /// An earlier included item has the same alias.
  duplicateInImport,
}

final class ImportAssessment {
  const ImportAssessment(this.status, this.problem);

  final ImportStatus status;

  /// `null` when the item can be applied as chosen (always for skipped
  /// items).
  final ImportProblem? problem;
}

/// The action an item gets when first shown: new engines are created,
/// everything else is skipped until the user decides otherwise.
ImportAction defaultImportAction(ImportStatus status) => switch (status) {
  ImportNew() => ImportAction.create,
  _ => ImportAction.skip,
};

/// An engine offered for import: its values and, when restoring a backup,
/// the id it had (see [ImportItem.preferredId]).
typedef ImportCandidate = ({SearchEngineDraft draft, String? preferredId});

/// Builds items for [candidates] with [defaultImportAction] against
/// [existing].
List<ImportItem> initialImportItems(
  Iterable<ImportCandidate> candidates,
  List<SearchEngine> existing,
) {
  final index = _AliasIndex(existing);
  return [
    for (final (:draft, :preferredId) in candidates)
      ImportItem(
        draft: draft,
        action: defaultImportAction(_status(draft, index)),
        preferredId: preferredId,
      ),
  ];
}

ImportStatus importStatus(
  SearchEngineDraft draft,
  List<SearchEngine> existing,
) => _status(draft, _AliasIndex(existing));

/// Existing engines by alias comparison key, so that assessing many items is
/// linear in the number of items and engines. The first engine wins if the
/// stored collection has duplicated aliases (possible in a hand-edited file).
extension type _AliasIndex._(Map<String, SearchEngine> _byKey) {
  _AliasIndex(List<SearchEngine> engines)
    : _byKey = {
        for (final engine in engines.reversed)
          AliasPolicy.comparisonKey(engine.alias): engine,
      };

  SearchEngine? operator [](String alias) =>
      _byKey[AliasPolicy.comparisonKey(alias)];
}

ImportStatus _status(SearchEngineDraft draft, _AliasIndex existing) {
  final validation = SearchEngineValidator.validate(draft, existing: const []);
  if (!validation.isValid) return ImportInvalid(validation);
  final normalized = draft.normalized();
  final engine = existing[normalized.alias];
  if (engine == null) return const ImportNew();
  return engine.toDraft() == normalized
      ? ImportIdentical(engine)
      : ImportAliasConflict(engine);
}

/// Assesses every item against [existing] and against the items before it.
List<ImportAssessment> assessImport(
  List<ImportItem> items,
  List<SearchEngine> existing,
) {
  final index = _AliasIndex(existing);
  final includedAliases = <String>{};
  return [
    for (final item in items)
      () {
        final status = _status(item.draft, index);
        if (!item.included) return ImportAssessment(status, null);
        final problem = switch ((status, item.action)) {
          (ImportInvalid(), _) => ImportProblem.invalid,
          (ImportIdentical() || ImportAliasConflict(), ImportAction.create) =>
            ImportProblem.aliasInUse,
          (ImportNew(), ImportAction.replace) => ImportProblem.nothingToReplace,
          _ => null,
        };
        final unique = includedAliases.add(
          AliasPolicy.comparisonKey(item.draft.alias),
        );
        return ImportAssessment(
          status,
          problem ?? (unique ? null : ImportProblem.duplicateInImport),
        );
      }(),
  ];
}

/// Result of [applyImportItems].
final class ImportOutcome {
  const ImportOutcome({
    required this.engines,
    required this.created,
    required this.replaced,
    required this.skipped,
  });

  /// The whole collection after the import.
  final List<SearchEngine> engines;
  final int created;
  final int replaced;
  final int skipped;
}

/// Thrown by [applyImportItems] when an item cannot be applied, typically because
/// the collection changed after the preview was built.
final class ImportConflictException implements Exception {
  const ImportConflictException(this.assessments);

  final List<ImportAssessment> assessments;

  @override
  String toString() => 'ImportConflictException';
}

/// Applies [items] to [current]. All or nothing: throws
/// [ImportConflictException] if any included item has a problem.
ImportOutcome applyImportItems(
  List<SearchEngine> current,
  List<ImportItem> items, {
  required IdGenerator generateId,
}) {
  final assessments = assessImport(items, current);
  if (assessments.any((a) => a.problem != null)) {
    throw ImportConflictException(assessments);
  }

  final engines = [...current];
  final takenIds = {for (final engine in current) engine.id};
  String newId(String? preferred) {
    if (preferred != null && takenIds.add(preferred)) return preferred;
    var id = generateId();
    while (!takenIds.add(id)) {
      id = generateId();
    }
    return id;
  }

  var created = 0;
  var replaced = 0;
  for (final (index, item) in items.indexed) {
    final draft = item.draft.normalized();
    switch (item.action) {
      case ImportAction.skip:
        break;
      case ImportAction.create:
        engines.add(draft.toEngine(newId(item.preferredId)));
        created++;
      case ImportAction.replace:
        final target = switch (assessments[index].status) {
          ImportIdentical(:final existing) ||
          ImportAliasConflict(:final existing) => existing,
          _ => throw StateError('replace without a target'),
        };
        final position = engines.indexWhere((e) => e.id == target.id);
        engines[position] = draft.toEngine(target.id);
        replaced++;
    }
  }
  return ImportOutcome(
    engines: engines,
    created: created,
    replaced: replaced,
    skipped: items.length - created - replaced,
  );
}
