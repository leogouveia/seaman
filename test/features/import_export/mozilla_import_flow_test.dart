import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:seaman/integrations/mozilla/mozilla_search_reader.dart';

import '../../support/app_harness.dart';
import '../../support/engines.dart';
import '../../support/in_memory_engine_store.dart';

/// Parses prepared bytes instead of reading the file system (real file I/O
/// does not complete under the widget test clock; the reader's parsing is
/// the same code).
final class FakeMozillaReader extends MozillaSearchReader {
  FakeMozillaReader(this.bytes, {this.failure});

  final Uint8List bytes;
  final MozillaReadException? failure;
  final readPaths = <String>[];

  @override
  Future<MozillaSearchImport> read(String path) async {
    readPaths.add(path);
    if (failure case final failure?) throw failure;
    return MozillaSearchReader.parse(path, bytes);
  }
}

void main() {
  const path = '/profiles/firefox/abc.default/search.json.mozlz4';
  final fixture = File('test/fixtures/mozilla/search.json.mozlz4')
      .readAsBytesSync();
  // Identical to the first GitHub engine of the fixture.
  final github = engine(id: 'gh', name: 'GitHub', alias: '@gh');

  Finder button(String label) => find.ancestor(
    of: find.text(label),
    matching: find.bySubtype<ButtonStyleButton>(),
  );

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openImport(WidgetTester tester) async {
    await tapAndSettle(tester, find.byTooltip('Main menu'));
    await tapAndSettle(tester, find.text('Import from Firefox or Zen…'));
  }

  bool enabled(WidgetTester tester, String label) =>
      tester.widget<ButtonStyleButton>(button(label)).enabled;

  testWidgets('previews, resolves conflicts and imports in one write', (
    tester,
  ) async {
    final store = InMemoryEngineStore([github]);
    final reader = FakeMozillaReader(fixture);
    final picker = FakeFilePicker(path);
    await pumpApp(tester, store, filePicker: picker, mozillaReader: reader);

    await openImport(tester);
    expect(picker.initialDirectories.single, ['/profiles/firefox']);
    expect(reader.readPaths, [path]);
    expect(find.text('Import search engines'), findsOneWidget);
    expect(find.text('Already in your collection'), findsOneWidget);
    expect(find.text('The alias must start with @.'), findsOneWidget);
    expect(find.text('New'), findsNWidgets(2));
    expect(find.text('The alias is used by “GitHub”'), findsOneWidget);
    expect(find.text('2 new · 0 replaced'), findsOneWidget);
    expect(find.text('Import (2)'), findsOneWidget);

    // Explicit fix for an alias without "@".
    await tapAndSettle(tester, button('Add @'));
    expect(find.textContaining('@np', findRichText: true), findsOneWidget);
    expect(find.text('Import (3)'), findsOneWidget);

    // Choosing to replace the engine that uses the alias.
    await tapAndSettle(tester, find.text('The alias is used by “GitHub”'));
    expect(
      find.text('Replaces “GitHub”, which uses this alias'),
      findsOneWidget,
    );
    expect(find.text('3 new · 1 replaced'), findsOneWidget);

    // Engines that cannot be imported are listed with the reason.
    await tapAndSettle(
      tester,
      find.text('4 search engines cannot be imported'),
    );
    expect(
      find.text('Sends searches with POST, which Seaman does not support'),
      findsOneWidget,
    );

    final writes = store.writeCount;
    await tapAndSettle(tester, button('Import (4)'));
    expect(store.writeCount, writes + 1);
    expect(store.engines.first.id, 'gh');
    expect(store.engines.first.alias, '@GH');
    expect(
      store.engines.first.urlTemplate,
      'https://github.com/search?q={searchTerms}&type=code',
    );
    expect(store.engines.skip(1).map((e) => e.alias), ['@np', '@wp', '@da']);
    expect(
      store.engines[2].urlTemplate,
      'https://pt.wikipedia.org/w/index.php?search={searchTerms}&ns0=1',
    );

    expect(find.text('Import finished'), findsOneWidget);
    expect(find.textContaining('3 search engines added'), findsOneWidget);
    expect(find.textContaining('1 replaced'), findsOneWidget);
    expect(find.textContaining('1 skipped'), findsOneWidget);
    expect(find.textContaining('4 could not be imported'), findsOneWidget);
  });

  testWidgets('blocks two selected engines with the same alias', (
    tester,
  ) async {
    final store = InMemoryEngineStore();
    await pumpApp(
      tester,
      store,
      filePicker: FakeFilePicker(path),
      mozillaReader: FakeMozillaReader(fixture),
    );

    await openImport(tester);
    expect(
      find.text('Another selected search engine has the same alias'),
      findsOneWidget,
    );
    expect(enabled(tester, 'Import (4)'), isFalse);

    // Leaving the first GitHub out solves it.
    await tapAndSettle(tester, find.byType(Checkbox).first);
    expect(enabled(tester, 'Import (3)'), isTrue);
  });

  testWidgets('edits an engine before importing it', (tester) async {
    final store = InMemoryEngineStore([github]);
    await pumpApp(
      tester,
      store,
      filePicker: FakeFilePicker(path),
      mozillaReader: FakeMozillaReader(fixture),
    );

    await openImport(tester);
    final editButtons = find.byTooltip('Edit before importing');
    await tapAndSettle(tester, editButtons.at(1)); // NixOS Packages, "np"
    await tester.enterText(find.widgetWithText(TextField, 'Alias'), '@nix');
    await tapAndSettle(tester, button('Save'));

    expect(find.textContaining('@nix', findRichText: true), findsOneWidget);
    expect(find.text('Import (3)'), findsOneWidget);
    await tapAndSettle(tester, button('Import (3)'));
    expect(store.engines.map((e) => e.alias), ['@gh', '@nix', '@wp', '@da']);
  });

  testWidgets('Escape closes the preview without importing', (tester) async {
    final store = InMemoryEngineStore([github]);
    await pumpApp(
      tester,
      store,
      filePicker: FakeFilePicker(path),
      mozillaReader: FakeMozillaReader(fixture),
    );
    await openImport(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Import search engines'), findsNothing);
    expect(store.writeCount, 0);
  });

  testWidgets('cancel changes nothing', (tester) async {
    final store = InMemoryEngineStore([github]);
    await pumpApp(
      tester,
      store,
      filePicker: FakeFilePicker(path),
      mozillaReader: FakeMozillaReader(fixture),
    );
    await openImport(tester);
    await tapAndSettle(tester, button('Cancel'));
    expect(find.text('Import search engines'), findsNothing);
    expect(store.writeCount, 0);
  });

  testWidgets('cancelled file dialog reads nothing', (tester) async {
    final reader = FakeMozillaReader(fixture);
    await pumpApp(
      tester,
      InMemoryEngineStore(),
      filePicker: FakeFilePicker(),
      mozillaReader: reader,
    );
    await openImport(tester);
    expect(reader.readPaths, isEmpty);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('reports files that are not search settings', (tester) async {
    await pumpApp(
      tester,
      InMemoryEngineStore(),
      filePicker: FakeFilePicker(path),
      mozillaReader: FakeMozillaReader(
        fixture,
        failure: const MozillaReadException(
          path,
          MozillaReadError.notSearchFile,
        ),
      ),
    );
    await openImport(tester);
    expect(find.text('Could not import'), findsOneWidget);
    expect(find.textContaining('This is not a Firefox search'), findsOneWidget);
  });

  testWidgets('warns about untested format versions', (tester) async {
    final json = utf8.encode(
      '{"version": 99, "engines": [{"_name": "A", "_loadPath": "[user]", '
      '"_metaData": {"alias": "@a"}, '
      '"_urls": [{"template": "https://a.example/?q={searchTerms}"}]}]}',
    );
    await pumpApp(
      tester,
      InMemoryEngineStore(),
      filePicker: FakeFilePicker(path),
      mozillaReader: FakeMozillaReader(json),
    );
    await openImport(tester);
    expect(
      find.textContaining(
        'format version 99, which Seaman has not been tested',
      ),
      findsOneWidget,
    );
    expect(find.text('Import (1)'), findsOneWidget);
  });
}
