import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:seaman/data/engine_collection_codec.dart';
import 'package:seaman/data/engine_store.dart';
import 'package:seaman/domain/search_engine.dart';
import 'package:seaman/features/engines/engine_list_tile.dart';
import 'package:yaru/yaru.dart';

import '../../support/app_harness.dart';
import '../../support/engines.dart';
import '../../support/in_memory_engine_store.dart';

void main() {
  final github = engine(id: 'gh', name: 'GitHub', alias: '@gh');
  final youtube = engine(
    id: 'yt',
    name: 'YouTube',
    alias: '@a-yt',
    urlTemplate: 'https://www.youtube.com/results?search_query={searchTerms}',
  );

  Finder button(String label) => find.ancestor(
    of: find.text(label),
    matching: find.bySubtype<ButtonStyleButton>(),
  );
  Finder field(String label) => find.widgetWithText(TextField, label);
  Finder dialogButton(String label) =>
      find.descendant(of: find.byType(AlertDialog), matching: button(label));
  Finder row(String name) => find.ancestor(
    of: find.textContaining(name, findRichText: true),
    matching: find.byType(ListTile),
  );

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> fillForm(
    WidgetTester tester, {
    String? name,
    String? alias,
    String? url,
  }) async {
    if (name != null) await tester.enterText(field('Name'), name);
    if (alias != null) await tester.enterText(field('Alias'), alias);
    if (url != null) await tester.enterText(field('Search URL'), url);
    await tester.pump();
  }

  testWidgets('builds only the visible rows of a large collection', (
    tester,
  ) async {
    await pumpApp(
      tester,
      InMemoryEngineStore([
        for (var i = 0; i < 5000; i++)
          engine(id: 'id-$i', name: 'Engine $i', alias: '@e$i'),
      ]),
    );
    expect(
      find.byType(EngineListTile).evaluate().length,
      inInclusiveRange(1, 30),
    );
    await tester.enterText(find.byType(YaruSearchField), 'engine 4999');
    await tester.pumpAndSettle();
    expect(find.byType(EngineListTile), findsOneWidget);
  });

  testWidgets('follows the system language', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('pt', 'BR')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await pumpApp(tester, InMemoryEngineStore());
    expect(find.text('Nenhum mecanismo de pesquisa'), findsOneWidget);
    expect(
      find.byTooltip('Adicionar mecanismo de pesquisa (Ctrl+N)'),
      findsOneWidget,
    );
  });

  testWidgets('shows a progress indicator while loading', (tester) async {
    final store = _PendingStore();
    await pumpApp(tester, store, waitForLoad: false);
    await tester.pump();
    expect(find.byType(YaruCircularProgressIndicator), findsOneWidget);
    store.complete([github]);
    await tester.pumpAndSettle();
    expect(find.byType(YaruCircularProgressIndicator), findsNothing);
    expect(row('GitHub'), findsOneWidget);
  });

  testWidgets('lists engines sorted by name, with alias and URL', (
    tester,
  ) async {
    await pumpApp(tester, InMemoryEngineStore([youtube, github]));
    final tiles = tester.widgetList<ListTile>(find.byType(ListTile)).toList();
    expect(tiles, hasLength(2));
    expect(
      tester.getTopLeft(row('GitHub')).dy,
      lessThan(tester.getTopLeft(row('YouTube')).dy),
    );
    expect(find.textContaining('@gh', findRichText: true), findsOneWidget);
    expect(find.text(youtube.urlTemplate), findsOneWidget);
  });

  testWidgets('sorts by alias from the sort menu', (tester) async {
    await pumpApp(tester, InMemoryEngineStore([youtube, github]));
    await tapAndSettle(tester, find.byTooltip('Sort'));
    await tapAndSettle(
      tester,
      find.ancestor(
        of: find.text('Sort by alias'),
        matching: find.bySubtype<PopupMenuItem<Object?>>(),
      ),
    );
    expect(
      tester.getTopLeft(row('YouTube')).dy,
      lessThan(tester.getTopLeft(row('GitHub')).dy),
    );
  });

  testWidgets('shows the empty state with an add action', (tester) async {
    await pumpApp(tester, InMemoryEngineStore());
    expect(find.text('No search engines yet'), findsOneWidget);
    await tapAndSettle(tester, button('Add search engine'));
    expect(find.text('New search engine'), findsOneWidget);
  });

  testWidgets('filters the list and explains when nothing matches', (
    tester,
  ) async {
    await pumpApp(tester, InMemoryEngineStore([youtube, github]));
    await tester.enterText(find.byType(YaruSearchField), 'tube');
    await tester.pumpAndSettle();
    expect(row('YouTube'), findsOneWidget);
    expect(row('GitHub'), findsNothing);

    await tester.enterText(find.byType(YaruSearchField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No matching search engines'), findsOneWidget);
    await tapAndSettle(tester, button('Clear search'));
    expect(find.byType(ListTile), findsNWidgets(2));
  });

  testWidgets('creates an engine', (tester) async {
    final store = InMemoryEngineStore();
    await pumpApp(tester, store);
    await tapAndSettle(tester, find.byTooltip('Add search engine (Ctrl+N)'));
    await fillForm(
      tester,
      name: 'NixOS Packages',
      alias: '@np',
      url: 'https://search.nixos.org/packages?query={searchTerms}',
    );
    await tapAndSettle(tester, dialogButton('Save'));

    expect(find.byType(AlertDialog), findsNothing);
    expect(row('NixOS Packages'), findsOneWidget);
    expect(find.text('“NixOS Packages” added'), findsOneWidget);
    expect(store.engines.single.alias, '@np');
  });

  testWidgets('blocks saving invalid input and explains each error', (
    tester,
  ) async {
    final store = InMemoryEngineStore([github]);
    await pumpApp(tester, store);
    await tapAndSettle(tester, find.byTooltip('Add search engine (Ctrl+N)'));

    expect(find.text('Enter a name.'), findsNothing, reason: 'not yet');
    await tapAndSettle(tester, dialogButton('Save'));
    expect(find.text('Enter a name.'), findsOneWidget);
    expect(find.text('Enter an alias.'), findsOneWidget);
    expect(find.text('Enter the search URL.'), findsOneWidget);

    await fillForm(
      tester,
      name: 'Code',
      alias: 'gh',
      url: 'https://example.com/search',
    );
    expect(find.text('The alias must start with @.'), findsOneWidget);
    expect(find.text('The URL must contain {searchTerms}.'), findsOneWidget);

    await fillForm(tester, alias: '@GH');
    expect(
      find.text('Another search engine already uses this alias.'),
      findsOneWidget,
    );
    await tapAndSettle(tester, dialogButton('Save'));
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(store.writeCount, 0);
  });

  testWidgets('edits an engine keeping its own alias', (tester) async {
    final store = InMemoryEngineStore([github]);
    await pumpApp(tester, store);
    await tapAndSettle(tester, row('GitHub'));

    expect(find.text('Edit search engine'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'GitHub'), findsOneWidget);
    await fillForm(tester, name: 'GitHub Code', alias: '@GH');
    await tapAndSettle(tester, dialogButton('Save'));

    expect(store.engines.single.name, 'GitHub Code');
    expect(store.engines.single.alias, '@GH');
    expect(find.text('“GitHub Code” saved'), findsOneWidget);
  });

  testWidgets('asks before discarding changes', (tester) async {
    final store = InMemoryEngineStore([github]);
    await pumpApp(tester, store);

    // Unchanged form closes without asking.
    await tapAndSettle(tester, row('GitHub'));
    await tapAndSettle(tester, dialogButton('Cancel'));
    expect(find.byType(AlertDialog), findsNothing);

    await tapAndSettle(tester, row('GitHub'));
    await fillForm(tester, name: 'Changed');
    await tapAndSettle(tester, dialogButton('Cancel'));
    expect(find.text('Discard changes?'), findsOneWidget);

    await tapAndSettle(tester, button('Cancel').last);
    expect(find.text('Edit search engine'), findsOneWidget, reason: 'kept');

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await tapAndSettle(tester, button('Discard'));
    expect(find.byType(AlertDialog), findsNothing);
    expect(store.engines.single.name, 'GitHub');
  });

  testWidgets('deletes an engine after confirmation', (tester) async {
    final store = InMemoryEngineStore([github, youtube]);
    await pumpApp(tester, store);

    final deleteGitHub = find.descendant(
      of: row('GitHub'),
      matching: find.byTooltip('Delete'),
    );
    await tapAndSettle(tester, deleteGitHub);
    expect(find.text('Delete “GitHub”?'), findsOneWidget);
    await tapAndSettle(tester, button('Cancel'));
    expect(store.engines, hasLength(2));

    await tapAndSettle(tester, deleteGitHub);
    await tapAndSettle(tester, dialogButton('Delete'));
    expect(store.engines, [youtube]);
    expect(row('GitHub'), findsNothing);
    expect(find.text('“GitHub” deleted'), findsOneWidget);
  });

  testWidgets('opens the test URL with the encoded search terms', (
    tester,
  ) async {
    final opener = FakeUrlOpener();
    await pumpApp(tester, InMemoryEngineStore([github]), opener: opener);
    await tapAndSettle(tester, row('GitHub'));

    final open = button('Open in browser');
    expect(tester.widget<ButtonStyleButton>(open).enabled, isFalse);
    await tester.enterText(field('Search terms'), 'flutter yaru');
    await tester.pump();
    await tapAndSettle(tester, open);
    expect(opener.opened, [
      Uri.parse('https://github.com/search?q=flutter%20yaru'),
    ]);

    opener.succeeds = false;
    await tapAndSettle(tester, open);
    expect(find.text('The browser couldn\'t be opened.'), findsOneWidget);
  });

  testWidgets('keeps the form open and explains a write failure', (
    tester,
  ) async {
    final store = InMemoryEngineStore([github])
      ..failNextWrite = StorageWriteException(
        '/data/engines.json',
        const FileSystemExceptionStub('No space left on device'),
      );
    await pumpApp(tester, store);
    await tapAndSettle(tester, row('GitHub'));
    await fillForm(tester, name: 'Renamed');
    await tapAndSettle(tester, dialogButton('Save'));

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.textContaining('No space left on device'), findsOneWidget);
    expect(store.engines.single.name, 'GitHub');

    await tapAndSettle(tester, dialogButton('Save'));
    expect(store.engines.single.name, 'Renamed');
  });

  testWidgets('keyboard: Ctrl+N adds, Delete on a row asks to delete', (
    tester,
  ) async {
    await pumpApp(tester, InMemoryEngineStore([github]));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(find.text('New search engine'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    await tester.tap(row('GitHub'), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    expect(find.text('Edit'), findsWidgets, reason: 'context menu');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    // Focus the row (the ListTile's InkWell) without activating it.
    Focus.of(
      tester.element(
        find.descendant(
          of: row('GitHub'),
          matching: find.textContaining('GitHub', findRichText: true),
        ),
      ),
    ).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await tester.pumpAndSettle();
    expect(find.text('Delete “GitHub”?'), findsOneWidget);

    // Enter on the focused row edits it.
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    Focus.of(
      tester.element(
        find.descendant(
          of: row('GitHub'),
          matching: find.textContaining('GitHub', findRichText: true),
        ),
      ),
    ).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Edit search engine'), findsOneWidget);
  });

  group('load failure', () {
    testWidgets('an invalid file offers to start empty, keeping the file', (
      tester,
    ) async {
      final store = InMemoryEngineStore()
        ..readFailure = const StorageFormatException(
          '/data/seaman/engines.json',
          CollectionFormatException(
            CollectionFormatError.invalidJson,
            detail: 'Unexpected end of input',
          ),
        );
      await pumpApp(tester, store);

      expect(
        find.text('Your search engines couldn\'t be loaded'),
        findsOneWidget,
      );
      expect(find.textContaining('Unexpected end of input'), findsOneWidget);
      expect(find.text('File: /data/seaman/engines.json'), findsOneWidget);
      expect(find.byTooltip('Add search engine (Ctrl+N)'), findsOneWidget);
      final add = tester.widget<YaruIconButton>(
        find.widgetWithIcon(YaruIconButton, YaruIcons.plus),
      );
      expect(add.onPressed, isNull, reason: 'no edits while failed');

      await tapAndSettle(tester, button('Start with an empty collection'));
      await tapAndSettle(tester, dialogButton('Rename and start empty'));
      expect(find.text('No search engines yet'), findsOneWidget);
      expect(
        find.text(
          'The previous file was kept as ${InMemoryEngineStore.invalidMovedTo}.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a newer format version is explained and not moved', (
      tester,
    ) async {
      final store = InMemoryEngineStore()
        ..readFailure = const StorageFormatException(
          '/data/seaman/engines.json',
          CollectionFormatException(
            CollectionFormatError.unsupportedVersion,
            detail: '2',
          ),
        );
      await pumpApp(tester, store);
      expect(
        find.text('The data file was saved by a newer version of Seaman.'),
        findsOneWidget,
      );
    });

    testWidgets('retry and open folder', (tester) async {
      final opener = FakeUrlOpener();
      final store = InMemoryEngineStore([github])
        ..readFailure = const StorageReadException(
          '/data/seaman/engines.json',
          FileSystemExceptionStub('Permission denied'),
        );
      await pumpApp(tester, store, opener: opener);
      expect(find.textContaining('Permission denied'), findsOneWidget);
      expect(
        button('Start with an empty collection'),
        findsNothing,
        reason: 'only offered for invalid data',
      );

      await tapAndSettle(tester, button('Open folder'));
      expect(opener.opened, [Uri.directory('/data/seaman')]);

      store.readFailure = null;
      await tapAndSettle(tester, button('Try again'));
      expect(row('GitHub'), findsOneWidget);
    });
  });
}

/// A plain exception with a message, standing in for I/O errors.
final class FileSystemExceptionStub implements Exception {
  const FileSystemExceptionStub(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Store whose first read stays pending until [complete] is called.
final class _PendingStore implements EngineStore {
  final _completer = Completer<List<SearchEngine>>();

  void complete(List<SearchEngine> engines) => _completer.complete(engines);

  @override
  Future<List<SearchEngine>> read() => _completer.future;

  @override
  Future<List<SearchEngine>> update(
    List<SearchEngine> Function(List<SearchEngine>) transform,
  ) => throw UnimplementedError();

  @override
  Future<String?> moveAsideInvalid() => throw UnimplementedError();
}
