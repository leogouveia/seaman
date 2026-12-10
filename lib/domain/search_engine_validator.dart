import 'alias.dart';
import 'search_engine.dart';
import 'url_template.dart';

enum NameError { required }

enum IconUrlError { invalid, unsupportedScheme }

/// Outcome of validating a [SearchEngineDraft]: at most one error per field.
final class ValidationResult {
  const ValidationResult({
    this.name,
    this.alias,
    this.urlTemplate,
    this.iconUrl,
  });

  final NameError? name;
  final AliasError? alias;
  final UrlTemplateError? urlTemplate;
  final IconUrlError? iconUrl;

  bool get isValid =>
      name == null && alias == null && urlTemplate == null && iconUrl == null;

  @override
  bool operator ==(Object other) =>
      other is ValidationResult &&
      other.name == name &&
      other.alias == alias &&
      other.urlTemplate == urlTemplate &&
      other.iconUrl == iconUrl;

  @override
  int get hashCode => Object.hash(name, alias, urlTemplate, iconUrl);

  @override
  String toString() =>
      'ValidationResult(name: $name, alias: $alias, '
      'urlTemplate: $urlTemplate, iconUrl: $iconUrl)';
}

/// Thrown when a mutation is attempted with an invalid draft.
final class ValidationException implements Exception {
  const ValidationException(this.result);

  final ValidationResult result;

  @override
  String toString() => 'ValidationException($result)';
}

/// Central business rules for search engines. Used both by the repository,
/// before anything is persisted, and by forms, for inline feedback.
abstract final class SearchEngineValidator {
  static const _iconSchemes = {'http', 'https', 'data'};

  /// Validates [draft] after normalization against the [existing] engines.
  ///
  /// When editing, pass the engine's id as [editingId] so that it does not
  /// conflict with its own alias.
  static ValidationResult validate(
    SearchEngineDraft draft, {
    required Iterable<SearchEngine> existing,
    String? editingId,
  }) {
    final normalized = draft.normalized();
    return ValidationResult(
      name: normalized.name.isEmpty ? NameError.required : null,
      alias: _checkAlias(normalized.alias, existing, editingId),
      urlTemplate: UrlTemplate.check(normalized.urlTemplate),
      iconUrl: _checkIconUrl(normalized.iconUrl),
    );
  }

  static AliasError? _checkAlias(
    String alias,
    Iterable<SearchEngine> existing,
    String? editingId,
  ) {
    final error = AliasPolicy.check(alias);
    if (error != null) return error;
    final taken = existing.any(
      (engine) =>
          engine.id != editingId && AliasPolicy.sameAlias(engine.alias, alias),
    );
    return taken ? AliasError.duplicate : null;
  }

  static IconUrlError? _checkIconUrl(String iconUrl) {
    if (iconUrl.isEmpty) return null;
    final uri = Uri.tryParse(iconUrl);
    if (uri == null || !uri.hasScheme) return IconUrlError.invalid;
    final scheme = uri.scheme.toLowerCase();
    if (!_iconSchemes.contains(scheme)) return IconUrlError.unsupportedScheme;
    if (scheme != 'data' && uri.host.isEmpty) return IconUrlError.invalid;
    return null;
  }
}
