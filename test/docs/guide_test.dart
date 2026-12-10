// Keeps docs/guide.md true: its examples, messages and exported policy are
// checked against the domain rules and the policy exporter.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:seaman/domain/alias.dart';
import 'package:seaman/domain/engine_query.dart';
import 'package:seaman/domain/search_engine.dart';
import 'package:seaman/domain/search_engine_validator.dart';
import 'package:seaman/domain/url_template.dart';
import 'package:seaman/integrations/mozilla/mozilla_policy.dart';

import '../support/engines.dart';

void main() {
  final guide = File('docs/guide.md').readAsStringSync();

  const youTube = SearchEngineDraft(
    name: 'YouTube',
    alias: '@yt',
    urlTemplate: 'https://www.youtube.com/results?search_query={searchTerms}',
  );
  const gitHub = SearchEngineDraft(
    name: 'GitHub',
    alias: '@gh',
    urlTemplate: 'https://github.com/search?q={searchTerms}&type=repositories',
  );
  const nix = SearchEngineDraft(
    name: 'NixOS Packages',
    alias: '@nix',
    urlTemplate: 'https://search.nixos.org/packages?channel=unstable&query={searchTerms}',
  );
  const pub = SearchEngineDraft(
    name: 'pub.dev',
    alias: '@pub',
    urlTemplate: 'https://pub.dev/packages?q={searchTerms}',
  );
  const wikipedia = SearchEngineDraft(
    name: 'Wikipedia (PT)',
    alias: '@wp',
    urlTemplate: 'https://pt.wikipedia.org/w/index.php?search={searchTerms}',
  );
  const examples = [youTube, gitHub, nix, pub, wikipedia];

  List<SearchEngine> collection(Iterable<SearchEngineDraft> drafts) => [
    for (final (i, d) in drafts.indexed) d.toEngine('id-$i'),
  ];

  test('the example table lists every example as written', () {
    for (final example in examples) {
      expect(
        guide,
        contains(
          '| ${example.name} | `${example.alias}` | '
          '`${example.urlTemplate}` |',
        ),
      );
    }
  });

  test('the examples are valid when added one after the other', () {
    final added = <SearchEngine>[];
    for (final (i, example) in examples.indexed) {
      final result = SearchEngineValidator.validate(example, existing: added);
      expect(result.isValid, isTrue, reason: '${example.name}: $result');
      added.add(example.toEngine('id-$i'));
    }
  });

  test('trying the examples opens the addresses in the guide', () {
    for (final (example, terms, opened) in [
      (
        youTube,
        'flutter yaru',
        'https://www.youtube.com/results?search_query=flutter%20yaru',
      ),
      (gitHub, 'yaru', 'https://github.com/search?q=yaru&type=repositories'),
      (
        nix,
        'firefox',
        'https://search.nixos.org/packages?channel=unstable&query=firefox',
      ),
      (pub, 'file_selector', 'https://pub.dev/packages?q=file_selector'),
      (wikipedia, 'Linux', 'https://pt.wikipedia.org/w/index.php?search=Linux'),
    ]) {
      expect(UrlTemplate.expand(example.urlTemplate, terms).toString(), opened);
      expect(guide, contains(opened));
    }
  });

  test('the mistakes table matches the validation rules', () {
    final existing = collection([gitHub]);
    AliasError? alias(String value) => SearchEngineValidator.validate(
      draft(name: 'YouTube', alias: value, urlTemplate: youTube.urlTemplate),
      existing: existing,
    ).alias;
    UrlTemplateError? url(String value) => UrlTemplate.check(value);

    expect(alias('yt'), AliasError.missingPrefix);
    expect(alias('@'), AliasError.emptyAfterPrefix);
    expect(alias('@you tube'), AliasError.containsWhitespace);
    expect(alias('@GH'), AliasError.duplicate);
    expect(
      url('www.youtube.com/results?search_query={searchTerms}'),
      UrlTemplateError.invalid,
    );
    expect(
      url('https://www.youtube.com/results?search_query='),
      UrlTemplateError.missingPlaceholder,
    );
    expect(
      url('https://www.youtube.com/results?search_query={searchTerms} x'),
      UrlTemplateError.containsWhitespace,
    );
  });

  test('searching the list finds what the guide says', () {
    final engines = collection(examples);
    List<String> names(String text) =>
        queryEngines(engines, text: text).map((e) => e.name).toList();

    expect(names('nix'), ['NixOS Packages']);
    expect(names('wiki'), ['Wikipedia (PT)']);
  });

  test('the exported policy is the one shown in the guide', () {
    // After the guide's edit (GitHub searches code) and delete (pub.dev).
    final engines = collection([
      youTube,
      const SearchEngineDraft(
        name: 'GitHub',
        alias: '@gh',
        urlTemplate: 'https://github.com/search?q={searchTerms}&type=code',
      ),
      nix,
      wikipedia,
    ]);
    // The export dialog passes its selection sorted by name.
    final export = MozillaPolicyExporter.create(queryEngines(engines));

    final shown = RegExp(
      r'the new file is:\n\n```json\n(.*?)\n```',
      dotAll: true,
    ).firstMatch(guide);
    expect(shown, isNotNull);
    expect(jsonDecode(export.content), jsonDecode(shown!.group(1)!));
  });
}
