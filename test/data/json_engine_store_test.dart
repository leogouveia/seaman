import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:seaman/data/engine_collection_codec.dart';
import 'package:seaman/data/engine_store.dart';
import 'package:seaman/data/json_engine_store.dart';
import 'package:seaman/domain/search_engine.dart';

import '../support/engines.dart';

void main() {
  late Directory root;
  late File file;
  late JsonEngineStore store;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('seaman_store_test');
    file = File(p.join(root.path, 'data', 'seaman', 'engines.json'));
    store = JsonEngineStore(file);
  });

  tearDown(() async {
    await _chmod('u+rwx', file.parent.path);
    await root.delete(recursive: true);
  });

  List<SearchEngine> Function(List<SearchEngine>) add(SearchEngine e) =>
      (current) => [...current, e];

  Matcher throwsFormatError(CollectionFormatError error) => throwsA(
    isA<StorageFormatException>()
        .having((e) => e.cause.error, 'cause.error', error)
        .having((e) => e.path, 'path', file.path),
  );

  test('missing file reads as empty and is not created', () async {
    expect(await store.read(), isEmpty);
    expect(file.parent.existsSync(), isFalse);
  });

  test('first write creates the directory and a valid file', () async {
    await store.update(add(engine()));
    expect(EngineCollectionCodec.decode(file.readAsStringSync()), [engine()]);
    expect(await store.read(), [engine()]);
  });

  test('reads an existing valid file', () async {
    await file.create(recursive: true);
    await file.writeAsString(EngineCollectionCodec.encode([engine()]));
    expect(await store.read(), [engine()]);
  });

  group('invalid file', () {
    Future<void> expectPreserved(
      List<int> bytes,
      CollectionFormatError error,
    ) async {
      await file.create(recursive: true);
      await file.writeAsBytes(bytes);
      await expectLater(store.read(), throwsFormatError(error));
      await expectLater(store.update(add(engine())), throwsFormatError(error));
      expect(file.readAsBytesSync(), bytes, reason: 'file must be untouched');
    }

    test('corrupted JSON is reported and never overwritten', () async {
      await expectPreserved(
        utf8.encode('{"format": "seaman.engines", "vers'),
        CollectionFormatError.invalidJson,
      );
    });

    test('invalid UTF-8 is reported as a format error', () async {
      await expectPreserved([
        0xff,
        0xfe,
        0x00,
      ], CollectionFormatError.invalidJson);
    });

    test('a newer format version is refused, not downgraded', () async {
      await expectPreserved(
        utf8.encode(
          '{"format": "seaman.engines", "version": 99, "engines": []}',
        ),
        CollectionFormatError.unsupportedVersion,
      );
    });
  });

  test('keeps the previous content as a backup', () async {
    await store.update(add(engine(id: '1', alias: '@a')));
    final first = file.readAsStringSync();
    await store.update(add(engine(id: '2', alias: '@b')));
    expect(File('${file.path}.bak').readAsStringSync(), first);
    expect(File('${file.path}.tmp').existsSync(), isFalse);
  });

  test('a throwing transform writes nothing', () async {
    await store.update(add(engine()));
    final before = file.readAsStringSync();
    await expectLater(
      store.update((_) => throw StateError('boom')),
      throwsStateError,
    );
    expect(file.readAsStringSync(), before);
  });

  test('write failures keep the original data', () async {
    await store.update(add(engine(id: '1', alias: '@a')));
    final before = file.readAsStringSync();
    await _chmod('a-w', file.parent.path);

    await expectLater(
      store.update(add(engine(id: '2', alias: '@b'))),
      throwsA(isA<StorageWriteException>()),
    );
    expect(file.readAsStringSync(), before);
    expect(await store.read(), hasLength(1));
  }, skip: _isRoot ? 'permissions are not enforced for root' : false);

  group('moveAsideInvalid', () {
    test('renames an invalid file and starts empty', () async {
      store = JsonEngineStore(
        file,
        now: () => DateTime.utc(2026, 12, 10, 1, 2, 3),
      );
      await file.create(recursive: true);
      await file.writeAsString('not json');

      final movedTo = await store.moveAsideInvalid();

      expect(movedTo, '${file.path}.invalid-2026-12-10T01-02-03.000Z');
      expect(File(movedTo!).readAsStringSync(), 'not json');
      expect(file.existsSync(), isFalse);
      expect(await store.read(), isEmpty);
    });

    test('never touches a valid file', () async {
      await store.update(add(engine()));
      final before = file.readAsStringSync();
      expect(await store.moveAsideInvalid(), isNull);
      expect(file.readAsStringSync(), before);
    });

    test('does nothing when there is no file', () async {
      expect(await store.moveAsideInvalid(), isNull);
    });
  });

  test('concurrent updates in one process are serialized', () async {
    await Future.wait([
      for (var i = 0; i < 20; i++)
        store.update(add(engine(id: '$i', alias: '@e$i'))),
    ]);
    expect(await store.read(), hasLength(20));
  });

  test(
    'concurrent updates from separate processes are not lost',
    () async {
      Future<ProcessResult> writer(String prefix) => Process.run('dart', [
        p.join('test', 'support', 'store_writer.dart'),
        file.path,
        prefix,
        '15',
      ]);
      final results = await Future.wait([writer('a'), writer('b')]);
      for (final result in results) {
        expect(result.exitCode, 0, reason: '${result.stderr}');
      }
      expect(await store.read(), hasLength(30));
    },
    skip: _hasDart ? false : 'requires the dart executable on PATH',
    timeout: const Timeout(Duration(minutes: 2)),
  );
}

final bool _isRoot =
    (Process.runSync('id', ['-u']).stdout as String).trim() == '0';

final bool _hasDart =
    Process.runSync('sh', ['-c', 'command -v dart']).exitCode == 0;

Future<void> _chmod(String mode, String path) async {
  if (Directory(path).existsSync()) {
    await Process.run('chmod', [mode, path]);
  }
}
