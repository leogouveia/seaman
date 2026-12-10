import 'package:material_ui/material_ui.dart';
import 'package:yaru/yaru.dart';

import '../../l10n/app_localizations.dart';

/// Asks the user to confirm an action. Returns `true` only when the confirm
/// button was pressed; dismissing the dialog counts as a refusal.
///
/// Cancel is focused by default so that pressing Enter never performs a
/// [destructive] action by accident.
Future<bool> showConfirmationDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      final colors = Theme.of(context).colorScheme;
      return AlertDialog(
        titlePadding: EdgeInsets.zero,
        title: YaruDialogTitleBar(
          closeSemanticLabel: AppLocalizations.of(context).close,
          title: Text(title),
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Text(message),
        ),
        actions: [
          OutlinedButton(
            autofocus: true,
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            style: destructive
                ? ElevatedButton.styleFrom(
                    backgroundColor: colors.error,
                    foregroundColor: colors.onError,
                  )
                : null,
            onPressed: () => Navigator.pop(context, true),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  return confirmed ?? false;
}
