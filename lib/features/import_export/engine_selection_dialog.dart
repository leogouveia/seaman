import 'package:material_ui/material_ui.dart';
import 'package:yaru/yaru.dart';

import '../../domain/engine_query.dart';
import '../../domain/search_engine.dart';
import '../../integrations/mozilla/mozilla_policy.dart';
import '../../l10n/app_localizations.dart';

/// Lets the user choose which engines to export to a Firefox policy. All are
/// selected initially. Resolves to the selection, or `null` if cancelled.
Future<List<SearchEngine>?> showPolicyExportSelectionDialog(
  BuildContext context,
  List<SearchEngine> engines,
) => showDialog<List<SearchEngine>>(
  context: context,
  builder: (_) => _PolicyExportSelectionDialog(engines: engines),
);

class _PolicyExportSelectionDialog extends StatefulWidget {
  const _PolicyExportSelectionDialog({required this.engines});

  final List<SearchEngine> engines;

  @override
  State<_PolicyExportSelectionDialog> createState() =>
      _PolicyExportSelectionDialogState();
}

class _PolicyExportSelectionDialogState
    extends State<_PolicyExportSelectionDialog> {
  late final List<SearchEngine> _sorted = queryEngines(widget.engines);
  late final Set<String> _selected = {
    for (final engine in widget.engines) engine.id,
  };

  List<SearchEngine> get _selection => [
    for (final engine in _sorted)
      if (_selected.contains(engine.id)) engine,
  ];

  void _toggle(SearchEngine engine, bool selected) => setState(
    () => selected ? _selected.add(engine.id) : _selected.remove(engine.id),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final selection = _selection;
    final duplicates = MozillaPolicyExporter.duplicateNames(selection);
    final canExport = selection.isNotEmpty && duplicates.isEmpty;

    return AlertDialog(
      titlePadding: EdgeInsets.zero,
      title: YaruDialogTitleBar(
        closeSemanticLabel: AppLocalizations.of(context).close,
        title: Text(l10n.exportTitle),
      ),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.exportIntro),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.exportSelectedCount(selection.length),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                TextButton(
                  onPressed: () => setState(
                    () => _selected.addAll(_sorted.map((e) => e.id)),
                  ),
                  child: Text(l10n.selectAll),
                ),
                TextButton(
                  onPressed: () => setState(_selected.clear),
                  child: Text(l10n.selectNone),
                ),
              ],
            ),
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 320),
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final engine in _sorted)
                      YaruCheckboxListTile(
                        value: _selected.contains(engine.id),
                        onChanged: (value) => _toggle(engine, value ?? false),
                        title: Text(engine.name),
                        subtitle: Text(
                          engine.alias,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (duplicates.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                l10n.exportDuplicateNames(duplicates.join(', ')),
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        ElevatedButton(
          onPressed: canExport ? () => Navigator.pop(context, selection) : null,
          child: Text(l10n.exportChooseFile),
        ),
      ],
    );
  }
}
