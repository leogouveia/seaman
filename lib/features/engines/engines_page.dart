import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:yaru/yaru.dart';

import '../../app/app_services.dart';
import '../../data/engine_store.dart';
import '../../data/search_engine_repository.dart';
import '../../domain/engine_query.dart';
import '../../domain/search_engine.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/storage_messages.dart';
import '../../shared/url_opener.dart';
import '../../shared/widgets/confirmation_dialog.dart';
import '../../shared/widgets/status_message.dart';
import '../import_export/backup_flow.dart';
import '../import_export/mozilla_export_flow.dart';
import '../import_export/mozilla_import_flow.dart';
import 'engine_form_dialog.dart';
import 'engine_list_tile.dart';
import 'engines_controller.dart';

/// Main window: title bar with search, add and sort, and the engine list
/// with its loading, empty, no-results and error states.
///
/// Keyboard: Ctrl+N adds an engine, Ctrl+F focuses the search field; on a
/// row, Enter edits and Delete deletes.
class EnginesPage extends StatefulWidget {
  const EnginesPage({
    super.key,
    required this.controller,
    required this.services,
  });

  final EnginesController controller;
  final AppServices services;

  @override
  State<EnginesPage> createState() => _EnginesPageState();
}

class _EnginesPageState extends State<EnginesPage> {
  late final TextEditingController _search = TextEditingController(
    text: widget.controller.filter,
  );
  final _searchFocus = FocusNode();

  EnginesController get _controller => widget.controller;

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  bool get _canEdit => _controller.state is EnginesReady && !_controller.busy;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Reports failures that are not shown elsewhere. Validation and storage
  /// errors while saving are shown inside the form, which stays open.
  void _reportFailure(OperationResult result, {bool fromForm = false}) {
    final l10n = AppLocalizations.of(context);
    switch (result) {
      case OperationFailed(error: EngineNotFoundException()):
        _showMessage(l10n.engineNotFound);
      case OperationFailed(error: final StorageException error) when !fromForm:
        _showMessage(storageErrorMessage(l10n, error));
      case OperationFailed() || OperationSucceeded():
        break;
    }
  }

  Future<void> _add() async {
    if (!_canEdit) return;
    final saved = await showEngineFormDialog(
      context,
      existing: _controller.engines,
      openUrl: widget.services.openUrl,
      onSave: (draft) async {
        final result = await _controller.create(draft);
        _reportFailure(result, fromForm: true);
        return result;
      },
    );
    if (saved != null && mounted) {
      _showMessage(AppLocalizations.of(context).engineCreated(saved.name));
    }
  }

  Future<void> _edit(SearchEngine engine) async {
    if (!_canEdit) return;
    final saved = await showEngineFormDialog(
      context,
      initial: engine,
      existing: _controller.engines,
      openUrl: widget.services.openUrl,
      onSave: (draft) async {
        final result = await _controller.update(engine.id, draft);
        _reportFailure(result, fromForm: true);
        return result;
      },
    );
    if (saved != null && mounted) {
      _showMessage(AppLocalizations.of(context).engineUpdated(saved.name));
    }
  }

