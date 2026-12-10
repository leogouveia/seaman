import 'package:flutter_test/flutter_test.dart';
import 'package:seaman/data/engine_collection_codec.dart';
import 'package:seaman/data/engine_store.dart';
import 'package:seaman/data/search_engine_repository.dart';
import 'package:seaman/domain/engine_query.dart';
import 'package:seaman/domain/import_plan.dart';
import 'package:seaman/domain/search_engine_validator.dart';
import 'package:seaman/features/engines/engines_controller.dart';

import '../../support/engines.dart';
import '../../support/in_memory_engine_store.dart';

void main() {
  late InMemoryEngineStore store;
  late EnginesController controller;
  late int notifications;

  setUp(() {
    store = InMemoryEngineStore([
      engine(id: 'b', name: 'Beta', alias: '@a'),
      engine(id: 'a', name: 'Alpha', alias: '@z'),
    ]);
    var next = 0;
    controller = EnginesController(
      SearchEngineRepository(store, generateId: () => 'new-${next++}'),
    );
    notifications = 0;
    controller.addListener(() => notifications++);
  });

  tearDown(() => controller.dispose());

  const invalidFile = StorageFormatException(
    '/x/engines.json',
    CollectionFormatException(CollectionFormatError.invalidJson),
  );

  test('starts loading, then exposes the collection', () async {
    expect(controller.state, isA<EnginesLoading>());
    await controller.load();
    expect(controller.state, isA<EnginesReady>());
    expect(controller.engines, hasLength(2));
    expect(notifications, greaterThan(0));
  });

  test('visible engines follow the filter and sort order', () async {
    await controller.load();
    expect(controller.visibleEngines.map((e) => e.name), ['Alpha', 'Beta']);
    controller.setSortOrder(EngineSortOrder.alias);
    expect(controller.visibleEngines.map((e) => e.name), ['Beta', 'Alpha']);
    controller.setFilter('alp');
    expect(controller.visibleEngines.map((e) => e.name), ['Alpha']);
  });

  test('a load failure is exposed as a state', () async {
    store.readFailure = invalidFile;
    await controller.load();
    expect(
      controller.state,
      isA<EnginesLoadFailed>().having((s) => s.error, 'error', invalidFile),
    );
    expect(controller.engines, isEmpty);
  });

  test('mutations update the state without reloading', () async {
    await controller.load();
    final result = await controller.create(draft(alias: '@new'));
    expect(result, isA<OperationSucceeded>());
    expect(controller.engines.map((e) => e.id), ['b', 'a', 'new-0']);
    expect(controller.busy, isFalse);

    await controller.update('new-0', draft(name: 'Renamed', alias: '@new'));
    expect(controller.engines.last.name, 'Renamed');

    await controller.delete('b');
    expect(controller.engines.map((e) => e.id), ['a', 'new-0']);
  });

  test('validation failures are returned and change nothing', () async {
    await controller.load();
    final result = await controller.create(draft(alias: '@A'));
    expect(
      result,
      isA<OperationFailed>().having(
        (r) => r.error,
        'error',
        isA<ValidationException>(),
      ),
    );
    expect(controller.engines, hasLength(2));
  });

  test('an engine removed elsewhere reloads the collection', () async {
    await controller.load();
    // Another window deletes "b" through its own repository.
    await SearchEngineRepository(store).delete('b');
    final result = await controller.update('b', draft(alias: '@b2'));
    expect(
      result,
      isA<OperationFailed>().having(
        (r) => r.error,
        'error',
        isA<EngineNotFoundException>(),
      ),
    );
    expect(controller.engines.map((e) => e.id), ['a']);
  });

  test('write failures keep the current state', () async {
    await controller.load();
    store.failNextWrite = StorageWriteException('/x', Exception('read-only'));
    final result = await controller.delete('a');
    expect(result, isA<OperationFailed>());
    expect(controller.state, isA<EnginesReady>());
    expect(controller.engines, hasLength(2));
  });

  test('data that became invalid moves to the failure state', () async {
    await controller.load();
    store.readFailure = invalidFile;
    await controller.delete('a');
    expect(controller.state, isA<EnginesLoadFailed>());
  });

  test('moving an invalid file aside reloads an empty collection', () async {
    store.readFailure = invalidFile;
    await controller.load();
    final (result, movedTo) = await controller.moveAsideInvalidStorage();
    expect(result, isA<OperationSucceeded>());
    expect(movedTo, InMemoryEngineStore.invalidMovedTo);
    expect(controller.state, isA<EnginesReady>());
    expect(controller.engines, isEmpty);
  });

  group('applyImport', () {
    test('applies all items in one write and returns the counts', () async {
      await controller.load();
      final writes = store.writeCount;
      final (result, outcome) = await controller.applyImport([
        ImportItem(
          draft: draft(name: 'New', alias: '@new'),
        ),
        ImportItem(
          draft: draft(name: 'Beta 2', alias: '@A'),
          action: ImportAction.replace,
        ),
      ]);
      expect(result, isA<OperationSucceeded>());
      expect((outcome!.created, outcome.replaced), (1, 1));
      expect(store.writeCount, writes + 1);
      expect(controller.engines.map((e) => (e.id, e.name)), [
        ('b', 'Beta 2'),
        ('a', 'Alpha'),
        ('new-0', 'New'),
      ]);
    });

    test(
      'fails and reloads when the collection changed since the preview',
      () async {
        await controller.load();
        // Another window adds an engine with the alias being imported.
        await SearchEngineRepository(
          store,
          generateId: () => 'other',
        ).create(draft(name: 'Elsewhere', alias: '@new'));
        final writes = store.writeCount;

        final (result, outcome) = await controller.applyImport([
          ImportItem(
            draft: draft(name: 'New', alias: '@new'),
          ),
        ]);
        expect(
          result,
          isA<OperationFailed>().having(
            (r) => r.error,
            'error',
            isA<ImportConflictException>(),
          ),
        );
        expect(outcome, isNull);
        expect(store.writeCount, writes);
        expect(controller.engines.map((e) => e.name), contains('Elsewhere'));
      },
    );
  });
}
