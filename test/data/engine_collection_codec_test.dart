import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:seaman/data/engine_collection_codec.dart';

import '../support/engines.dart';

void main() {
  Matcher throwsFormat(CollectionFormatError error) => throwsA(
    isA<CollectionFormatException>().having((e) => e.error, 'error', error),
  );

  test('round-trips engines including optional fields', () {
    final engines = [
      engine(id: '1'),
      engine(
        id: '2',
        name: 'NixOS Options',
        alias: '@no',
        urlTemplate: 'https://search.nixos.org/options?query={searchTerms}',
        description: 'Options',
        iconUrl: 'https://search.nixos.org/favicon.png',
      ),
    ];
    expect(
      EngineCollectionCodec.decode(EngineCollectionCodec.encode(engines)),
      engines,
    );
  });

  test('writes the documented v1 structure', () {
    final json = jsonDecode(
      EngineCollectionCodec.encode([engine()]),
    ) as Map<String, Object?>;
    expect(json['format'], 'seaman.engines');
    expect(json['version'], 1);
    expect(json['engines'], [
      {
        'id': 'id-1',
        'name': 'GitHub',
        'alias': '@gh',
        'urlTemplate': 'https://github.com/search?q={searchTerms}',
        'description': null,
        'iconUrl': null,
      },
    ]);
  });

  test('accepts missing optional keys', () {
    const source = '''
{"format": "seaman.engines", "version": 1, "engines": [
  {"id": "1", "name": "G", "alias": "@g", "urlTemplate": "https://g.com/{searchTerms}"}
]}''';
    expect(EngineCollectionCodec.decode(source).single.description, isNull);
  });

  test('rejects invalid documents with a specific error', () {
    const cases = {
      '{': CollectionFormatError.invalidJson,
      '[]': CollectionFormatError.notAnObject,
      '{"format": "other", "version": 1, "engines": []}':
          CollectionFormatError.wrongFormat,
      '{"format": "seaman.engines", "engines": []}':
          CollectionFormatError.invalidVersion,
      '{"format": "seaman.engines", "version": "1", "engines": []}':
          CollectionFormatError.invalidVersion,
      '{"format": "seaman.engines", "version": 2, "engines": []}':
          CollectionFormatError.unsupportedVersion,
      '{"format": "seaman.engines", "version": 1}':
          CollectionFormatError.invalidEngine,
      '{"format": "seaman.engines", "version": 1, "engines": [1]}':
          CollectionFormatError.invalidEngine,
      '{"format": "seaman.engines", "version": 1, "engines": [{"id": "1"}]}':
          CollectionFormatError.invalidEngine,
      '{"format": "seaman.engines", "version": 1, "engines": [{"id": "1", '
              '"name": "G", "alias": "@g", "urlTemplate": "u", "iconUrl": 5}]}':
          CollectionFormatError.invalidEngine,
    };
    for (final MapEntry(key: source, value: error) in cases.entries) {
      expect(
        () => EngineCollectionCodec.decode(source),
        throwsFormat(error),
        reason: source,
      );
    }
  });

  test('rejects duplicated ids', () {
    final source = EngineCollectionCodec.encode([
      engine(id: 'same', alias: '@a'),
      engine(id: 'same', alias: '@b'),
    ]);
    expect(
      () => EngineCollectionCodec.decode(source),
      throwsFormat(CollectionFormatError.duplicateId),
    );
  });
}
