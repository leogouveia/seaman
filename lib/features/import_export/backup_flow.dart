import 'package:material_ui/material_ui.dart';

import '../../app/app_services.dart';
import '../../data/backup_file_service.dart';
import '../../data/engine_collection_codec.dart';
import '../../domain/search_engine.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/storage_messages.dart';
import '../../shared/widgets/confirmation_dialog.dart';
import '../../shared/widgets/message_dialog.dart';
import '../engines/engines_controller.dart';
import 'import_preview_dialog.dart';

/// Saves the whole collection as a backup at a location chosen by the user.
/// Replacing an existing file is confirmed first and keeps it as `.bak`.
Future<void> exportBackup(
  BuildContext context, {
  required List<SearchEngine> engines,
  required AppServices services,
  DateTime Function() now = DateTime.now,
}) async {
  final l10n = AppLocalizations.of(context);
  final path = await services.pickSaveLocation(
    suggestedName: backupFileName(now()),
    confirmLabel: l10n.backupExportConfirm,
  );
  if (path == null || !context.mounted) return;

  try {
    if (await services.backupFiles.exists(path)) {
      if (!context.mounted) return;
      final confirmed = await showConfirmationDialog(
        context,
        title: l10n.backupReplaceTitle,
        message: l10n.backupReplaceMessage(path, '$path.bak'),
        confirmLabel: l10n.backupReplaceConfirm,
      );
      if (!confirmed) return;
    }
    await services.backupFiles.write(path, engines);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(l10n.backupSaved(engines.length, path))),
      );
  } on BackupFileException catch (e) {
    if (!context.mounted) return;
    await showMessageDialog(
      context,
      title: l10n.backupFailedTitle,
      message: backupErrorMessage(l10n, e),
    );
  }
}

/// `seaman-backup-YYYY-MM-DD.json`, in local time.
String backupFileName(DateTime time) {
  String two(int n) => n.toString().padLeft(2, '0');
  return 'seaman-backup-${time.year}-${two(time.month)}-${two(time.day)}.json';
}

/// Imports a backup chosen by the user, through the same preview as other
/// imports. Engines keep their ids unless the id is already in use.
Future<void> importBackup(
  BuildContext context, {
  required EnginesController controller,
  required AppServices services,
}) async {
  final l10n = AppLocalizations.of(context);
  final path = await services.pickFile(
    confirmLabel: l10n.importPickConfirm,
    typeLabel: l10n.backupFileType,
    extensions: const ['json'],
  );
  if (path == null || !context.mounted) return;

  final List<SearchEngine> engines;
  try {
    engines = await services.backupFiles.read(path);
  } on BackupFileException catch (e) {
    if (!context.mounted) return;
    await showMessageDialog(
      context,
      title: l10n.importFailedTitle,
      message: backupErrorMessage(l10n, e),
    );
    return;
  }
  if (!context.mounted) return;
  if (engines.isEmpty) {
    await showMessageDialog(
      context,
      title: l10n.importFailedTitle,
      message: l10n.importNoEngines,
    );
    return;
  }

  final outcome = await showImportPreviewDialog(
    context,
    controller: controller,
    source: path,
    candidates: [
      for (final engine in engines)
        (draft: engine.toDraft(), preferredId: engine.id),
    ],
    openUrl: services.openUrl,
  );
  if (outcome == null || !context.mounted) return;
  await showImportReport(context, outcome);
}

String backupErrorMessage(AppLocalizations l10n, BackupFileException e) =>
    switch ((e.error, e.cause)) {
      (BackupFileError.unwritable, final cause) => l10n.backupUnwritable(
        cause == null ? e.path : describeError(cause),
      ),
      (BackupFileError.unreadable, final cause) => l10n.importUnreadable(
        cause == null ? e.path : describeError(cause),
      ),
      (BackupFileError.tooLarge, _) => l10n.backupTooLarge,
      (
        BackupFileError.invalidContent,
        CollectionFormatException(:final error, :final detail),
      ) =>
        switch (error) {
          CollectionFormatError.unsupportedVersion => l10n.backupNewerVersion(
            detail ?? '?',
          ),
          CollectionFormatError.invalidJson ||
          CollectionFormatError.notAnObject ||
          CollectionFormatError.wrongFormat => l10n.backupNotBackup,
          _ => l10n.backupDamaged(
            detail == null ? error.name : '${error.name}: $detail',
          ),
        },
      (BackupFileError.invalidContent, _) => l10n.backupNotBackup,
    };