  Future<void> _delete(SearchEngine engine) async {
    if (!_canEdit) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmationDialog(
      context,
      title: l10n.deleteConfirmTitle(engine.name),
      message: l10n.deleteConfirmMessage,
      confirmLabel: l10n.deleteAction,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    final result = await _controller.delete(engine.id);
    if (!mounted) return;
    if (result is OperationSucceeded) {
      _showMessage(l10n.engineDeleted(engine.name));
    } else {
      _reportFailure(result);
    }
  }

  void _setFilter(String value) => _controller.setFilter(value);

  void _clearFilter() {
    _search.clear();
    _controller.setFilter('');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyN, control: true): _add,
        const SingleActivator(LogicalKeyboardKey.keyF, control: true):
            _searchFocus.requestFocus,
      },
      child: Focus(
        autofocus: true,
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) => Scaffold(
            appBar: YaruWindowTitleBar(
              closeSemanticLabel: l10n.close,
              maximizeSemanticLabel: l10n.windowMaximize,
              minimizeSemanticLabel: l10n.windowMinimize,
              restoreSemanticLabel: l10n.windowRestore,
              leading: Center(
                child: YaruIconButton(
                  icon: const Icon(YaruIcons.plus),
                  tooltip: '${l10n.addEngine} (Ctrl+N)',
                  onPressed: _canEdit ? _add : null,
                ),
              ),
              centerTitle: true,
              title: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: _highContrastHint(
                  context,
                  YaruSearchField(
                    controller: _search,
                    focusNode: _searchFocus,
                    autofocus: false,
                    hintText: l10n.searchHint,
                    fillColor: MediaQuery.highContrastOf(context)
                        ? Theme.of(context).colorScheme.surface
                        : null,
                    clearIconSemanticLabel: l10n.clearSearch,
                    onChanged: _setFilter,
                    onClear: _clearFilter,
                  ),
                ),
              ),
              actions: [
                _sortButton(l10n),
                const SizedBox(width: 6),
                _mainMenu(l10n),
              ],
            ),
            body: Column(
              children: [
                SizedBox(
                  height: 2,
                  child: _controller.busy
                      ? const YaruLinearProgressIndicator()
                      : null,
                ),
                Expanded(child: _body(l10n)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _importMozilla() => importFromMozilla(
    context,
    controller: _controller,
    services: widget.services,
  );

  Future<void> _importBackup() =>
      importBackup(context, controller: _controller, services: widget.services);

  Future<void> _exportBackup() => exportBackup(
    context,
    engines: _controller.engines,
    services: widget.services,
  );

  Future<void> _exportPolicy() => exportMozillaPolicy(
    context,
    engines: _controller.engines,
    services: widget.services,
  );

  Widget _mainMenu(AppLocalizations l10n) => Center(
    child: YaruPopupMenuButton<VoidCallback>(
      tooltip: l10n.mainMenuTooltip,
      showArrow: false,
      onSelected: (action) => action(),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: _importMozilla,
          enabled: _canEdit,
          child: Text(l10n.importMozilla),
        ),
        PopupMenuItem(
          value: _importBackup,
          enabled: _canEdit,
          child: Text(l10n.importBackup),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: _exportPolicy,
          enabled: _canEdit && _controller.engines.isNotEmpty,
          child: Text(l10n.exportMozillaPolicy),
        ),
        PopupMenuItem(
          value: _exportBackup,
          enabled: _canEdit && _controller.engines.isNotEmpty,
          child: Text(l10n.exportBackup),
        ),
      ],
      child: const Icon(YaruIcons.menu),
    ),
  );

  Widget _sortButton(AppLocalizations l10n) => Center(
    child: YaruPopupMenuButton<EngineSortOrder>(
      tooltip: l10n.sortTooltip,
      initialValue: _controller.sortOrder,
      onSelected: _controller.setSortOrder,
      showArrow: false,
      itemBuilder: (context) => [
        for (final (order, label) in [
          (EngineSortOrder.name, l10n.sortByName),
          (EngineSortOrder.alias, l10n.sortByAlias),
        ])
          YaruCheckedPopupMenuItem(
            value: order,
            checked: order == _controller.sortOrder,
            child: Text(label),
          ),
      ],
      child: const Icon(YaruIcons.sort_ascending),
    ),
  );

  Widget _body(AppLocalizations l10n) => switch (_controller.state) {
    EnginesLoading() => Center(
      child: Semantics(
        label: l10n.loading,
        child: const YaruCircularProgressIndicator(),
      ),
    ),
    EnginesLoadFailed(:final error) => _LoadFailure(
      error: error,
      controller: _controller,
      openUrl: widget.services.openUrl,
      onMessage: _showMessage,
    ),
    EnginesReady(:final engines) when engines.isEmpty => StatusMessage(
      icon: YaruIcons.magnifying_glass,
      title: l10n.emptyTitle,
      message: l10n.emptyMessage,
      actions: [
        ElevatedButton.icon(
          icon: const Icon(YaruIcons.plus),
          label: Text(l10n.addEngine),
          onPressed: _canEdit ? _add : null,
        ),
      ],
    ),
    EnginesReady() when _controller.visibleEngines.isEmpty => StatusMessage(
      icon: YaruIcons.magnifying_glass,
      title: l10n.noResultsTitle,
      message: l10n.noResultsMessage(_controller.filter.trim()),
      actions: [
        OutlinedButton(onPressed: _clearFilter, child: Text(l10n.clearSearch)),
      ],
    ),
    EnginesReady() => _list(),
  };

  Widget _list() {
    final visible = _controller.visibleEngines;
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: visible.length,
      separatorBuilder: (_, _) => const Divider(height: 1, indent: 72),
      itemBuilder: (context, index) {
        final engine = visible[index];
        return EngineListTile(
          key: ValueKey(engine.id),
          engine: engine,
          enabled: !_controller.busy,
          onEdit: () => _edit(engine),
          onDelete: () => _delete(engine),
        );
      },
    );
  }
}

