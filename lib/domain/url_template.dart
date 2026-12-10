/// Search URL templates: validation and expansion of the search placeholder.
abstract final class UrlTemplate {
  static const placeholder = '{searchTerms}';

  static const _allowedSchemes = {'http', 'https'};
  static final _whitespace = RegExp(r'\s');

  /// Returns the first rule violated by an already trimmed [template], or
  /// `null` when it is usable.
  static UrlTemplateError? check(String template) {
    if (template.isEmpty) return UrlTemplateError.required;
    if (_whitespace.hasMatch(template)) {
      return UrlTemplateError.containsWhitespace;
    }
    if (!template.contains(placeholder)) {
      return UrlTemplateError.missingPlaceholder;
    }
    // Validate the URL that would actually be opened, with a neutral term in
    // place of the placeholder.
    final uri = Uri.tryParse(template.replaceAll(placeholder, 'test'));
    if (uri == null || !uri.hasScheme) return UrlTemplateError.invalid;
    if (!_allowedSchemes.contains(uri.scheme.toLowerCase())) {
      return UrlTemplateError.unsupportedScheme;
    }
    if (uri.host.isEmpty) return UrlTemplateError.missingHost;
    return null;
  }

  /// Replaces every placeholder in [template] with [term], percent-encoded
  /// with [Uri.encodeComponent] so the result is valid both in the path and
  /// in the query (spaces become `%20`, reserved characters are escaped).
  ///
  /// Throws [ArgumentError] when [template] is not valid, so callers never
  /// open an unchecked URL.
  static Uri expand(String template, String term) {
    final error = check(template);
    if (error != null) {
      throw ArgumentError.value(template, 'template', error.name);
    }
    return Uri.parse(
      template.replaceAll(placeholder, Uri.encodeComponent(term)),
    );
  }
}

enum UrlTemplateError {
  required,
  containsWhitespace,
  missingPlaceholder,
  invalid,
  unsupportedScheme,
  missingHost,
}
