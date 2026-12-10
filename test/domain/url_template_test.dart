import 'package:flutter_test/flutter_test.dart';
import 'package:seaman/domain/url_template.dart';

void main() {
  group('UrlTemplate.check', () {
    test('accepts http and https templates with the placeholder', () {
      expect(
        UrlTemplate.check('https://github.com/search?q={searchTerms}'),
        isNull,
      );
      expect(UrlTemplate.check('http://example.com/{searchTerms}'), isNull);
      expect(
        UrlTemplate.check(
          'https://search.nixos.org/packages?query={searchTerms}',
        ),
        isNull,
      );
    });

    test('rejects invalid templates with a specific error', () {
      const cases = {
        '': UrlTemplateError.required,
        'https://example.com/search?q=': UrlTemplateError.missingPlaceholder,
        'https://example.com/search?q={searchterms}':
            UrlTemplateError.missingPlaceholder,
        'https://exa mple.com/{searchTerms}':
            UrlTemplateError.containsWhitespace,
        'example.com/{searchTerms}': UrlTemplateError.invalid,
        'ftp://example.com/{searchTerms}': UrlTemplateError.unsupportedScheme,
        'javascript:alert({searchTerms})': UrlTemplateError.unsupportedScheme,
        'file:///etc/{searchTerms}': UrlTemplateError.unsupportedScheme,
        'https:///{searchTerms}': UrlTemplateError.missingHost,
      };
      for (final MapEntry(key: template, value: error) in cases.entries) {
        expect(UrlTemplate.check(template), error, reason: template);
      }
    });
  });

  group('UrlTemplate.expand', () {
    const template = 'https://example.com/search?q={searchTerms}';

    test('percent-encodes the search term', () {
      expect(
        UrlTemplate.expand(template, 'hello world').toString(),
        'https://example.com/search?q=hello%20world',
      );
      expect(
        UrlTemplate.expand(template, 'a&b=c#d/e?f+g').toString(),
        'https://example.com/search?q=a%26b%3Dc%23d%2Fe%3Ff%2Bg',
      );
      expect(
        UrlTemplate.expand(template, 'ação').toString(),
        'https://example.com/search?q=a%C3%A7%C3%A3o',
      );
    });

    test('keeps the term inside the path segment', () {
      final uri = UrlTemplate.expand(
        'https://example.com/wiki/{searchTerms}',
        'a/b c',
      );
      expect(uri.toString(), 'https://example.com/wiki/a%2Fb%20c');
      expect(uri.host, 'example.com');
    });

    test('replaces every placeholder', () {
      expect(
        UrlTemplate.expand(
          'https://example.com/{searchTerms}?q={searchTerms}',
          'x y',
        ).toString(),
        'https://example.com/x%20y?q=x%20y',
      );
    });

    test('refuses an invalid template', () {
      expect(
        () => UrlTemplate.expand('javascript:{searchTerms}', 'x'),
        throwsArgumentError,
      );
    });
  });
}
