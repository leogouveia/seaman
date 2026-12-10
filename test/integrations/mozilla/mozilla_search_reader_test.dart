import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:seaman/integrations/mozilla/mozilla_import_mapper.dart';
import 'package:seaman/integrations/mozilla/mozilla_search_reader.dart';

void main() {
  late Directory dir;
  const reader = MozillaSearchReader();

  setUp(() async => dir = await Directory.systemTemp.createTemp('seaman-'));
  tearDown(() => dir.delete(recursive: true));

  Future<String> write(String name, List<int> bytes) async {
    final file = File(p.join(dir.path, name));
    await file.writeAsBytes(bytes);
    return file.path;
  }

  Matcher throwsRead(MozillaReadError error) => throwsA(
    isA<MozillaReadException>().having((e) => e.error, 'error', error),
  );

  test('reads a compressed file and leaves it unchanged', () async {
    final bytes = File('test/fixtures/mozilla/search.json.mozlz4')
        .readAsBytesSync();
    final path = await write('search.json.mozlz4', bytes);
    final modified = File(path).lastModifiedSync();

    final result = await reader.read(path);
    expect(result.version, 14);
    expect(result.engines.whereType<MozillaImportableEngine>(), hasLength(5));
    expect(File(path).readAsBytesSync(), bytes);
    expect(File(path).lastModifiedSync(), modified);
  });

  test('also accepts the decompressed search.json', () async {
    final path = await write(
      'search.json',
      File('test/fixtures/mozilla/search.json').readAsBytesSync(),
    );
    expect((await reader.read(path)).engines, hasLength(9));
  });

  test('missing file', () async {
    expect(
      reader.read(p.join(dir.path, 'missing')),
      throwsRead(MozillaReadError.unreadable),
    );
  });

  test('file over the size limit is not read', () async {
    final path = p.join(dir.path, 'big');
    final file = await File(path).open(mode: FileMode.write);
    await file.truncate(maxSearchFileBytes + 1);
    await file.close();
    expect(reader.read(path), throwsRead(MozillaReadError.tooLarge));
  });

  test('damaged compressed file', () async {
    final bytes = File('test/fixtures/mozilla/search.json.mozlz4')
        .readAsBytesSync();
    final path = await write('damaged', Uint8List.sublistView(bytes, 0, 500));
    expect(reader.read(path), throwsRead(MozillaReadError.corrupt));
  });

  test('other files', () async {
    for (final (name, content) in [
      ('image.png', [0x89, 0x50, 0x4e, 0x47]),
      ('broken.json', '{"engines": ['.codeUnits),
      ('other.json', '{"policies": {}}'.codeUnits),
      ('latin1.json', [0x7b, 0xff, 0x7d]),
    ]) {
      final path = await write(name, content);
      await expectLater(
        reader.read(path),
        throwsRead(MozillaReadError.notSearchFile),
        reason: name,
      );
    }
  });

  test('profile folders, XDG first', () {
    expect(
      mozillaProfileRoots({'HOME': '/h', 'XDG_CONFIG_HOME': '/c'}).take(4),
      ['/c/mozilla/firefox', '/h/.mozilla/firefox', '/c/zen', '/h/.zen'],
    );
    expect(
      mozillaProfileRoots({'HOME': '/h'}).first,
      '/h/.config/mozilla/firefox',
    );
    expect(
      mozillaProfileRoots({'HOME': '/h', 'XDG_CONFIG_HOME': 'rel'}).first,
      '/h/.config/mozilla/firefox',
    );
    expect(mozillaProfileRoots({}), isEmpty);
  });
}
