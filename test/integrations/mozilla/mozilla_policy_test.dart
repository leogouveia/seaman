import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:seaman/integrations/mozilla/mozilla_policy.dart';

import '../../support/engines.dart';

void main() {
  final github = engine(id: '1', name: 'GitHub', alias: '@gh');
  final nix = engine(
    id: '2',
    name: 'NixOS Packages',
    alias: '@np',
    urlTemplate: 'https://search.nixos.org/packages?query={searchTerms}',
    description: 'Nix package search',
    iconUrl: 'https://search.nixos.org/favicon.png',
  );

  Map<String, Object?> decode(PolicyExport export) =>
      jsonDecode(export.content) as Map<String, Object?>;

  Object? add(PolicyExport export) =>
      ((decode(export)['policies']! as Map)['SearchEngines']! as Map)['Add'];

  Matcher throwsPolicyFormat(PolicyFormatError error) => throwsA(
    isA<PolicyFormatException>().having((e) => e.error, 'error', error),
  );

  group('create', () {
    test('produces the expected document', () {
      final expected = File('test/fixtures/mozilla/policies_expected.json')
          .readAsStringSync();
      final export = MozillaPolicyExporter.create([github, nix]);
      expect(export.content, expected);
      expect(
        (
          export.added,
          export.replaced,
          export.keptEngines,
          export.keptPolicies,
        ),
        (2, 0, 0, 0),
      );
    });

    test('omits optional fields that are not set, and Method', () {
      final entry =
          (add(MozillaPolicyExporter.create([github]))! as List).single as Map;
      expect(entry.keys, ['Name', 'URLTemplate', 'Alias']);
    });
  });

  group('merge', () {
    const existing = '''
{
  "comment": "kept",
  "policies": {
    "DisableTelemetry": true,
    "Preferences": {"browser.startup.page": 3},
    "SearchEngines": {
      "Default": "DuckDuckGo",
      "Remove": ["Bing"],
      "Add": [
        {"Name": "Intranet", "URLTemplate": "https://intranet/?q={searchTerms}"},
        {"Name": "github", "URLTemplate": "https://old.example/{searchTerms}", "Method": "POST"},
        "not an object"
      ]
    }
  }
}''';

    test('preserves everything that is not one of the exported engines', () {
      final export = MozillaPolicyExporter.mergeInto(existing, [github, nix]);
      final document = decode(export);
      expect(document['comment'], 'kept');
      final policies = document['policies']! as Map<String, Object?>;
      expect(policies['DisableTelemetry'], isTrue);
      expect(policies['Preferences'], {'browser.startup.page': 3});
      final searchEngines = policies['SearchEngines']! as Map<String, Object?>;
      expect(searchEngines['Default'], 'DuckDuckGo');
      expect(searchEngines['Remove'], ['Bing']);
      expect(policies.keys, [
        'DisableTelemetry',
        'Preferences',
        'SearchEngines',
      ]);
    });

    test('replaces same-name entries in place and appends new ones', () {
      final export = MozillaPolicyExporter.mergeInto(existing, [github, nix]);
      expect(add(export), [
        {
          'Name': 'Intranet',
          'URLTemplate': 'https://intranet/?q={searchTerms}',
        },
        {
          'Name': 'GitHub',
          'URLTemplate': 'https://github.com/search?q={searchTerms}',
          'Alias': '@gh',
        },
        'not an object',
        {
          'Name': 'NixOS Packages',
          'URLTemplate':
              'https://search.nixos.org/packages?query={searchTerms}',
          'Alias': '@np',
          'Description': 'Nix package search',
          'IconURL': 'https://search.nixos.org/favicon.png',
        },
      ]);
      expect(
        (
          export.added,
          export.replaced,
          export.keptEngines,
          export.keptPolicies,
        ),
        (1, 1, 2, 2),
      );
    });

    test('adds SearchEngines to a document without it', () {
      final export = MozillaPolicyExporter.mergeInto(
        '{"policies": {"DisableTelemetry": true}}',
        [github],
      );
      expect(add(export), hasLength(1));
      expect(export.keptPolicies, 1);
    });

    test('accepts an empty object', () {
      expect(
        add(MozillaPolicyExporter.mergeInto('{}', [github])),
        hasLength(1),
      );
    });

    test('refuses documents it cannot safely modify', () {
      const cases = {
        '{"policies": ': PolicyFormatError.invalidJson,
        '[]': PolicyFormatError.notAnObject,
        '{"policies": []}': PolicyFormatError.unexpectedShape,
        '{"policies": {"SearchEngines": "x"}}':
            PolicyFormatError.unexpectedShape,
        '{"policies": {"SearchEngines": {"Add": {}}}}':
            PolicyFormatError.unexpectedShape,
      };
      for (final MapEntry(key: source, value: error) in cases.entries) {
        expect(
          () => MozillaPolicyExporter.mergeInto(source, [github]),
          throwsPolicyFormat(error),
          reason: source,
        );
      }
    });
  });

  test('duplicateNames reports names shared case-insensitively', () {
    expect(MozillaPolicyExporter.duplicateNames([github, nix]), isEmpty);
    expect(
      MozillaPolicyExporter.duplicateNames([
        github,
        engine(id: '3', name: 'github ', alias: '@g2'),
      ]),
      {'GitHub', 'github '},
    );
  });
}
