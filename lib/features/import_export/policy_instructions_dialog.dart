import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:yaru/yaru.dart';

import '../../l10n/app_localizations.dart';

/// Locations documented by Mozilla for Linux:
/// https://firefox-admin-docs.mozilla.org/guides/policies-configuration/
/// The Zen location follows from the same code path (`/etc/<MOZ_APP_NAME>`,
/// with `MOZ_APP_NAME` "zen" and system policies enabled in Zen 1.25.1b).
const _systemPolicyPath = '/etc/firefox/policies/policies.json';
const _distributionPolicyPath = '<firefox>/distribution/policies.json';
const _flatpakSystemPath =
    '/var/lib/flatpak/extension/org.mozilla.firefox.systemconfig/'
    '<arch>/<branch>/policies/policies.json';
const _flatpakUserPath =
    '~/.local/share/flatpak/extension/org.mozilla.firefox.systemconfig/'
    '<arch>/<branch>/policies/policies.json';
const _zenSystemPath = '/etc/zen/policies/policies.json';

/// Explains how to install an exported policy. The application never copies
/// it into system locations itself.
Future<void> showPolicyInstructionsDialog(
  BuildContext context, {
  required String savedPath,
}) => showDialog<void>(
  context: context,
  builder: (context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final fileName = p.basename(savedPath);
    final nixFirefox =
        'programs.firefox.policies =\n'
        '  (builtins.fromJSON (builtins.readFile ./$fileName)).policies;';
    final nixZen =
        'environment.etc."zen/policies/policies.json".source =\n'
        '  ./$fileName;';

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 6),
      child: Text(text, style: theme.textTheme.titleSmall),
    );
    Widget code(String text) => Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.onSurface.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(6),
      ),
      child: SelectableText(
        text,
        style: const TextStyle(fontFamily: 'UbuntuMono', package: 'yaru'),
      ),
    );

    return AlertDialog(
      titlePadding: EdgeInsets.zero,
      title: YaruDialogTitleBar(
        closeSemanticLabel: AppLocalizations.of(context).close,
        title: Text(l10n.instructionsTitle),
      ),
      content: SizedBox(
        width: 600,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.instructionsSaved),
              const SizedBox(height: 6),
              code(savedPath),
              const SizedBox(height: 6),
              Text(l10n.instructionsWhere),
              heading(l10n.instructionsFirefoxPackage),
              code(_systemPolicyPath),
              Text(l10n.instructionsFirefoxPackageAlt),
              const SizedBox(height: 6),
              code(_distributionPolicyPath),
              heading(l10n.instructionsZen),
              Text(l10n.instructionsZenHint),
              const SizedBox(height: 6),
              code(_zenSystemPath),
              heading(l10n.instructionsFlatpak),
              code(_flatpakSystemPath),
              code(_flatpakUserPath),
              heading(l10n.instructionsNixos),
              Text(l10n.instructionsNixosHint),
              const SizedBox(height: 6),
              code(nixFirefox),
              Text(l10n.instructionsNixosZen),
              const SizedBox(height: 6),
              code(nixZen),
              heading(l10n.instructionsOther),
              Text(l10n.instructionsOtherHint),
              const SizedBox(height: 16),
              Text(l10n.instructionsVerify),
              const SizedBox(height: 8),
              Text(l10n.instructionsManaged),
            ],
          ),
        ),
      ),
      actions: [
        ElevatedButton(
          autofocus: true,
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.close),
        ),
      ],
    );
  },
);
