/// Alias (keyword) policy.
///
/// - Surrounding whitespace is trimmed; nothing else is changed, the alias is
///   stored exactly as typed.
/// - It must start with [prefix] followed by at least one character.
/// - It must not contain whitespace, since browsers split the keyword from the
///   search terms on the first space.
/// - Uniqueness is case-insensitive: `@GH` and `@gh` are the same alias.
/// - The prefix is never inserted automatically.
abstract final class AliasPolicy {
  static const prefix = '@';

  static final _whitespace = RegExp(r'\s');

  /// Returns the first rule violated by an already trimmed [alias], or `null`
  /// when it is well formed. Uniqueness is checked separately.
  static AliasError? check(String alias) {
    if (alias.isEmpty) return AliasError.required;
    if (!alias.startsWith(prefix)) return AliasError.missingPrefix;
    if (_whitespace.hasMatch(alias)) return AliasError.containsWhitespace;
    if (alias.length == prefix.length) return AliasError.emptyAfterPrefix;
    return null;
  }

  /// Key under which two aliases are considered equal.
  static String comparisonKey(String alias) => alias.trim().toLowerCase();

  static bool sameAlias(String a, String b) =>
      comparisonKey(a) == comparisonKey(b);
}

enum AliasError {
  required,
  missingPrefix,
  emptyAfterPrefix,
  containsWhitespace,
  duplicate,
}
