import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seaman/app/app.dart';
import 'package:seaman/app/app_services.dart';
import 'package:seaman/data/backup_file_service.dart';
import 'package:seaman/data/engine_store.dart';
import 'package:seaman/data/search_engine_repository.dart';
import 'package:seaman/features/engines/engines_controller.dart';
import 'package:seaman/integrations/mozilla/mozilla_search_reader.dart';
import 'package:seaman/integrations/mozilla/policy_file_service.dart';

/// Records URLs instead of opening them.
final class FakeUrlOpener {
  FakeUrlOpener({this.succeeds = true});

  bool succeeds;
  final opened = <Uri>[];

  Future<bool> call(Uri uri) async {
    opened.add(uri);
    return succeeds;
  }
}

/// Answers save dialogs with [path] (`null` = cancelled) and records the
/// suggested names.
final class FakeSavePicker {
  FakeSavePicker([this.path]);

  String? path;
  final suggestedNames = <String>[];

  Future<String?> call({
    required String suggestedName,
    required String confirmLabel,
  }) async {
    suggestedNames.add(suggestedName);
    return path;
  }
}

/// Answers open dialogs with [path] (`null` = cancelled) and records the
/// initial directories offered.
final class FakeFilePicker {
  FakeFilePicker([this.path]);

  String? path;
  final initialDirectories = <List<String>>[];

  Future<String?> call({
    required String confirmLabel,
    required String typeLabel,
    required List<String> extensions,
    List<String> initialDirectories = const [],
  }) async {
    this.initialDirectories.add(initialDirectories);
    return path;
  }
}

/// Pumps the whole app over [store] and starts loading it; unless
/// [waitForLoad] is false, waits until the collection is shown.
Future<EnginesController> pumpApp(
  WidgetTester tester,
  EngineStore store, {
  FakeUrlOpener? opener,
  FakeSavePicker? savePicker,
  FakeFilePicker? filePicker,
  MozillaSearchReader mozillaReader = const MozillaSearchReader(),
  BackupFileService backupFiles = const BackupFileService(),
  PolicyFileService policyFiles = const PolicyFileService(),
  bool waitForLoad = true,
}) async {
  // The Yaru title bar asks the native window plugin for the window state;
  // answer like a normal, active window instead of failing on a missing
  // plugin.
  final messenger = tester.binding.defaultBinaryMessenger
    ..setMockMethodCallHandler(
      _yaruWindow,
      (call) async => call.method == 'state'
          ? const <String, Object?>{'active': true, 'closable': true}
          : null,
    )
    // State change events: accept listening, never send any.
    ..setMockMethodCallHandler(_yaruWindowEvents, (call) async => null);
  addTearDown(() {
    messenger
      ..setMockMethodCallHandler(_yaruWindow, null)
      ..setMockMethodCallHandler(_yaruWindowEvents, null);
  });
  tester.view.physicalSize = const Size(1000, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final controller = EnginesController(
    SearchEngineRepository(store, generateId: _sequentialIds()),
  );
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    SeamanApp(
      enginesController: controller,
      services: AppServices(
        openUrl: (opener ?? FakeUrlOpener()).call,
        pickSaveLocation: (savePicker ?? FakeSavePicker()).call,
        pickFile: (filePicker ?? FakeFilePicker()).call,
        mozillaReader: mozillaReader,
        backupFiles: backupFiles,
        mozillaProfileRoots: const ['/profiles/firefox'],
        policyFiles: policyFiles,
      ),
    ),
  );
  final loading = controller.load();
  if (waitForLoad) {
    await loading;
    await tester.pumpAndSettle();
  }
  return controller;
}

const _yaruWindow = MethodChannel('yaru_window');
const _yaruWindowEvents = MethodChannel('yaru_window/events');

String Function() _sequentialIds() {
  var next = 0;
  return () => 'generated-${next++}';
}
