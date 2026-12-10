import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:yaru/yaru.dart';

import 'app/app.dart';
import 'app/app_services.dart';
import 'app/dconf_profile.dart';
import 'data/data_directory.dart';
import 'data/json_engine_store.dart';
import 'data/search_engine_repository.dart';
import 'features/engines/engines_controller.dart';
import 'integrations/mozilla/mozilla_search_reader.dart';
import 'shared/file_pickers.dart';
import 'shared/url_opener.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await YaruWindowTitleBar.ensureInitialized();

  final environment = Platform.environment;
  final store = JsonEngineStore(
    File(p.join(resolveDataDirectory(environment), 'engines.json')),
  );
  final enginesController = EnginesController(SearchEngineRepository(store));
  unawaited(enginesController.load());

  runApp(
    SeamanApp(
      enginesController: enginesController,
      services: AppServices(
        openUrl: openWithDesktop,
        pickSaveLocation: pickSaveLocationWithDialog,
        pickFile: pickFileWithDialog,
        mozillaProfileRoots: mozillaProfileRoots(environment),
      ),
      followDesktopAccent: canReadDconfAccent(
        environment: environment,
        readLines: _readLinesOrNull,
      ),
    ),
  );
}

List<String>? _readLinesOrNull(String path) {
  try {
    return File(path).readAsLinesSync();
  } on FileSystemException {
    return null;
  }
}
