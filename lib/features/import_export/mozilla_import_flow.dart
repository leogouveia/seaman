import 'package:material_ui/material_ui.dart';

import '../../app/app_services.dart';
import '../../integrations/mozilla/mozilla_import_mapper.dart';
import '../../integrations/mozilla/mozilla_search_reader.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/storage_messages.dart';
import '../../shared/widgets/message_dialog.dart';
import '../engines/engines_controller.dart';
import 'import_preview_dialog.dart';

/// Imports search engines from a Firefox or Zen `search.json.mozlz4` chosen
/// by the user: choose the file → read it (read only) → preview and resolve
/// conflicts → apply in one atomic write → show a report.
Future<void> importFromMozilla(
  BuildContext context, {
  required EnginesController controller,
  required AppServices services,
}) async {
  final l10n = AppLocalizations.of(context);
  final path = await services.pickFile(
    confirmLabel: l10n.importPickConfirm,
    typeLabel: l10n.importFileType,
    extensions: const ['mozlz4', 'json'],
    initialDirectories: services.mozillaProfileRoots,
  );
  if (path == null || !context.mounted) return;

  final MozillaSearchImport data;
  try {
    data = await services.mozillaReader.read(path);
  } on MozillaReadException catch (e) {
    if (!context.mounted) return;
    await showMessageDialog(
      context,
      title: l10n.importFailedTitle,
      message: mozillaReadErrorMessage(l10n, e),
    );
    return;
  }
  if (!context.mounted) return;
  if (data.engines.isEmpty) {
    await showMessageDialog(
      context,
      title: l10n.importFailedTitle,
      message: l10n.importNoEngines,
    );
    return;
  }

  final notImportable = [
    for (final engine in data.engines)
      if (engine case MozillaSkippedEngine(:final record, :final reason))
        (
          name: record.name ?? record.id ?? '—',
          reason: switch (reason) {
            MozillaSkipReason.notUserEngine => l10n.importSkipNotUser,
            MozillaSkipReason.noSearchUrl => l10n.importSkipNoUrl,
            MozillaSkipReason.postMethod => l10n.importSkipPost,
          },
        ),
  ];
  final outcome = await showImportPreviewDialog(
    context,
    controller: controller,
    source: path,
    candidates: [
      for (final engine in data.engines)
        if (engine case MozillaImportableEngine(:final draft))
          (draft: draft, preferredId: null),
    ],
    notImportable: notImportable,
    warning: data.isTestedVersion
        ? null
        : l10n.importUntestedVersion(data.version?.toString() ?? '?'),
    openUrl: services.openUrl,
  );
  if (outcome == null || !context.mounted) return;
  await showImportReport(context, outcome, notImportable: notImportable.length);
}

String mozillaReadErrorMessage(AppLocalizations l10n, MozillaReadException e) =>
    switch (e.error) {
      MozillaReadError.unreadable => l10n.importUnreadable(
        e.cause == null ? e.path : describeError(e.cause!),
      ),
      MozillaReadError.tooLarge => l10n.importTooLarge,
      MozillaReadError.corrupt => l10n.importCorrupt,
      MozillaReadError.notSearchFile => l10n.importNotSearchFile,
    };
