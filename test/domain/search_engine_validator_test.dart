import 'package:flutter_test/flutter_test.dart';
import 'package:seaman/domain/alias.dart';
import 'package:seaman/domain/search_engine.dart';
import 'package:seaman/domain/search_engine_validator.dart';
import 'package:seaman/domain/url_template.dart';

import '../support/engines.dart';

void main() {
  ValidationResult validate(
    SearchEngineDraft input, {
    List<SearchEngine> existing = const [],
    String? editingId,
  }) => SearchEngineValidator.validate(
    input,
    existing: existing,
    editingId: editingId,
  );

  test('accepts a valid draft', () {
    expect(validate(draft()).isValid, isTrue);
  });

  test('validates after trimming surrounding whitespace', () {
    final result = validate(
      draft(
        name: '  GitHub ',
        alias: ' @gh ',
        urlTemplate: ' https://github.com/search?q={searchTerms} ',
      ),
    );
    expect(result.isValid, isTrue);
  });

  test('requires a non-blank name', () {
    expect(validate(draft(name: '   ')).name, NameError.required);
  });

  test('reports one error per invalid field', () {
    final result = validate(
      draft(name: '', alias: 'gh', urlTemplate: 'https://x.com/', iconUrl: 'x'),
    );
    expect(
      result,
      const ValidationResult(
        name: NameError.required,
        alias: AliasError.missingPrefix,
        urlTemplate: UrlTemplateError.missingPlaceholder,
        iconUrl: IconUrlError.invalid,
      ),
    );
    expect(result.isValid, isFalse);
  });

  group('alias uniqueness', () {
    final existing = [engine(id: 'a', alias: '@gh')];

    test('detects duplicates case-insensitively', () {
      expect(
        validate(draft(alias: '@GH'), existing: existing).alias,
        AliasError.duplicate,
      );
    });

    test('ignores the engine being edited', () {
      expect(
        validate(
          draft(alias: '@GH'),
          existing: existing,
          editingId: 'a',
        ).alias,
        isNull,
      );
    });

    test('still detects conflicts with other engines while editing', () {
      final two = [...existing, engine(id: 'b', alias: '@yt')];
      expect(
        validate(
          draft(alias: '@yt'),
          existing: two,
          editingId: 'a',
        ).alias,
        AliasError.duplicate,
      );
    });
  });

  group('icon URL', () {
    test('is optional', () {
      expect(validate(draft(iconUrl: '')).iconUrl, isNull);
    });

    test('accepts http, https and data URLs', () {
      for (final url in [
        'https://github.com/favicon.ico',
        'http://example.com/icon.png',
        'data:image/png;base64,iVBORw0KGgo=',
      ]) {
        expect(validate(draft(iconUrl: url)).iconUrl, isNull, reason: url);
      }
    });

    test('rejects other schemes and malformed URLs', () {
      expect(
        validate(draft(iconUrl: 'file:///tmp/icon.png')).iconUrl,
        IconUrlError.unsupportedScheme,
      );
      expect(
        validate(draft(iconUrl: 'favicon.ico')).iconUrl,
        IconUrlError.invalid,
      );
    });
  });

  test('normalized drafts store empty optional fields as null', () {
    final result = draft(description: '  ', iconUrl: '').normalized();
    final built = result.toEngine('x');
    expect(built.description, isNull);
    expect(built.iconUrl, isNull);
  });
}
