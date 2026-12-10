import '../../domain/search_engine.dart';
import 'mozilla_search_file.dart';

/// Result of converting one Firefox engine record.
sealed class MozillaMappedEngine {
  const MozillaMappedEngine(this.record);

  final MozillaEngineRecord record;
}

/// The record can be imported; [draft] holds its values as found (they are
/// validated later, together with conflicts).
final class MozillaImportableEngine extends MozillaMappedEngine {
  const MozillaImportableEngine(super.record, this.draft);

  final SearchEngineDraft draft;
}

final class MozillaSkippedEngine extends MozillaMappedEngine {
  const MozillaSkippedEngine(super.record, this.reason);

  final MozillaSkipReason reason;
}

enum MozillaSkipReason {
  /// Built-in, policy or extension engine: not something the user added.
  notUserEngine,

  /// No search results URL is stored for the engine.
  noSearchUrl,

  /// The engine sends searches with POST, which Seaman does not support.
  postMethod,
}

/// Converts the engines of a Firefox `search.json` into importable drafts.
///
/// Only engines the user added (`[user]`) are importable; the others are
/// reported as skipped so the user can see why they are missing.
List<MozillaMappedEngine> mapMozillaEngines(MozillaSearchFile file) => [
  for (final record in file.engines) _map(record),
];

MozillaMappedEngine _map(MozillaEngineRecord record) {
  if (!record.isUserEngine) {
    return MozillaSkippedEngine(record, MozillaSkipReason.notUserEngine);
  }
  final searchUrls = record.urls.where((url) => url.isSearchResults);
  if (searchUrls.isEmpty) {
    return MozillaSkippedEngine(record, MozillaSkipReason.noSearchUrl);
  }
  final url = searchUrls.firstWhere(
    (url) => url.isGet,
    orElse: () => searchUrls.first,
  );
  if (!url.isGet) {
    return MozillaSkippedEngine(record, MozillaSkipReason.postMethod);
  }
  return MozillaImportableEngine(
    record,
    SearchEngineDraft(
      name: record.name ?? '',
      alias: record.alias ?? record.definedAliases.firstOrNull ?? '',
      urlTemplate: _withParams(url),
      iconUrl: record.iconUrls.firstWhere(_isUsableIcon, orElse: () => ''),
    ),
  );
}

/// Firefox stores GET parameters separately from the template; Seaman keeps
/// a single template, so they are appended as a query string. Placeholders
/// such as `{searchTerms}` are kept verbatim.
String _withParams(MozillaEngineUrl url) {
  if (url.params.isEmpty) return url.template;
  final query = url.params
      .map(
        (p) =>
            '${_encodeKeepingPlaceholders(p.name)}='
            '${_encodeKeepingPlaceholders(p.value)}',
      )
      .join('&');
  final separator = url.template.contains('?')
      ? (url.template.endsWith('?') || url.template.endsWith('&') ? '' : '&')
      : '?';
  return '${url.template}$separator$query';
}

final _placeholder = RegExp(r'\{[^{}]+\}');

String _encodeKeepingPlaceholders(String value) {
  final buffer = StringBuffer();
  var start = 0;
  for (final match in _placeholder.allMatches(value)) {
    buffer
      ..write(Uri.encodeQueryComponent(value.substring(start, match.start)))
      ..write(match[0]);
    start = match.end;
  }
  buffer.write(Uri.encodeQueryComponent(value.substring(start)));
  return buffer.toString();
}

bool _isUsableIcon(String url) =>
    url.startsWith('data:') ||
    url.startsWith('https://') ||
    url.startsWith('http://');
