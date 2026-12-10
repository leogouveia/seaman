import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:seaman/data/backup_file_service.dart';
import 'package:seaman/data/engine_collection_codec.dart';
import 'package:seaman/domain/search_engine.dart';
import 'package:seaman/features/import_export/backup_flow.dart';

import '../../support/app_harness.dart';
import '../../support/engines.dart';
import '../../support/in_memory_engine_store.dart';

/// [BackupFileService] over an in-memory file map (real file I/O does not
/// complete under the widget test clock; the real service has its own tests).
final class FakeBackupFiles extends BackupFileService {
  FakeBackupFiles([Map<String, String>? files]) : files = files ?? {};

  final Map<String, String> files;
  BackupFileException? failWrite;

  @override
  Future<bool> exists(String path) async => files.containsKey(path);

  @override
  Future<void> write(String path, Iterable<SearchEngine> engines) async {
    if (failWrite case final failure?) throw failure;
    files[path] = EngineCollectionCodec.encode(engines);
  }

  @override
  Future<List<SearchEngine>> read(String path) async {
    final content = files[path];
    if (content == null) {
      throw BackupFileException(path, BackupFileError.unreadable);
    }
    try {
      return EngineCollectionCodec.decode(content);
    } on CollectionFormatException catch (e) {
      throw BackupFileException(path, BackupFileError.invalidContent, e);
    }
  }
}

void main() {
  const path = '/home/user/seaman-backup.json';
  final github = engine(id: 'gh', name: 'GitHub', alias: '@gh');
  final youtube = engine(
    id: 'yt',
    name: 'YouTube',
    alias: '@yt',
    urlTemplate: 'https://youtube.com/results?q={searchTerms}',
  );

  Finder button(String label) => find.ancestor(
    of: find.text(label),
    matching: find.bySubtype<ButtonStyleButton>(),
  );

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openMenuItem(WidgetTester tester, String label) async {
    await tapAndSettle(tester, find.byTooltip('Main menu'));
    await tapAndSettle(tester, find.text(label));
  }

  test('backup file name uses the local date', () {
    expect(
      backupFileName(DateTime(2026, 3, 7, 23, 59)),
      'seaman-backup-2026-03-07.json',
    );
  });

  group('export', () {
    testWidgets('saves the whole collection', (tester) async {
      final files = FakeBackupFiles();
      final picker = FakeSavePicker(path);
      await pumpApp(
        tester,
        InMemoryEngineStore([github, youtube]),
        savePicker: picker,
        backupFiles: files,
      );

      await openMenuItem(tester, 'Export backup…');
      expect(
        picker.suggestedNames.single,
        matches(RegExp(r'^seaman-backup-\d{4}-\d{2}-\d{2}\.json$')),
      );
      expect(EngineCollectionCodec.decode(files.files[path]!), [
        github,
        youtube,
      ]);
      expect(find.text('2 search engines saved to $path'), findsOneWidget);
    });

    testWidgets('asks before replacing an existing file', (tester) async {
      final files = FakeBackupFiles({path: 'old'});
      await pumpApp(
        tester,
        InMemoryEngineStore([github]),
        savePicker: FakeSavePicker(path),
        backupFiles: files,
      );

      await openMenuItem(tester, 'Export backup…');
      expect(find.text('Replace the existing file?'), findsOneWidget);
      expect(find.textContaining('$path.bak'), findsOneWidget);
      await tapAndSettle(tester, button('Cancel'));
      expect(files.files[path], 'old');

      await openMenuItem(tester, 'Export backup…');
      await tapAndSettle(tester, button('Replace'));
      expect(EngineCollectionCodec.decode(files.files[path]!), [github]);
    });

    testWidgets('reports write failures', (tester) async {
      final files = FakeBackupFiles()
        ..failWrite = const BackupFileException(
          path,
          BackupFileError.unwritable,
        );
      await pumpApp(
        tester,
        InMemoryEngineStore([github]),
        savePicker: FakeSavePicker(path),
        backupFiles: files,
      );
      await openMenuItem(tester, 'Export backup…');
      expect(find.text('Could not save the backup'), findsOneWidget);
      expect(find.textContaining('could not be written'), findsOneWidget);
    });
  });

  group('import', () {
    testWidgets('restores through the preview, keeping free ids', (
      tester,
    ) async {
      final backup = EngineCollectionCodec.encode([
        github, // identical: nothing to do
        engine(id: 'x', name: 'Docs', alias: '@docs'), // id taken
        youtube, // new, id free
      ]);
      final other = engine(id: 'x', name: 'Other', alias: '@x');
      final store = InMemoryEngineStore([github, other]);
      await pumpApp(
        tester,
        store,
        filePicker: FakeFilePicker(path),
        backupFiles: FakeBackupFiles({path: backup}),
      );

      await openMenuItem(tester, 'Import backup…');
      expect(find.text('Already in your collection'), findsOneWidget);
      expect(find.text('New'), findsNWidgets(2));
      await tapAndSettle(tester, button('Import (2)'));

      expect(store.engines.map((e) => (e.id, e.alias)), [
        ('gh', '@gh'),
        ('x', '@x'),
        ('generated-0', '@docs'),
        ('yt', '@yt'),
      ]);
      expect(find.text('Import finished'), findsOneWidget);
      expect(find.textContaining('2 search engines added'), findsOneWidget);
      expect(find.textContaining('could not be imported'), findsNothing);
    });

    for (final (label, content, message) in [
      (
        'newer format',
        '{"format": "seaman.engines", "version": 2, "engines": []}',
        'This backup uses format version 2, from a newer version of Seaman. '
            'Update Seaman to import it.',
      ),
      (
        'other file',
        '{"policies": {}}',
        'This is not a Seaman backup. Choose a file saved with Export backup.',
      ),
      (
        'damaged',
        '{"format": "seaman.engines", "version": 1, "engines": [1]}',
        'The backup is damaged: invalidEngine: engines[0] is not an object',
      ),
    ]) {
      testWidgets('reports $label', (tester) async {
        final store = InMemoryEngineStore([github]);
        await pumpApp(
          tester,
          store,
          filePicker: FakeFilePicker(path),
          backupFiles: FakeBackupFiles({path: content}),
        );
        await openMenuItem(tester, 'Import backup…');
        expect(find.text('Could not import'), findsOneWidget);
        expect(find.text(message), findsOneWidget);
        expect(store.writeCount, 0);
      });
    }
  });
}
