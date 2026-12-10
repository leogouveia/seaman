import 'package:material_ui/material_ui.dart';
import 'package:yaru/yaru.dart';

import '../../l10n/app_localizations.dart';

/// Shows a message that only needs to be acknowledged.
Future<void> showMessageDialog(
  BuildContext context, {
  required String title,
  required String message,
}) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    titlePadding: EdgeInsets.zero,
    title: YaruDialogTitleBar(
      closeSemanticLabel: AppLocalizations.of(context).close,
      title: Text(title),
    ),
    content: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460),
      child: SelectableText(message),
    ),
    actions: [
      OutlinedButton(
        autofocus: true,
        onPressed: () => Navigator.pop(context),
        child: Text(AppLocalizations.of(context).close),
      ),
    ],
  ),
);
