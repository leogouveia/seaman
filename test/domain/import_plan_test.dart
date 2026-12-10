import 'package:flutter_test/flutter_test.dart';
import 'package:seaman/domain/import_plan.dart';
import 'package:seaman/domain/search_engine_validator.dart';

import '../support/engines.dart';

void main() {
  final github = engine(id: 'a', name: 'GitHub', alias: '@gh');
  final youtube = engine(
    id: 'b',
    name: 'YouTube',
    alias: '@yt',
    urlTemplate: 'https://youtube.com/results?q={searchTerms}',
  );
  final existing = [github, youtube];

  String Function() ids() {
    var n = 0;
    return () => 'new-${n++}';
  }

  group('importStatus', () {
    test('new alias', () {
      expect(importStatus(draft(alias: '@new'), existing), isA<ImportNew>());
    });

    test('same values (after trimming) is identical', () {
      expect(
        importStatus(draft(name: ' GitHub ', alias: '@gh '), existing),
        isA<ImportIdentical>().having((s) => s.existing, 'existing', github),
      );
    });

    test('same alias in another case with other values conflicts', () {
      expect(
        importStatus(draft(name: 'Code', alias: '@GH'), existing),
        isA<ImportAliasConflict>().having(
          (s) => s.existing,
          'existing',
          github,
        ),
      );
    });

    test('invalid values', () {
      expect(
        importStatus(draft(alias: 'gh'), existing),
        isA<ImportInvalid>().having(
          (s) => s.validation.alias,
          'alias error',
          isNotNull,
        ),
      );
    });
  });

  test('initial items keep the preferred id', () {
    final items = initialImportItems([
      (draft: draft(alias: '@new'), preferredId: 'kept'),
    ], existing);
    expect(items.single.preferredId, 'kept');
  });

  test('initial actions: create new, skip everything else', () {
    final items = initialImportItems([
      for (final d in [
        draft(alias: '@new'),
        draft(),
        draft(name: 'Other', alias: '@gh'),
        draft(alias: 'bad'),
      ])
        (draft: d, preferredId: null),
    ], existing);
    expect(items.map((i) => i.action), [
      ImportAction.create,
      ImportAction.skip,
      ImportAction.skip,
      ImportAction.skip,
    ]);
    expect(
      assessImport(items, existing).every((a) => a.problem == null),
      isTrue,
    );
  });

  test('a stored collection with duplicated aliases matches the first', () {
    final first = engine(id: 'first', name: 'First', alias: '@dup');
    final second = engine(id: 'second', name: 'Second', alias: '@DUP');
    expect(
      importStatus(draft(name: 'Other', alias: '@dup'), [first, second]),
      isA<ImportAliasConflict>().having((s) => s.existing, 'existing', first),
    );
  });

  group('assessImport problems', () {
    ImportProblem? problemOf(ImportItem item) =>
        assessImport([item], existing).single.problem;

    test('skipped items never have problems', () {
      expect(
        problemOf(
          ImportItem(
            draft: draft(alias: 'x'),
            action: ImportAction.skip,
          ),
        ),
        isNull,
      );
    });

    test('included invalid item', () {
      expect(
        problemOf(ImportItem(draft: draft(alias: 'x'))),
        ImportProblem.invalid,
      );
    });

    test('create over an existing alias', () {
      expect(
        problemOf(ImportItem(draft: draft(name: 'Other'))),
        ImportProblem.aliasInUse,
      );
      expect(problemOf(ImportItem(draft: draft())), ImportProblem.aliasInUse);
    });

    test('replace without target', () {
      expect(
        problemOf(
          ImportItem(
            draft: draft(alias: '@new'),
            action: ImportAction.replace,
          ),
        ),
        ImportProblem.nothingToReplace,
      );
    });

    test('second included item with the same alias', () {
      final assessments = assessImport([
        ImportItem(
          draft: draft(name: 'One', alias: '@x'),
        ),
        ImportItem(
          draft: draft(name: 'Skipped', alias: '@X'),
          action: ImportAction.skip,
        ),
        ImportItem(
          draft: draft(name: 'Two', alias: '@X'),
        ),
      ], existing);
      expect(assessments.map((a) => a.problem), [
        null,
        null,
        ImportProblem.duplicateInImport,
      ]);
    });
  });

  group('applyImportItems', () {
    test('creates, replaces in place and counts skipped', () {
      final outcome = applyImportItems(existing, [
        ImportItem(
          draft: draft(name: 'New', alias: '@new'),
        ),
        ImportItem(
          draft: draft(name: 'GitHub code', alias: '@GH'),
          action: ImportAction.replace,
        ),
        ImportItem(
          draft: draft(alias: 'bad'),
          action: ImportAction.skip,
        ),
      ], generateId: ids());
      expect(outcome.engines, [
        engine(id: 'a', name: 'GitHub code', alias: '@GH'),
        youtube,
        engine(id: 'new-0', name: 'New', alias: '@new'),
      ]);
      expect((outcome.created, outcome.replaced, outcome.skipped), (1, 1, 1));
    });

    test('keeps a preferred id unless it is taken', () {
      final outcome = applyImportItems(existing, [
        ImportItem(
          draft: draft(alias: '@one'),
          preferredId: 'kept',
        ),
        ImportItem(
          draft: draft(alias: '@two'),
          preferredId: 'a',
        ),
        ImportItem(
          draft: draft(alias: '@three'),
          preferredId: 'kept',
        ),
      ], generateId: ids());
      expect(outcome.engines.skip(2).map((e) => e.id), [
        'kept',
        'new-0',
        'new-1',
      ]);
    });

    test('normalizes values', () {
      final outcome = applyImportItems(const [], [
        ImportItem(
          draft: draft(name: ' X ', alias: ' @x ', description: ' '),
        ),
      ], generateId: ids());
      expect(
        outcome.engines.single,
        engine(id: 'new-0', name: 'X', alias: '@x'),
      );
    });

    test('is all or nothing', () {
      expect(
        () => applyImportItems(existing, [
          ImportItem(draft: draft(alias: '@new')),
          ImportItem(draft: draft(name: 'Other')),
        ], generateId: ids()),
        throwsA(
          isA<ImportConflictException>().having(
            (e) => e.assessments.last.problem,
            'problem',
            ImportProblem.aliasInUse,
          ),
        ),
      );
    });

    test('validation result is exposed for invalid items', () {
      final status = importStatus(
        draft(urlTemplate: 'ftp://x/{searchTerms}'),
        existing,
      );
      expect(status, isA<ImportInvalid>());
      expect((status as ImportInvalid).validation, isA<ValidationResult>());
    });
  });
}
