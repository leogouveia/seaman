import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:seaman/domain/id_generator.dart';

void main() {
  final pattern = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
  );

  test('produces RFC 4122 version 4 UUIDs', () {
    for (var i = 0; i < 100; i++) {
      expect(generateUuidV4(), matches(pattern));
    }
  });

  test('is deterministic for a seeded source', () {
    expect(generateUuidV4(Random(1)), generateUuidV4(Random(1)));
  });

  test('does not repeat in practice', () {
    final ids = {for (var i = 0; i < 1000; i++) generateUuidV4()};
    expect(ids, hasLength(1000));
  });
}
