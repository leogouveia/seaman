import 'package:material_ui/material_ui.dart';

import '../../app/app_services.dart';
import '../../domain/search_engine.dart';
import '../../integrations/mozilla/mozilla_policy.dart';
import '../../integrations/mozilla/policy_file_service.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/storage_messages.dart';
import '../../shared/widgets/confirmation_dialog.dart';
import '../../shared/widgets/message_dialog.dart';
import 'engine_selection_dialog.dart';
import 'policy_instructions_dialog.dart';

/// Exports search engines to a Firefox `policies.json` chosen by the user:
/// select engines → choose the file → confirm changes to an existing file →
/// write atomically → show installation instructions.
///
/// Nothing is written before the user confirms, and an existing policy is
/// only updated (never replaced) after showing what will change.
Future<void> exportMozillaPolicy(
  BuildContext context, {
  required List<SearchEngine> engines,
  required AppServices services,
}) async {
  final l10n = AppLocalizations.of(context);
  final selection = await showPolicyExportSelectionDialog(context, engines);
  if (selection == null || !context.mounted) return;

  final path = await services.pickSaveLocation(
    suggestedName: 'policies.json',
    confirmLabel: l10n.exportConfirmButton,
  );
  if (path == null || !context.mounted) return;

  try {
    final plan = await services.policyFiles.plan(path, selection);
    if (!context.mounted) return;
    if (plan.replacesExistingFile && !await _confirmMerge(context, plan)) {
      return;
    }
    await services.policyFiles.write(plan);
    if (!context.mounted) return;
    await showPolicyInstructionsDialog(context, savedPath: path);
  } on PolicyFileException catch (e) {
    if (!context.mounted) return;
    await showMessageDialog(
      context,
      title: l10n.exportFailedTitle,
      message: policyFileErrorMessage(l10n, e),
    );
  }
}

Future<bool> _confirmMerge(BuildContext context, PolicyExportPlan plan) {
  final l10n = AppLocalizations.of(context);
  final export = plan.export;
  return showConfirmationDialog(
    context,
    title: l10n.exportMergeTitle,
    message: [
      l10n.exportMergeMessage(plan.path),
      l10n.exportMergeSummary(
        export.added,
        export.replaced,
        export.keptEngines,
        export.keptPolicies,
      ),
      l10n.exportMergeBackup('${plan.path}.bak'),
    ].join('\n\n'),
    confirmLabel: l10n.exportMergeConfirm,
  );
}

String policyFileErrorMessage(AppLocalizations l10n, PolicyFileException e) {
  final detail = switch (e.cause) {
    PolicyFormatException(:final error, :final detail) =>
      detail == null ? error.name : '${error.name}: $detail',
    final cause => describeError(cause),
  };
  return switch (e.error) {
    PolicyFileError.unreadable => l10n.policyUnreadable(detail),
    PolicyFileError.invalidContent => l10n.policyInvalid(detail),
    PolicyFileError.unwritable => l10n.policyUnwritable(detail),
  };
}
