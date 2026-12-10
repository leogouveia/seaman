import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:seaman/domain/search_engine.dart';
import 'package:seaman/integrations/mozilla/mozilla_policy.dart';
import 'package:seaman/integrations/mozilla/policy_file_service.dart';
import 'package:yaru/yaru.dart';

import '../../support/app_harness.dart';
import '../../support/engines.dart';
import '../../support/in_memory_engine_store.dart';

/// [PolicyFileService] over an in-memory file map (real file I/O does not
/// complete under the widget test clock; the real service has its own tests).
final class FakePolicyFiles extends PolicyFileService {
  FakePolicyFiles([Map<String, String>? files]) : files = files ?? {};

  final Map<String, String> files;
  PolicyFileException? failWrite;

  @override
  Future<PolicyExportPlan> plan(
    String path,
    Iterable<SearchEngine> engines,
  ) async {
    final existing = files[path];
    if (existing == null) {
      return PolicyExportPlan(
        path: path,
        export: MozillaPolicyExporter.create(engines),
        replacesExistingFile: false,
      );
    }
    try {
      return PolicyExportPlan(
        path: path,
        export: MozillaPolicyExporter.mergeInto(existing, engines),
        replacesExistingFile: true,
      );
    } on PolicyFormatException catch (e) {
      throw PolicyFileException(path, PolicyFileError.invalidContent, e);
    }
  }

  @override
  Future<void> write(PolicyExportPlan plan) async {
    final failure = failWrite;
    if (failure != null) throw failure;
    files[plan.path] = plan.export.content;
  }
}

void main() {
  const path = '/home/user/policies.json';
  final github = engine(id: 'gh', name: 'GitHub', alias: '@gh');
  final youtube = engine(
    id: 'yt',
    name: 'YouTube',
    alias: '@yt',
    urlTemplate: 'https://www.youtube.com/results?search_query={searchTerms}',
  );

  Finder button(String label) => find.ancestor(
    of: find.text(label),
    matching: find.bySubtype<ButtonStyleButton>(),
  );

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openExport(WidgetTester tester) async {
    await tapAndSettle(tester, find.byTooltip('Main menu'));
    await tapAndSettle(tester, find.text('Export Firefox policy…'));
  }

  List<String> exportedNames(String content) {
    final add =
        (((jsonDecode(content) as Map)['policies'] as Map)['SearchEngines']
                as Map)['Add']
            as List;
    return [for (final entry in add) (entry as Map)['Name'] as String];
  }

  testWidgets('exports the selected engines and shows instructions', (
    tester,
  ) async {
    final files = FakePolicyFiles();
    final picker = FakeSavePicker(path);
    await pumpApp(
      tester,
      InMemoryEngineStore([github, youtube]),
      savePicker: picker,
      policyFiles: files,
    );

    await openExport(tester);
    expect(find.text('2 search engines selected'), findsOneWidget);
    await tapAndSettle(
      tester,
      find.widgetWithText(YaruCheckboxListTile, 'YouTube'),
    );
    expect(find.text('1 search engine selected'), findsOneWidget);
    await tapAndSettle(tester, button('Choose file…'));

    expect(picker.suggestedNames, ['policies.json']);
    expect(exportedNames(files.files[path]!), ['GitHub']);
    expect(find.text('Install the policy'), findsOneWidget);
    expect(find.text(path), findsOneWidget);
    expect(find.text('/etc/firefox/policies/policies.json'), findsOneWidget);
    expect(
      find.textContaining('builtins.readFile ./policies.json'),
      findsOneWidget,
    );
    expect(find.text('/etc/zen/policies/policies.json'), findsOneWidget);
    expect(
      find.textContaining('environment.etc."zen/policies/policies.json"'),
      findsOneWidget,
    );
    await tapAndSettle(tester, button('Close'));
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('requires a selection without duplicate names', (tester) async {
    await pumpApp(
      tester,
      InMemoryEngineStore([
        github,
        engine(id: 'gh2', name: 'github', alias: '@gh2'),
      ]),
    );
    await openExport(tester);
    expect(find.textContaining('share a name: GitHub, github'), findsOneWidget);
    final choose = button('Choose file…');
    expect(tester.widget<ButtonStyleButton>(choose).enabled, isFalse);

    await tapAndSettle(tester, button('Select none'));
    expect(find.text('No search engines selected'), findsOneWidget);
    expect(tester.widget<ButtonStyleButton>(choose).enabled, isFalse);
  });

  testWidgets('cancelling the file dialog writes nothing', (tester) async {
    final files = FakePolicyFiles();
    await pumpApp(
      tester,
      InMemoryEngineStore([github]),
      savePicker: FakeSavePicker(),
      policyFiles: files,
    );
    await openExport(tester);
    await tapAndSettle(tester, button('Choose file…'));
    expect(files.files, isEmpty);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('asks before updating an existing policy file', (tester) async {
    const original = '{"policies": {"DisableTelemetry": true}}';
    final files = FakePolicyFiles({path: original});
    await pumpApp(
      tester,
      InMemoryEngineStore([github]),
      savePicker: FakeSavePicker(path),
      policyFiles: files,
    );

    await openExport(tester);
    await tapAndSettle(tester, button('Choose file…'));
    expect(find.text('Update the existing policy file?'), findsOneWidget);
    expect(
      find.textContaining(
        'Added: 1 · Replaced: 0 · Other search engines kept: 0 · '
        'Other policies kept: 1',
      ),
      findsOneWidget,
    );
    await tapAndSettle(tester, button('Cancel'));
    expect(files.files[path], original);

    await openExport(tester);
    await tapAndSettle(tester, button('Choose file…'));
    await tapAndSettle(tester, button('Update file'));
    expect(files.files[path], contains('DisableTelemetry'));
    expect(exportedNames(files.files[path]!), ['GitHub']);
  });

  testWidgets('explains why an existing file cannot be updated', (
    tester,
  ) async {
    final files = FakePolicyFiles({path: 'not json'});
    await pumpApp(
      tester,
      InMemoryEngineStore([github]),
      savePicker: FakeSavePicker(path),
      policyFiles: files,
    );
    await openExport(tester);
    await tapAndSettle(tester, button('Choose file…'));
    expect(find.text('The policy couldn\'t be exported'), findsOneWidget);
    expect(find.textContaining('Choose another file name'), findsOneWidget);
    expect(files.files[path], 'not json');
  });

  testWidgets('export is unavailable without engines', (tester) async {
    await pumpApp(tester, InMemoryEngineStore());
    await tapAndSettle(tester, find.byTooltip('Main menu'));
    final item = tester.widget<PopupMenuItem<Object?>>(
      find.ancestor(
        of: find.text('Export Firefox policy…'),
        matching: find.bySubtype<PopupMenuItem<Object?>>(),
      ),
    );
    expect(item.enabled, isFalse);
  });
}
