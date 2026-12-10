import 'package:material_ui/material_ui.dart';
import 'package:yaru/yaru.dart';

import '../../data/engine_store.dart';
import '../../domain/search_engine.dart';
import '../../domain/search_engine_validator.dart';
import '../../domain/url_template.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/storage_messages.dart';
import '../../shared/url_opener.dart';
import '../../shared/widgets/confirmation_dialog.dart';
import 'engines_controller.dart';
import 'validation_messages.dart';

/// Saves a draft and reports the outcome; provided by the caller so the
/// dialog works for both creation and editing.
typedef SaveDraft = Future<OperationResult> Function(SearchEngineDraft draft);

/// Shows the create/edit dialog. Resolves to the saved draft, or `null` when
/// the dialog was dismissed.
Future<SearchEngineDraft?> showEngineFormDialog(
  BuildContext context, {
  SearchEngine? initial,
  required List<SearchEngine> existing,
  required SaveDraft onSave,
  required UrlOpener openUrl,
}) => showDialog<SearchEngineDraft>(
  context: context,
  builder: (_) => EngineFormDialog(
    initial: initial,
    existing: existing,
    onSave: onSave,
    openUrl: openUrl,
  ),
);

/// Form for a search engine with inline validation (the same rules the
/// repository enforces), a way to try the URL in the browser, and
/// confirmation before discarding unsaved changes.
class EngineFormDialog extends StatefulWidget {
  const EngineFormDialog({
    super.key,
    this.initial,
    required this.existing,
    required this.onSave,
    required this.openUrl,
  });

  /// The engine being edited, or `null` to create a new one.
  final SearchEngine? initial;
  final List<SearchEngine> existing;
  final SaveDraft onSave;
  final UrlOpener openUrl;

  @override
  State<EngineFormDialog> createState() => _EngineFormDialogState();
}

enum _Field { name, alias, urlTemplate, description, iconUrl }

class _EngineFormDialogState extends State<EngineFormDialog> {
  late final SearchEngineDraft _initialDraft;
  late final Map<_Field, TextEditingController> _controllers;
  late final Map<_Field, FocusNode> _focusNodes;
  final _testTerms = TextEditingController();

  /// Fields whose errors are shown: those the user left after editing, or all
  /// of them after a save attempt.
  final _visited = <_Field>{};
  bool _submitted = false;
  bool _saving = false;

  /// Validation errors reported by the repository on save (for example an
  /// alias taken in another window meanwhile), shown until the next edit.
  ValidationResult? _rejected;
  String? _saveError;
  bool _testFailed = false;

  @override
  void initState() {
    super.initState();
    _initialDraft =
        widget.initial?.toDraft() ??
        const SearchEngineDraft(name: '', alias: '', urlTemplate: '');
    _controllers = {
      _Field.name: TextEditingController(text: _initialDraft.name),
      _Field.alias: TextEditingController(text: _initialDraft.alias),
      _Field.urlTemplate: TextEditingController(
        text: _initialDraft.urlTemplate,
      ),
      _Field.description: TextEditingController(
        text: _initialDraft.description,
      ),
      _Field.iconUrl: TextEditingController(text: _initialDraft.iconUrl),
    };
    _focusNodes = {
      for (final field in _Field.values)
        field: FocusNode()..addListener(() => _onFocusChange(field)),
    };
    for (final controller in [..._controllers.values, _testTerms]) {
      controller.addListener(_onEdited);
    }
  }

