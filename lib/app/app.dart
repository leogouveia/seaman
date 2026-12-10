import 'package:material_ui/material_ui.dart';
import 'package:yaru/yaru.dart';

import '../features/engines/engines_controller.dart';
import '../features/engines/engines_page.dart';
import '../l10n/app_localizations.dart';
import 'app_services.dart';
import 'dconf_profile.dart' show canReadDconfAccent;
import 'window_frame.dart';

/// Root widget: Yaru theming (light, dark and high contrast follow the
/// desktop settings), localization and the main window.
class SeamanApp extends StatelessWidget {
  const SeamanApp({
    super.key,
    required this.enginesController,
    required this.services,
    this.followDesktopAccent = true,
  });

  final EnginesController enginesController;
  final AppServices services;

  /// When `false`, Yaru does not read the accent color from dconf and uses
  /// its default variant. See [canReadDconfAccent].
  final bool followDesktopAccent;

  @override
  Widget build(BuildContext context) {
    return YaruTheme(
      data: followDesktopAccent
          ? const YaruThemeData()
          : const YaruThemeData(variant: YaruVariant.orange),
      builder: (context, yaru, child) => MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        debugShowCheckedModeBanner: false,
        theme: yaru.theme,
        darkTheme: yaru.darkTheme,
        highContrastTheme: yaruHighContrastLight,
        highContrastDarkTheme: yaruHighContrastDark,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          // Material, Cupertino (used by some text editing widgets) and
          // widgets localizations.
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => WindowFrame(child: child!),
        home: EnginesPage(controller: enginesController, services: services),
      ),
    );
  }
}
