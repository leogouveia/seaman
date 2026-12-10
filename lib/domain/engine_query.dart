import 'search_engine.dart';

enum EngineSortOrder { name, alias }

/// Filters [engines] by a case-insensitive substring match of [text] against
/// name, alias, URL template and description, then sorts them by [order].
///
/// Sorting is case-insensitive and falls back to the id so the result is
/// stable regardless of storage order.
List<SearchEngine> queryEngines(
  Iterable<SearchEngine> engines, {
  String text = '',
  EngineSortOrder order = EngineSortOrder.name,
}) {
  final needle = text.trim().toLowerCase();
  final result = needle.isEmpty
      ? engines.toList()
      : engines.where((engine) => _matches(engine, needle)).toList();
  result.sort((a, b) => _compare(a, b, order));
  return result;
}

bool _matches(SearchEngine engine, String needle) =>
    engine.name.toLowerCase().contains(needle) ||
    engine.alias.toLowerCase().contains(needle) ||
    engine.urlTemplate.toLowerCase().contains(needle) ||
    (engine.description?.toLowerCase().contains(needle) ?? false);

int _compare(SearchEngine a, SearchEngine b, EngineSortOrder order) {
  final (primaryA, primaryB, secondaryA, secondaryB) = switch (order) {
    EngineSortOrder.name => (a.name, b.name, a.alias, b.alias),
    EngineSortOrder.alias => (a.alias, b.alias, a.name, b.name),
  };
  final primary = primaryA.toLowerCase().compareTo(primaryB.toLowerCase());
  if (primary != 0) return primary;
  final secondary = secondaryA.toLowerCase().compareTo(
    secondaryB.toLowerCase(),
  );
  if (secondary != 0) return secondary;
  return a.id.compareTo(b.id);
}
