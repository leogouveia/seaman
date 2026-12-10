/// A custom search engine as managed by the application.
///
/// Instances are immutable and always hold normalized, validated values: they
/// are only created from a [SearchEngineDraft] that passed validation, or
/// decoded from storage.
final class SearchEngine {
  const SearchEngine({
    required this.id,
    required this.name,
    required this.alias,
    required this.urlTemplate,
    this.description,
    this.iconUrl,
  });

  final String id;
  final String name;
  final String alias;
  final String urlTemplate;
  final String? description;
  final String? iconUrl;

  SearchEngineDraft toDraft() => SearchEngineDraft(
    name: name,
    alias: alias,
    urlTemplate: urlTemplate,
    description: description ?? '',
    iconUrl: iconUrl ?? '',
  );

  @override
  bool operator ==(Object other) =>
      other is SearchEngine &&
      other.id == id &&
      other.name == name &&
      other.alias == alias &&
      other.urlTemplate == urlTemplate &&
      other.description == description &&
      other.iconUrl == iconUrl;

  @override
  int get hashCode =>
      Object.hash(id, name, alias, urlTemplate, description, iconUrl);

  @override
  String toString() => 'SearchEngine($id, $name, $alias)';
}

/// User-provided values for creating or updating a [SearchEngine].
///
/// Fields hold raw input; [normalized] applies the normalization policy before
/// validation and persistence.
final class SearchEngineDraft {
  const SearchEngineDraft({
    required this.name,
    required this.alias,
    required this.urlTemplate,
    this.description = '',
    this.iconUrl = '',
  });

  final String name;
  final String alias;
  final String urlTemplate;
  final String description;
  final String iconUrl;

  /// Trims surrounding whitespace from every field. This never changes the
  /// meaning of the input: no case folding and no prefix insertion.
  SearchEngineDraft normalized() => SearchEngineDraft(
    name: name.trim(),
    alias: alias.trim(),
    urlTemplate: urlTemplate.trim(),
    description: description.trim(),
    iconUrl: iconUrl.trim(),
  );

  /// Builds the engine from an already normalized and validated draft.
  /// Empty optional fields are stored as `null`.
  SearchEngine toEngine(String id) => SearchEngine(
    id: id,
    name: name,
    alias: alias,
    urlTemplate: urlTemplate,
    description: description.isEmpty ? null : description,
    iconUrl: iconUrl.isEmpty ? null : iconUrl,
  );

  @override
  bool operator ==(Object other) =>
      other is SearchEngineDraft &&
      other.name == name &&
      other.alias == alias &&
      other.urlTemplate == urlTemplate &&
      other.description == description &&
      other.iconUrl == iconUrl;

  @override
  int get hashCode =>
      Object.hash(name, alias, urlTemplate, description, iconUrl);
}
