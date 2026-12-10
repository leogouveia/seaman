import 'package:flutter_test/flutter_test.dart';
import 'package:seaman/domain/alias.dart';

void main() {
  group('AliasPolicy.check', () {
    test('accepts a prefixed alias without whitespace', () {
      expect(AliasPolicy.check('@gh'), isNull);
      expect(AliasPolicy.check('@nix-pkgs.2'), isNull);
      expect(AliasPolicy.check('@GH'), isNull);
    });

    test('rejects an empty alias', () {
      expect(AliasPolicy.check(''), AliasError.required);
    });

    test('requires the @ prefix and never adds it', () {
      expect(AliasPolicy.check('gh'), AliasError.missingPrefix);
      expect(AliasPolicy.check('g@h'), AliasError.missingPrefix);
    });

    test('requires a keyword after the prefix', () {
      expect(AliasPolicy.check('@'), AliasError.emptyAfterPrefix);
    });

    test('rejects inner whitespace', () {
      expect(AliasPolicy.check('@g h'), AliasError.containsWhitespace);
      expect(AliasPolicy.check('@g\th'), AliasError.containsWhitespace);
    });
  });

  group('AliasPolicy.sameAlias', () {
    test('is case-insensitive and ignores surrounding whitespace', () {
      expect(AliasPolicy.sameAlias('@GH', '@gh'), isTrue);
      expect(AliasPolicy.sameAlias(' @gh ', '@gh'), isTrue);
      expect(AliasPolicy.sameAlias('@gh', '@ghx'), isFalse);
    });
  });
}