  @override
  void dispose() {
    for (final controller in [..._controllers.values, _testTerms]) {
      controller.dispose();
    }
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  void _onEdited() => setState(() {
    _rejected = null;
    _saveError = null;
    _testFailed = false;
  });

  void _onFocusChange(_Field field) {
    final node = _focusNodes[field]!;
    if (!node.hasFocus && _textOf(field) != _initialValue(field)) {
      setState(() => _visited.add(field));
    }
  }

  String _textOf(_Field field) => _controllers[field]!.text;

  String _initialValue(_Field field) => switch (field) {
    _Field.name => _initialDraft.name,
    _Field.alias => _initialDraft.alias,
    _Field.urlTemplate => _initialDraft.urlTemplate,
    _Field.description => _initialDraft.description,
    _Field.iconUrl => _initialDraft.iconUrl,
  };

  SearchEngineDraft get _draft => SearchEngineDraft(
    name: _textOf(_Field.name),
    alias: _textOf(_Field.alias),
    urlTemplate: _textOf(_Field.urlTemplate),
    description: _textOf(_Field.description),
    iconUrl: _textOf(_Field.iconUrl),
  );

  bool get _dirty => _draft != _initialDraft;

  ValidationResult get _validation =>
      _rejected ??
      SearchEngineValidator.validate(
        _draft,
        existing: widget.existing,
        editingId: widget.initial?.id,
      );

  bool _showsErrorFor(_Field field) => _submitted || _visited.contains(field);

  Future<void> _submit() async {
    if (_saving) return;
    setState(() => _submitted = true);
    final validation = _validation;
    if (!validation.isValid) {
      _focusFirstInvalid(validation);
      return;
    }
    final draft = _draft;
    setState(() {
      _saving = true;
      _saveError = null;
    });
    final result = await widget.onSave(draft);
    if (!mounted) return;
    setState(() => _saving = false);
    switch (result) {
      case OperationSucceeded():
        Navigator.pop(context, draft.normalized());
      case OperationFailed(error: ValidationException(:final result)):
        setState(() => _rejected = result);
        _focusFirstInvalid(result);
      case OperationFailed(error: final StorageException error):
        setState(
          () => _saveError = storageErrorMessage(
            AppLocalizations.of(context),
            error,
          ),
        );
      case OperationFailed():
        // The engine disappeared meanwhile; the caller reports it.
        Navigator.pop(context);
    }
  }

  void _focusFirstInvalid(ValidationResult validation) {
    final field = switch (validation) {
      ValidationResult(name: _?) => _Field.name,
      ValidationResult(alias: _?) => _Field.alias,
      ValidationResult(urlTemplate: _?) => _Field.urlTemplate,
      _ => _Field.iconUrl,
    };
    _focusNodes[field]!.requestFocus();
  }

  Future<void> _confirmDiscard() async {
    final l10n = AppLocalizations.of(context);
    final discard = await showConfirmationDialog(
      context,
      title: l10n.discardTitle,
      message: l10n.discardMessage,
      confirmLabel: l10n.discard,
      destructive: true,
    );
    if (discard && mounted) Navigator.pop(context);
  }

  Uri? get _testUri {
    final template = _textOf(_Field.urlTemplate).trim();
    final terms = _testTerms.text.trim();
    if (terms.isEmpty || UrlTemplate.check(template) != null) return null;
    return UrlTemplate.expand(template, terms);
  }

  Future<void> _openTest() async {
    final uri = _testUri;
    if (uri == null) return;
    final opened = await widget.openUrl(uri);
    if (mounted && !opened) setState(() => _testFailed = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final validation = _validation;
    final testUri = _testUri;

    return PopScope(
      canPop: !_dirty && !_saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_saving) _confirmDiscard();
      },
      child: AlertDialog(
        titlePadding: EdgeInsets.zero,
        title: YaruDialogTitleBar(
          closeSemanticLabel: AppLocalizations.of(context).close,
          title: Text(
            widget.initial == null ? l10n.formTitleNew : l10n.formTitleEdit,
          ),
        ),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _textField(
                  _Field.name,
                  label: l10n.fieldName,
                  error: l10n.nameError(validation.name),
                  autofocus: true,
                ),
                _textField(
                  _Field.alias,
                  label: l10n.fieldAlias,
                  helper: l10n.fieldAliasHelper,
                  error: l10n.aliasError(validation.alias),
                ),
                _textField(
                  _Field.urlTemplate,
                  label: l10n.fieldUrl,
                  helper: l10n.fieldUrlHelper(UrlTemplate.placeholder),
                  error: l10n.urlTemplateError(validation.urlTemplate),
                ),
                _textField(_Field.description, label: l10n.fieldDescription),
                _textField(
                  _Field.iconUrl,
                  label: l10n.fieldIcon,
                  helper: l10n.fieldIconHelper,
                  error: l10n.iconUrlError(validation.iconUrl),
                ),
                const SizedBox(height: 8),
                Text(l10n.testTitle, style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _testTerms,
                        decoration: InputDecoration(
                          labelText: l10n.testTerms,
                          errorText: _testFailed ? l10n.testOpenFailed : null,
                        ),
                        onSubmitted: (_) => _openTest(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      icon: const Icon(YaruIcons.external_link),
                      label: Text(l10n.testOpen),
                      onPressed: testUri == null ? null : _openTest,
                    ),
                  ],
                ),
                if (_saveError case final error?) ...[
                  const SizedBox(height: 16),
                  Text(error, style: TextStyle(color: theme.colorScheme.error)),
                ],
              ],
            ),
          ),
        ),
        actions: [
          OutlinedButton(
            onPressed: _saving ? null : () => Navigator.maybePop(context),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: _saving ? null : _submit,
            child: _saving
                ? const SizedBox.square(
                    dimension: 16,
                    child: YaruCircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.save),
          ),
        ],
      ),
    );
  }

  Widget _textField(
    _Field field, {
    required String label,
    String? helper,
    String? error,
    bool autofocus = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: _controllers[field],
      focusNode: _focusNodes[field],
      autofocus: autofocus,
      enabled: !_saving,
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        helperMaxLines: 2,
        errorText: _showsErrorFor(field) ? error : null,
        errorMaxLines: 2,
      ),
      onSubmitted: (_) => _submit(),
    ),
  );
}
