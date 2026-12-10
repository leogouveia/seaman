import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:seaman/data/backup_file_service.dart';
import 'package:seaman/data/engine_collection_codec.dart';

import '../support/engines.dart';

void main() {
  late Directory dir;
  const service = BackupFileService();
  final engines = [
    engine(id: 'a', name: 'GitHub', alias: '@gh', description: 'Code'),
    engine(
      id: 'b',
      name: 'YouTube',
      alias: '@yt',
      urlTemplate: 'https://youtube.com/results?q={searchTerms}',
      iconUrl: 'data:image/png;base64,AA==',
    ),
  ];

  setUp(() async => dir = await Directory.systemTemp.createTemp('seaman-'));
  tearDown(() => dir.delete(recursive: true));

  String path(String name) => p.join(dir.path, name);

  Matcher throwsBackup(BackupFileError error) => throwsA(
    isA<BackupFileException>().having((e) => e.error, 'error', error),
  );

  test('round trip keeps every field and id', () async {
    final file = path('backup.json');
    expect(await service.exists(file), isFalse);
    await service.write(file, engines);
    expect(await service.exists(file), isTrue);
    expect(await service.read(file), engines);
    // Same format as engines.json.
    expect(
      EngineCollectionCodec.decode(File(file).readAsStringSync()),
      engines,
    );
  });

  test('overwriting keeps the previous file as .bak', () async {
    final file = path('backup.json');
    await service.write(file, engines.take(1));
    await service.write(file, engines);
    expect(await service.read('$file.bak'), engines.take(1).toList());
    expect(await service.read(file), engines);
  });

  test('unwritable location', () async {
    expect(
      service.write(p.join(dir.path, 'missing', 'backup.json'), engines),
      throwsBackup(BackupFileError.unwritable),
    );
  });

  test('read errors', () async {
    expect(
      service.read(path('missing.json')),
      throwsBackup(BackupFileError.unreadable),
    );

    final big = await File(path('big.json')).open(mode: FileMode.write);
    await big.truncate(maxBackupFileBytes + 1);
    await big.close();
    expect(
      service.read(path('big.json')),
      throwsBackup(BackupFileError.tooLarge),
    );

    for (final (name, content) in [
      ('latin1.json', [0x7b, 0xff, 0x7d]),
      ('text.json', 'hello'.codeUnits),
      ('other.json', '{"policies": {}}'.codeUnits),
      (
        'newer.json',
        '{"format": "seaman.engines", "version": 99, "engines": []}'.codeUnits,
      ),
    ]) {
      File(path(name)).writeAsBytesSync(content);
      await expectLater(
        service.read(path(name)),
        throwsBackup(BackupFileError.invalidContent),
        reason: name,
      );
    }
  });
}
