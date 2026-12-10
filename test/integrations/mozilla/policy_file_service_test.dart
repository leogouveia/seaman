import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:seaman/integrations/mozilla/policy_file_service.dart';

import '../../support/engines.dart';

void main() {
  late Directory root;
  late String path;
  const service = PolicyFileService();
  final engines = [engine()];

  setUp(() async {
    root = await Directory.systemTemp.createTemp('seaman_policy_test');
    path = p.join(root.path, 'policies.json');
  });

  tearDown(() async {
    await Process.run('chmod', ['u+rwx', root.path]);
    await root.delete(recursive: true);
  });

  Matcher throwsPolicyFile(PolicyFileError error) => throwsA(
    isA<PolicyFileException>()
        .having((e) => e.error, 'error', error)
        .having((e) => e.path, 'path', path),
  );

  test('plans a new file without writing anything', () async {
    final plan = await service.plan(path, engines);
    expect(plan.replacesExistingFile, isFalse);
    expect(plan.export.added, 1);
    expect(File(path).existsSync(), isFalse);

    await service.write(plan);
    expect(File(path).readAsStringSync(), plan.export.content);
    expect(File('$path.bak').existsSync(), isFalse);
  });

  test('merges into an existing file and keeps a backup', () async {
    const original = '{"policies": {"DisableTelemetry": true}}';
    File(path).writeAsStringSync(original);

    final plan = await service.plan(path, engines);
    expect(plan.replacesExistingFile, isTrue);
    expect(plan.export.keptPolicies, 1);
    expect(File(path).readAsStringSync(), original, reason: 'plan only');

    await service.write(plan);
    expect(File(path).readAsStringSync(), contains('DisableTelemetry'));
    expect(File('$path.bak').readAsStringSync(), original);
  });

  test('refuses an invalid existing file and leaves it untouched', () async {
    File(path).writeAsStringSync('not json');
    await expectLater(
      service.plan(path, engines),
      throwsPolicyFile(PolicyFileError.invalidContent),
    );
    expect(File(path).readAsStringSync(), 'not json');
  });

  test('refuses non-UTF-8 and oversized files', () async {
    File(path).writeAsBytesSync([0xff, 0xfe]);
    await expectLater(
      service.plan(path, engines),
      throwsPolicyFile(PolicyFileError.invalidContent),
    );
    File(path).writeAsBytesSync(List.filled(maxPolicyFileBytes + 1, 0x20));
    await expectLater(
      service.plan(path, engines),
      throwsPolicyFile(PolicyFileError.invalidContent),
    );
  });

  test('reports an unwritable destination and keeps the original', () async {
    const original = '{}';
    File(path).writeAsStringSync(original);
    final plan = await service.plan(path, engines);
    await Process.run('chmod', ['a-w', root.path]);

    await expectLater(
      service.write(plan),
      throwsPolicyFile(PolicyFileError.unwritable),
    );
    expect(File(path).readAsStringSync(), original);
  }, skip: _isRoot ? 'permissions are not enforced for root' : false);

  test('reports a directory as unreadable', () async {
    Directory(path).createSync();
    await expectLater(
      service.plan(path, engines),
      throwsPolicyFile(PolicyFileError.unreadable),
    );
  });
}

final bool _isRoot =
    (Process.runSync('id', ['-u']).stdout as String).trim() == '0';
