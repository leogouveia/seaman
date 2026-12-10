import '../../domain/alias.dart';
import '../../domain/search_engine_validator.dart';
import '../../domain/url_template.dart';
import '../../l10n/app_localizations.dart';

/// Maps validation error codes to localized messages.
extension ValidationMessages on AppLocalizations {
  String? nameError(NameError? error) => switch (error) {
    null => null,
    NameError.required => nameRequired,
  };

  String? aliasError(AliasError? error) => switch (error) {
    null => null,
    AliasError.required => aliasRequired,
    AliasError.missingPrefix => aliasMissingPrefix,
    AliasError.emptyAfterPrefix => aliasEmptyAfterPrefix,
    AliasError.containsWhitespace => aliasContainsWhitespace,
    AliasError.duplicate => aliasDuplicate,
  };

  String? urlTemplateError(UrlTemplateError? error) => switch (error) {
    null => null,
    UrlTemplateError.required => urlRequired,
    UrlTemplateError.containsWhitespace => urlContainsWhitespace,
    UrlTemplateError.missingPlaceholder => urlMissingPlaceholder(
      UrlTemplate.placeholder,
    ),
    UrlTemplateError.invalid => urlInvalid,
    UrlTemplateError.unsupportedScheme => urlUnsupportedScheme,
    UrlTemplateError.missingHost => urlMissingHost,
  };

  String? iconUrlError(IconUrlError? error) => switch (error) {
    null => null,
    IconUrlError.invalid => iconInvalid,
    IconUrlError.unsupportedScheme => iconUnsupportedScheme,
  };
}
