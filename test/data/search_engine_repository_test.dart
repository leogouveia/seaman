import 'package:flutter_test/flutter_test.dart';
import 'package:seaman/data/engine_store.dart';
import 'package:seaman/data/search_engine_repository.dart';
import 'package:seaman/domain/alias.dart';
import 'package:seaman/domain/search_engine_validator.dart';

import '../support/engines.dart';
import '../support/in_memory_engine_store.dart';

void main() {
  late InMemoryEngineStore store;
  late SearchEngineRepository repository;
  late List<String> ids;

  setUp(() {
    store = InMemoryEngineStore();
    ids = ['id-a', 'id-b', 'id-c'];
    repository = SearchEngineRepository(
      store,
      generateId: () => ids.removeAt(0),
    );
  });

  Matcher throwsAliasError(AliasError error) => throwsA(
    isA<ValidationException>().having((e) => e.result.alias, 'alias', error),
  );

  group('create', () {
    test('assigns an id and stores normalized values', () async {
      final result = await repository.create(
        draft(name: ' GitHub ', alias: ' @gh ', description: '  '),
      );
      expect(result, [engine(id: 'id-a')]);
      expect(store.engines, result);
    });

    test('rejects invalid drafts without writing', () async {
      await expectLater(
        repository.create(draft(alias: 'gh')),
        throwsAliasError(AliasError.missingPrefix),
      );
      expect(store.writeCount, 0);
    });

    test('rejects duplicate aliases case-insensitively', () async {
      await repository.create(draft(alias: '@gh'));
      await expectLater(
        repository.create(draft(name: 'Other', alias: '@GH')),
        throwsAliasError(AliasError.duplicate),
      );
      expect(store.engines, hasLength(1));
    });

    test('regenerates an id that is already taken', () async {
      store = InMemoryEngineStore([engine(id: 'id-a', alias: '@x')]);
      repository = SearchEngineRepository(
        store,
        generateId: () => ids.removeAt(0),
      );
      final result = await repository.create(draft());
      expect(result.last.id, 'id-b');
    });
  });

  group('update', () {
    test('replaces the engine in place', () async {
      await repository.create(draft(alias: '@a', name: 'A'));
      await repository.create(draft(alias: '@b', name: 'B'));
      final result = await repository.update(
        'id-a',
        draft(alias: '@A', name: 'A2'),
      );
      expect(result.map((e) => (e.id, e.name, e.alias)), [
        ('id-a', 'A2', '@A'),
        ('id-b', 'B', '@b'),
      ]);
    });

    test('rejects an alias used by another engine', () async {
      await repository.create(draft(alias: '@a'));
      await repository.create(draft(alias: '@b'));
      await expectLater(
        repository.update('id-a', draft(alias: '@B')),
        throwsAliasError(AliasError.duplicate),
      );
    });

    test('fails for an unknown id', () async {
      await expectLater(
        repository.update('missing', draft()),
        throwsA(isA<EngineNotFoundException>()),
      );
    });
  });

  group('delete', () {
    test('removes the engine', () async {
      await repository.create(draft(alias: '@a'));
      await repository.create(draft(alias: '@b'));
      final result = await repository.delete('id-a');
      expect(result.map((e) => e.id), ['id-b']);
    });

    test('fails for an unknown id', () async {
      await expectLater(
        repository.delete('missing'),
        throwsA(isA<EngineNotFoundException>()),
      );
    });
  });

  test('find and list read the stored collection', () async {
    await repository.create(draft());
    expect(await repository.list(), hasLength(1));
    expect((await repository.findById('id-a'))?.alias, '@gh');
    expect(await repository.findById('missing'), isNull);
  });

  test('storage failures propagate and leave data unchanged', () async {
    await repository.create(draft(alias: '@a'));
    store.failNextWrite = StorageWriteException('/x', Exception('disk full'));
    await expectLater(
      repository.create(draft(alias: '@b')),
      throwsA(isA<StorageWriteException>()),
    );
    expect(store.engines.map((e) => e.alias), ['@a']);
  });
}
