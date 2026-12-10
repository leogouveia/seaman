import 'package:material_ui/material_ui.dart';
import 'package:yaru/yaru.dart';

import '../../data/engine_store.dart';
import '../../domain/alias.dart';
import '../../domain/import_plan.dart';
import '../../domain/search_engine.dart';
import '../../domain/search_engine_validator.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/storage_messages.dart';
import '../../shared/url_opener.dart';
import '../../shared/widgets/message_dialog.dart';
import '../engines/engine_form_dialog.dart';
import '../engines/engines_controller.dart';
import '../engines/validation_messages.dart';

/// An entry of the source file that cannot be imported, with the reason.
typedef NotImportable = ({String name, String reason});

/// Shows what an import will do and lets the user choose, per engine, whether
/// to create it, replace the engine using the same alias, fix it, or leave it
/// out. Nothing is written until the user confirms.
///
/// Resolves to the outcome of the applied import, or `null` if cancelled.
Future<ImportOutcome?> showImportPreviewDialog(
  BuildContext context, {
  required EnginesController controller,
  required String source,
  required List<ImportCandidate> candidates,
  List<NotImportable> notImportable = const [],
  String? warning,
  required UrlOpener openUrl,
}) => showDialog<ImportOutcome>(
  context: context,
  builder: (_) => _ImportPreviewDialog(
    controller: controller,
    source: source,
    candidates: candidates,
    notImportable: notImportable,
    warning: warning,
    openUrl: openUrl,
  ),
);

class _ImportPreviewDialog extends StatefulWidget {
  const _ImportPreviewDialog({
    required this.controller,
    required this.source,
    required this.candidates,
    required this.notImportable,
    required this.warning,
    required this.openUrl,
  });

  final EnginesController controller;
  final String source;
  final List<ImportCandidate> candidates;
  final List<NotImportable> notImportable;
  final String? warning;
  final UrlOpener openUrl;

  @override
  State<_ImportPreviewDialog> createState() => _ImportPreviewDialogState();
}

class _ImportPreviewDialogState extends State<_ImportPreviewDialog> {
  late List<ImportItem> _items = initialImportItems(
    widget.candidates,
    widget.controller.engines,
  );
  bool _changedSince = false;
  bool _showNotImportable = false;
  String? _error;

  List<SearchEngine> get _existing => widget.controller.engines;

  void _setAction(int index, ImportAction action) => setState(
    () =>
        _items = [..._items]..[index] = _items[index].copyWith(action: action),
  );

  /// The action that "include" means for an item with [status].
  static ImportAction _includeAction(ImportStatus status) =>
      status is ImportAliasConflict
      ? ImportAction.replace
      : ImportAction.create;

  void _setIncluded(int index, ImportStatus status, bool included) =>
      _setAction(index, included ? _includeAction(status) : ImportAction.skip);

  void _selectAll(bool include) => setState(() {
    _items = [
      for (final item in _items)
        () {
          final status = importStatus(item.draft, _existing);
          final selectable =
              status is ImportNew || status is ImportAliasConflict;
          if (!include) return item.copyWith(action: ImportAction.skip);
          return selectable
              ? item.copyWith(action: _includeAction(status))
              : item;
        }(),
    ];
  });

  /// Replaces an item's values after a fix. A replacement the user chose is
  /// kept while the alias still conflicts; otherwise the item gets the
  /// default action for its new status.
  void _changeDraft(int index, SearchEngineDraft draft) {
    final item = _items[index];
    final status = importStatus(draft, _existing);
    final keepReplace =
        item.action == ImportAction.replace && status is ImportAliasConflict;
    setState(
      () => _items = [..._items]
        ..[index] = item.copyWith(
          draft: draft,
          action: keepReplace
              ? ImportAction.replace
              : defaultImportAction(status),
        ),
    );
  }

  void _addPrefix(int index) {
    final draft = _items[index].draft;
    _changeDraft(index, _withAlias(draft, _prefixed(draft.alias)));
  }

