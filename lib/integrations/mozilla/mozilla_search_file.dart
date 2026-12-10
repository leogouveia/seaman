import 'dart:convert';

/// The parts of a Firefox `search.json` (the decompressed content of
/// `search.json.mozlz4`) that the application reads.
///
/// The file is an internal Firefox format without a public specification;
/// parsing is deliberately tolerant: unknown keys are ignored, and entries
/// with unexpected types are skipped or read as absent instead of failing the
/// whole file.
final class MozillaSearchFile {
  const MozillaSearchFile({required this.version, required this.engines});

  /// The `version` field of the file, if present. Seaman only reads the file,
  /// so an unfamiliar version is reported as a warning, not an error.
  final int? version;
  final List<MozillaEngineRecord> engines;

  /// Versions this parser was checked against (synthetic fixtures and real
  /// profiles of Firefox 160 and Zen 1.25).
  static const testedVersions = {14};

  bool get isTestedVersion => testedVersions.contains(version);

  /// Throws [MozillaSearchFormatException] if [source] is not a JSON object
  /// with an `engines` list.
  static MozillaSearchFile parse(String source) {
    final Object? document;
    try {
      document = jsonDecode(source);
    } on FormatException catch (e) {
      throw MozillaSearchFormatException('invalid JSON: ${e.message}');
    }
    if (document is! Map<String, Object?>) {
      throw const MozillaSearchFormatException('not a JSON object');
    }
    final engines = document['engines'];
    if (engines is! List<Object?>) {
      throw const MozillaSearchFormatException('no "engines" list');
    }
    return MozillaSearchFile(
      version: document['version'] is int ? document['version']! as int : null,
      engines: [
        for (final entry in engines)
          if (entry is Map<String, Object?>)
            MozillaEngineRecord._fromJson(entry),
      ],
    );
  }
}

/// One entry of `engines` in `search.json`. Firefox 160 writes only `id`,
/// `_name`, `_loadPath`, `_iconMapObj`, `_metaData`, `_urls`, `_filePath`
/// and `_definedAliases` (`SearchEngine.toJSON`); there is no description.
final class MozillaEngineRecord {
  const MozillaEngineRecord({
    this.id,
    this.name,
    this.loadPath,
    this.alias,
    this.definedAliases = const [],
    this.iconUrls = const [],
    this.urls = const [],
  });

  factory MozillaEngineRecord._fromJson(Map<String, Object?> json) {
    final metaData = json['_metaData'];
    final iconMap = json['_iconMapObj'];
    return MozillaEngineRecord(
      id: _string(json['id']),
      name: _string(json['_name']),
      loadPath: _string(json['_loadPath']),
      alias: metaData is Map<String, Object?>
          ? _string(metaData['alias'])
          : null,
      definedAliases: [
        ..._strings(json['_definedAliases']),
        // Single-alias key used before Firefox 80, still read by Firefox.
        ?_string(json['_definedAlias']),
      ],
      iconUrls: [
        // `_iconMapObj` maps sizes to URLs; smallest size first.
        if (iconMap is Map<String, Object?>)
          for (final key in iconMap.keys.toList()..sort(_compareSizes))
            ?_string(iconMap[key]),
      ],
      urls: [
        if (json['_urls'] case final List<Object?> urls)
          for (final url in urls)
            if (url is Map<String, Object?>) ?MozillaEngineUrl._fromJson(url),
      ],
    );
  }

  final String? id;
  final String? name;

  /// Where the engine comes from: `[user]` for engines the user added,
  /// `[policy]`, `[addon]<id>`, `[app]…`, or absent for built-in engines.
  final String? loadPath;
  final String? alias;
  final List<String> definedAliases;
  final List<String> iconUrls;
  final List<MozillaEngineUrl> urls;

  bool get isUserEngine => loadPath?.startsWith('[user]') ?? false;
}

/// One entry of an engine's `_urls`.
final class MozillaEngineUrl {
  const MozillaEngineUrl({
    required this.template,
    this.type,
    this.method,
    this.params = const [],
  });

  static MozillaEngineUrl? _fromJson(Map<String, Object?> json) {
    final template = _string(json['template']);
    if (template == null) return null;
    return MozillaEngineUrl(
      template: template,
      type: _string(json['type']),
      method: _string(json['method']),
      params: [
        if (json['params'] case final List<Object?> params)
          for (final param in params)
            if (param case {
              'name': final String name,
              'value': final String value,
            })
              (name: name, value: value),
      ],
    );
  }

  final String template;

  /// MIME type; absent or `text/html` for the search results URL.
  final String? type;

  /// `GET` (default when absent) or `POST`.
  final String? method;
  final List<({String name, String value})> params;

  bool get isSearchResults => type == null || type == 'text/html';
  bool get isGet => method == null || method!.toUpperCase() == 'GET';
}

final class MozillaSearchFormatException implements Exception {
  const MozillaSearchFormatException(this.message);

  final String message;

  @override
  String toString() => 'MozillaSearchFormatException: $message';
}

String? _string(Object? value) =>
    value is String && value.isNotEmpty ? value : null;

List<String> _strings(Object? value) => [
  if (value is List<Object?>)
    for (final item in value) ?_string(item),
];

int _compareSizes(String a, String b) =>
    (int.tryParse(a) ?? 1 << 30).compareTo(int.tryParse(b) ?? 1 << 30);
