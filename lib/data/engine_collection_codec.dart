import 'dart:convert';

import '../domain/search_engine.dart';

/// Serialization of the native collection format, used both for
/// `engines.json` and for backups.
///
/// Version 1:
///
/// ```json
/// {
///   "format": "seaman.engines",
///   "version": 1,
///   "engines": [
///     {
///       "id": "…", "name": "…", "alias": "@gh",
///       "urlTemplate": "https://…{searchTerms}…",
///       "description": null, "iconUrl": null
///     }
///   ]
/// }
/// ```
///
/// Decoding checks structure only (types, required keys, unique ids).
/// Business rules are enforced on mutation, so a hand-edited file with, for
/// example, a duplicated alias still loads and can be fixed in the UI.
abstract final class EngineCollectionCodec {
  static const formatId = 'seaman.engines';
  static const currentVersion = 1;

  static String encode(Iterable<SearchEngine> engines) {
    final document = <String, Object?>{
      'format': formatId,
      'version': currentVersion,
      'engines': [for (final engine in engines) _engineToJson(engine)],
    };
    return '${const JsonEncoder.withIndent('  ').convert(document)}\n';
  }

  /// Throws [CollectionFormatException] when [source] is not a valid
  /// collection document of a supported version.
  static List<SearchEngine> decode(String source) {
    final Object? document;
    try {
      document = jsonDecode(source);
    } on FormatException catch (e) {
      throw CollectionFormatException(
        CollectionFormatError.invalidJson,
        detail: e.message,
      );
    }
    if (document is! Map<String, Object?>) {
      throw const CollectionFormatException(CollectionFormatError.notAnObject);
    }
    if (document['format'] != formatId) {
      throw const CollectionFormatException(CollectionFormatError.wrongFormat);
    }
    final version = document['version'];
    if (version is! int || version < 1) {
      throw const CollectionFormatException(
        CollectionFormatError.invalidVersion,
      );
    }
    if (version > currentVersion) {
      throw CollectionFormatException(
        CollectionFormatError.unsupportedVersion,
        detail: '$version',
      );
    }
    // Future format versions add migrations here, keyed by `version`.
    return _decodeEngines(document['engines']);
  }

  static List<SearchEngine> _decodeEngines(Object? raw) {
    if (raw is! List<Object?>) {
      throw const CollectionFormatException(
        CollectionFormatError.invalidEngine,
        detail: '"engines" must be a list',
      );
    }
    final engines = <SearchEngine>[];
    final ids = <String>{};
    for (final (index, item) in raw.indexed) {
      final engine = _engineFromJson(item, index);
      if (!ids.add(engine.id)) {
        throw CollectionFormatException(
          CollectionFormatError.duplicateId,
          detail: engine.id,
        );
      }
      engines.add(engine);
    }
    return engines;
  }

  static Map<String, Object?> _engineToJson(SearchEngine engine) => {
    'id': engine.id,
    'name': engine.name,
    'alias': engine.alias,
    'urlTemplate': engine.urlTemplate,
    'description': engine.description,
    'iconUrl': engine.iconUrl,
  };

  static SearchEngine _engineFromJson(Object? item, int index) {
    if (item is! Map<String, Object?>) {
      throw CollectionFormatException(
        CollectionFormatError.invalidEngine,
        detail: 'engines[$index] is not an object',
      );
    }
    String required(String key) {
      final value = item[key];
      if (value is String && value.isNotEmpty) return value;
      throw CollectionFormatException(
        CollectionFormatError.invalidEngine,
        detail: 'engines[$index].$key must be a non-empty string',
      );
    }

    String? optional(String key) {
      final value = item[key];
      if (value == null || value is String) return value as String?;
      throw CollectionFormatException(
        CollectionFormatError.invalidEngine,
        detail: 'engines[$index].$key must be a string or null',
      );
    }

    return SearchEngine(
      id: required('id'),
      name: required('name'),
      alias: required('alias'),
      urlTemplate: required('urlTemplate'),
      description: optional('description'),
      iconUrl: optional('iconUrl'),
    );
  }
}

enum CollectionFormatError {
  invalidJson,
  notAnObject,
  wrongFormat,
  invalidVersion,
  unsupportedVersion,
  invalidEngine,
  duplicateId,
}

final class CollectionFormatException implements Exception {
  const CollectionFormatException(this.error, {this.detail});

  final CollectionFormatError error;
  final String? detail;

  @override
  String toString() =>
      'CollectionFormatException(${error.name}'
      '${detail == null ? '' : ': $detail'})';
}