  Future<void> _edit(int index) async {
    final edited = await showEngineFormDialog(
      context,
      initial: _items[index].draft.toEngine('import-$index'),
      // Conflicts with the collection are resolved in this preview, so the
      // form only checks the values themselves.
      existing: const [],
      onSave: (_) async => const OperationSucceeded(),
      openUrl: widget.openUrl,
    );
    if (edited != null && mounted) _changeDraft(index, edited);
  }

  Future<void> _apply() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _changedSince = false;
      _error = null;
    });
    final (result, outcome) = await widget.controller.applyImport(_items);
    if (!mounted) return;
    switch (result) {
      case OperationSucceeded():
        Navigator.pop(context, outcome);
      case OperationFailed(error: ImportConflictException()):
        setState(() => _changedSince = true);
      case OperationFailed(error: final StorageException e):
        setState(() => _error = storageErrorMessage(l10n, e));
      case OperationFailed(:final error):
        setState(() => _error = describeError(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final assessments = assessImport(_items, _existing);
        final included = _items.where((item) => item.included).toList();
        final created = included
            .where((item) => item.action == ImportAction.create)
            .length;
        final canApply =
            included.isNotEmpty &&
            assessments.every((a) => a.problem == null) &&
            widget.controller.state is EnginesReady &&
            !widget.controller.busy;
        final height = (MediaQuery.sizeOf(context).height * 0.6).clamp(
          240.0,
          560.0,
        );

        return AlertDialog(
          titlePadding: EdgeInsets.zero,
          title: YaruDialogTitleBar(
            closeSemanticLabel: AppLocalizations.of(context).close,
            title: Text(l10n.importTitle),
          ),
          content: SizedBox(
            width: 640,
            height: height,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.importSource(widget.source),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
                if (widget.warning case final warning?)
                  _Notice(icon: YaruIcons.warning, text: warning),
                if (_items.isEmpty)
                  _Notice(
                    icon: YaruIcons.warning,
                    text: l10n.importNoneImportable,
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.importSummary(
                            created,
                            included.length - created,
                          ),
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      TextButton(
                        onPressed: () => _selectAll(true),
                        child: Text(l10n.selectAll),
                      ),
                      TextButton(
                        onPressed: () => _selectAll(false),
                        child: Text(l10n.selectNone),
                      ),
                    ],
                  ),
                const Divider(height: 1),
                Expanded(
                  child: ListView(
                    children: [
                      for (final (index, item) in _items.indexed)
                        _ImportRow(
                          item: item,
                          assessment: assessments[index],
                          onIncludedChanged: (value) => _setIncluded(
                            index,
                            assessments[index].status,
                            value,
                          ),
                          onAddPrefix: () => _addPrefix(index),
                          onEdit: () => _edit(index),
                        ),
                      if (widget.notImportable.isNotEmpty) ...[
                        const Divider(height: 1),
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                          ),
                          title: Text(
                            l10n.importSkippedTitle(
                              widget.notImportable.length,
                            ),
                          ),
                          trailing: Icon(
                            _showNotImportable
                                ? YaruIcons.pan_up
                                : YaruIcons.pan_down,
                          ),
                          onTap: () => setState(
                            () => _showNotImportable = !_showNotImportable,
                          ),
                        ),
                        if (_showNotImportable)
                          for (final entry in widget.notImportable)
                            ListTile(
                              dense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              title: Text(entry.name),
                              subtitle: Text(entry.reason),
                            ),
                      ],
                    ],
                  ),
                ),
                if (_changedSince)
                  _Notice(
                    icon: YaruIcons.warning,
                    text: l10n.importChangedSince,
                    color: theme.colorScheme.error,
                  ),
                if (_error case final error?)
                  _Notice(
                    icon: YaruIcons.warning,
                    text: error,
                    color: theme.colorScheme.error,
                  ),
              ],
            ),
          ),
          actions: [
            OutlinedButton(
              onPressed: widget.controller.busy
                  ? null
                  : () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: canApply ? _apply : null,
              child: Text(l10n.importButton(included.length)),
            ),
          ],
        );
      },
    );
  }
}

