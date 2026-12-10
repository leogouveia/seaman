import 'package:flutter_test/flutter_test.dart';
import 'package:seaman/domain/engine_query.dart';

import '../support/engines.dart';

void main() {
  final github = engine(id: '1', name: 'GitHub', alias: '@gh');
  final youtube = engine(
    id: '2',
    name: 'youTube',
    alias: '@yt',
    urlTemplate: 'https://www.youtube.com/results?search_query={searchTerms}',
  );
  final nix = engine(
    id: '3',
    name: 'NixOS Packages',
    alias: '@np',
    urlTemplate: 'https://search.nixos.org/packages?query={searchTerms}',
    description: 'Nix package search',
  );
  final all = [youtube, nix, github];

  test('sorts by name case-insensitively by default', () {
    expect(queryEngines(all), [github, nix, youtube]);
  });

  test('sorts by alias', () {
    expect(queryEngines(all, order: EngineSortOrder.alias), [
      github,
      nix,
      youtube,
    ]);
  });

  test('filters across name, alias, URL and description', () {
    expect(queryEngines(all, text: 'TUBE'), [youtube]);
    expect(queryEngines(all, text: '@np'), [nix]);
    expect(queryEngines(all, text: 'github.com'), [github]);
    expect(queryEngines(all, text: 'package search'), [nix]);
    expect(queryEngines(all, text: 'nothing'), isEmpty);
  });

  test('blank filter returns everything', () {
    expect(queryEngines(all, text: '   '), hasLength(3));
  });

  test('ties fall back to a stable order', () {
    final a = engine(id: 'a', name: 'Same', alias: '@x');
    final b = engine(id: 'b', name: 'same', alias: '@x2');
    expect(queryEngines([b, a]), [a, b]);
  });
}
