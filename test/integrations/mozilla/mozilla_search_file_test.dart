import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:seaman/domain/search_engine.dart';
import 'package:seaman/integrations/mozilla/mozilla_import_mapper.dart';
import 'package:seaman/integrations/mozilla/mozilla_search_file.dart';
import 'package:seaman/integrations/mozilla/mozlz4_decoder.dart';

void main() {
  group('MozillaSearchFile.parse', () {
    test('reads the decompressed fixture', () {
      final bytes = File('test/fixtures/mozilla/search.json.mozlz4')
          .readAsBytesSync();
      final file = MozillaSearchFile.parse(utf8.decode(decodeMozLz4(bytes)));
      expect(file.version, 14);
      expect(file.isTestedVersion, isTrue);
      // The string entry is skipped; every object is kept.
      expect(file.engines.map((e) => e.name), [
        'Google',
        'GitHub',
        'NixOS Packages',
        'Wikipedia (pt)',
        'Post Search',
        'Defined Alias',
        'Intranet',
        'Addon Engine',
        'GitHub',
      ]);
      final wikipedia = file.engines[3];
      expect(wikipedia.isUserEngine, isTrue);
      expect(wikipedia.alias, '@wp');
      expect(wikipedia.iconUrls, ['data:image/png;base64,iVBORw0KGgo=']);
      expect(wikipedia.urls, hasLength(2));
      expect(wikipedia.urls.first.params, [
        (name: 'search', value: '{searchTerms}'),
        (name: 'ns0', value: '1'),
      ]);
      expect(wikipedia.urls.last.isSearchResults, isFalse);
    });

    test('tolerates unexpected types and unknown keys', () {
      final file = MozillaSearchFile.parse('''
        {"version": "x", "future": true, "engines": [
          {"_name": 3, "_loadPath": "[user]", "_metaData": "nope",
           "_urls": [7, {"template": 1}, {"template": "https://a.example/?q={searchTerms}", "params": [1, {"name": "x"}]}],
           "_definedAlias": "@old", "_definedAliases": [null, "@d"], "_iconMapObj": {"32": "b", "16": "a", "x": 5}}
        ]}''');
      expect(file.version, isNull);
      expect(file.isTestedVersion, isFalse);
      final record = file.engines.single;
      expect(record.name, isNull);
      expect(record.alias, isNull);
      expect(record.definedAliases, ['@d', '@old']);
      expect(record.iconUrls, ['a', 'b']);
      expect(record.urls.single.params, isEmpty);
    });

    test('rejects documents without an engines list', () {
      for (final source in ['nope', '[]', '{"engines": {}}', '{}']) {
        expect(
          () => MozillaSearchFile.parse(source),
          throwsA(isA<MozillaSearchFormatException>()),
          reason: source,
        );
      }
    });
  });

  group('mapMozillaEngines', () {
    late List<MozillaMappedEngine> mapped;

    setUp(() {
      final source = File('test/fixtures/mozilla/search.json')
          .readAsStringSync();
      mapped = mapMozillaEngines(MozillaSearchFile.parse(source));
    });

    SearchEngineDraft draftOf(int index) =>
        (mapped[index] as MozillaImportableEngine).draft;

    MozillaSkipReason reasonOf(int index) =>
        (mapped[index] as MozillaSkippedEngine).reason;

    test('imports user engines with their alias and template', () {
      expect(
        draftOf(1),
        const SearchEngineDraft(
          name: 'GitHub',
          alias: '@gh',
          urlTemplate: 'https://github.com/search?q={searchTerms}',
        ),
      );
    });

    test('keeps aliases as stored, without adding "@"', () {
      expect(draftOf(2).alias, 'np');
    });

    test('appends GET params and uses the first icon', () {
      expect(
        draftOf(3).urlTemplate,
        'https://pt.wikipedia.org/w/index.php?search={searchTerms}&ns0=1',
      );
      expect(draftOf(3).iconUrl, 'data:image/png;base64,iVBORw0KGgo=');
    });

    test('falls back to defined aliases', () {
      expect(draftOf(5).alias, '@da');
    });

    test('reports engines that cannot be imported', () {
      expect(reasonOf(0), MozillaSkipReason.notUserEngine);
      expect(reasonOf(4), MozillaSkipReason.postMethod);
      expect(reasonOf(6), MozillaSkipReason.notUserEngine);
      expect(reasonOf(7), MozillaSkipReason.notUserEngine);
    });

    test('user engine without search URL', () {
      final file = MozillaSearchFile.parse(
        '{"engines": [{"_name": "x", "_loadPath": "[user]", "_urls": '
        '[{"template": "https://s.example/?q={searchTerms}", '
        '"type": "application/x-suggestions+json"}]}]}',
      );
      expect(
        (mapMozillaEngines(file).single as MozillaSkippedEngine).reason,
        MozillaSkipReason.noSearchUrl,
      );
    });

    test('encodes param text but keeps placeholders', () {
      final file = MozillaSearchFile.parse(
        '{"engines": [{"_name": "x", "_loadPath": "[user]", "_urls": '
        '[{"template": "https://s.example/find?", "params": '
        '[{"name": "q", "value": "{searchTerms}"}, '
        '{"name": "lang", "value": "a b&c"}]}]}]}',
      );
      expect(
        (mapMozillaEngines(file).single as MozillaImportableEngine)
            .draft
            .urlTemplate,
        'https://s.example/find?q={searchTerms}&lang=a+b%26c',
      );
    });
  });
}