class _ImportRow extends StatelessWidget {
  const _ImportRow({
    required this.item,
    required this.assessment,
    required this.onIncludedChanged,
    required this.onAddPrefix,
    required this.onEdit,
  });

  final ImportItem item;
  final ImportAssessment assessment;
  final ValueChanged<bool> onIncludedChanged;
  final VoidCallback onAddPrefix;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final status = assessment.status;
    final selectable =
        item.included || status is ImportNew || status is ImportAliasConflict;
    final (statusText, isError) = _statusText(l10n);
    final canAddPrefix =
        status is ImportInvalid &&
        status.validation.alias == AliasError.missingPrefix;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      onTap: selectable ? () => onIncludedChanged(!item.included) : null,
      leading: Checkbox(
        semanticLabel: item.draft.name.trim(),
        value: item.included,
        onChanged: selectable
            ? (value) => onIncludedChanged(value ?? false)
            : null,
      ),
      title: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: item.draft.name.trim()),
            const TextSpan(text: '  '),
            TextSpan(
              text: item.draft.alias.trim(),
              style: TextStyle(color: theme.colorScheme.primary),
            ),
          ],
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.draft.urlTemplate.trim(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            statusText,
            style: isError ? TextStyle(color: theme.colorScheme.error) : null,
          ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (canAddPrefix)
            Tooltip(
              message: l10n.importAddPrefixTooltip(_prefixed(item.draft.alias)),
              child: TextButton(
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: onAddPrefix,
                child: Text(l10n.importAddPrefix),
              ),
            ),
          YaruIconButton(
            tooltip: l10n.importEditTooltip,
            icon: const Icon(YaruIcons.pen),
            onPressed: onEdit,
          ),
        ],
      ),
    );
  }

  (String, bool) _statusText(AppLocalizations l10n) {
    final status = assessment.status;
    if (status case ImportInvalid(:final validation)) {
      return (_firstError(l10n, validation), true);
    }
    return switch (assessment.problem) {
      ImportProblem.duplicateInImport => (l10n.importProblemDuplicate, true),
      ImportProblem.aliasInUse ||
      ImportProblem.nothingToReplace => (l10n.importProblemChanged, true),
      ImportProblem.invalid || null => switch (status) {
        ImportNew() => (l10n.importStatusNew, false),
        ImportIdentical() => (l10n.importStatusIdentical, false),
        ImportAliasConflict(:final existing) => (
          item.action == ImportAction.replace
              ? l10n.importStatusReplaces(existing.name)
              : l10n.importStatusConflict(existing.name),
          false,
        ),
        ImportInvalid() => throw StateError('handled above'),
      },
    };
  }

  static String _firstError(AppLocalizations l10n, ValidationResult result) => [
    l10n.nameError(result.name),
    l10n.aliasError(result.alias),
    l10n.urlTemplateError(result.urlTemplate),
    l10n.iconUrlError(result.iconUrl),
  ].nonNulls.first;
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text, this.color});

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: TextStyle(color: color)),
        ),
      ],
    ),
  );
}

String _prefixed(String alias) => '${AliasPolicy.prefix}${alias.trim()}';

SearchEngineDraft _withAlias(SearchEngineDraft draft, String alias) =>
    SearchEngineDraft(
      name: draft.name,
      alias: alias,
      urlTemplate: draft.urlTemplate,
      description: draft.description,
      iconUrl: draft.iconUrl,
    );

/// Shows the counts of an applied import. [notImportable] is the number of
/// source entries that could not be offered at all, when there were any.
Future<void> showImportReport(
  BuildContext context,
  ImportOutcome outcome, {
  int notImportable = 0,
}) {
  final l10n = AppLocalizations.of(context);
  return showMessageDialog(
    context,
    title: l10n.importDoneTitle,
    message: [
      l10n.importDoneCreated(outcome.created),
      l10n.importDoneReplaced(outcome.replaced),
      l10n.importDoneSkipped(outcome.skipped),
      if (notImportable > 0) l10n.importDoneRejected(notImportable),
    ].join('\n'),
  );
}