/// Explains why the collection could not be loaded and offers recovery:
/// retry, open the folder, and, for an invalid file only, renaming it so the
/// app can start over without destroying it.
class _LoadFailure extends StatelessWidget {
  const _LoadFailure({
    required this.error,
    required this.controller,
    required this.openUrl,
    required this.onMessage,
  });

  final StorageException error;
  final EnginesController controller;
  final UrlOpener openUrl;
  final ValueChanged<String> onMessage;

  Future<void> _openFolder(BuildContext context) async {
    final message = AppLocalizations.of(context).openFolderFailed;
    final opened = await openUrl(Uri.directory(p.dirname(error.path)));
    if (!opened) onMessage(message);
  }

  Future<void> _moveAside(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmationDialog(
      context,
      title: l10n.moveAsideConfirmTitle,
      message: l10n.moveAsideConfirmMessage,
      confirmLabel: l10n.moveAsideConfirm,
    );
    if (!confirmed) return;
    final (result, movedTo) = await controller.moveAsideInvalidStorage();
    switch (result) {
      case OperationSucceeded() when movedTo != null:
        onMessage(l10n.movedAside(movedTo));
      case OperationFailed(error: final StorageException error):
        onMessage(storageErrorMessage(l10n, error));
      case _:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final busy = controller.busy;
    return StatusMessage(
      icon: YaruIcons.warning,
      iconColor: Theme.of(context).colorScheme.error,
      title: l10n.loadFailedTitle,
      message: storageErrorMessage(l10n, error),
      details: l10n.dataFile(error.path),
      actions: [
        ElevatedButton(
          onPressed: busy ? null : controller.load,
          child: Text(l10n.retry),
        ),
        OutlinedButton.icon(
          icon: const Icon(YaruIcons.folder_open),
          label: Text(l10n.openFolder),
          onPressed: () => _openFolder(context),
        ),
        if (error is StorageFormatException)
          OutlinedButton(
            onPressed: busy ? null : () => _moveAside(context),
            child: Text(l10n.moveAside),
          ),
      ],
    );
  }
}

/// In high-contrast mode, the hint of Yaru's search field is below 4.5:1
/// against its fill (the divider colour). There the field is filled with the
/// surface colour (see the `fillColor` passed to it) and the hint uses the
/// regular text colour.
Widget _highContrastHint(BuildContext context, Widget child) {
  if (!MediaQuery.highContrastOf(context)) return child;
  final theme = Theme.of(context);
  return Theme(
    data: theme.copyWith(
      inputDecorationTheme: theme.inputDecorationTheme.copyWith(
        hintStyle: TextStyle(color: theme.colorScheme.onSurface),
      ),
    ),
    child: child,
  );
}
