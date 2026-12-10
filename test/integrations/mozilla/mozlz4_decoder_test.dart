import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:seaman/integrations/mozilla/mozlz4_decoder.dart';

/// Builds a Mozilla LZ4 file from a raw [block] and a [declaredSize].
Uint8List mozFile(List<int> block, int declaredSize) {
  final header = ByteData(4)..setUint32(0, declaredSize, Endian.little);
  return Uint8List.fromList([
    ...mozLz4Magic,
    ...header.buffer.asUint8List(),
    ...block,
  ]);
}

Matcher throwsMozLz4(MozLz4Error error) =>
    throwsA(isA<MozLz4Exception>().having((e) => e.error, 'error', error));

void main() {
  group('fixtures compressed by the reference liblz4 (python-lz4)', () {
    for (final name in ['search.json', 'mixed.bin']) {
      test(name, () {
        final compressed = File('test/fixtures/mozilla/$name.mozlz4')
            .readAsBytesSync();
        final expected = File('test/fixtures/mozilla/$name').readAsBytesSync();
        expect(decodeMozLz4(compressed), expected);
      });
    }
  });

  group('hand-built blocks', () {
    test('literals only', () {
      expect(
        decodeMozLz4(mozFile([0x30, ...'abc'.codeUnits], 3)),
        'abc'.codeUnits,
      );
    });

    test('empty content', () {
      expect(decodeMozLz4(mozFile([0x00], 0)), isEmpty);
      expect(decodeMozLz4(mozFile([], 0)), isEmpty);
    });

    test('overlapping match repeats the previous bytes', () {
      // "ab", then match offset 2 length 6 → "abababab", then literal "!".
      final block = [0x22, ...'ab'.codeUnits, 0x02, 0x00, 0x10, 0x21];
      expect(decodeMozLz4(mozFile(block, 9)), 'abababab!'.codeUnits);
    });

    test('run-length match with offset 1', () {
      // "x", then match offset 1 length 4+15+255+1 = 275, then "y".
      final block = [0x1f, 0x78, 0x01, 0x00, 0xff, 0x01, 0x10, 0x79];
      final out = decodeMozLz4(mozFile(block, 277));
      expect(out.first, 0x78);
      expect(out.sublist(0, 276).every((b) => b == 0x78), isTrue);
      expect(out.last, 0x79);
    });

    test('literal length with extension bytes (15 + 255 + 30)', () {
      final literals = List<int>.generate(300, (i) => i % 251);
      final block = [0xf0, 0xff, 30, ...literals];
      expect(decodeMozLz4(mozFile(block, 300)), literals);
    });
  });

  group('rejects invalid input', () {
    test('missing or wrong magic', () {
      expect(
        () => decodeMozLz4(Uint8List.fromList('{"version":1}'.codeUnits)),
        throwsMozLz4(MozLz4Error.invalidHeader),
      );
      expect(
        () => decodeMozLz4(Uint8List.fromList(mozLz4Magic)),
        throwsMozLz4(MozLz4Error.invalidHeader),
      );
    });

    test('declared size above the limit', () {
      expect(
        () => decodeMozLz4(mozFile([0x00], 1000), maxDecompressedBytes: 999),
        throwsMozLz4(MozLz4Error.tooLarge),
      );
      expect(
        () => decodeMozLz4(mozFile([0x00], 0xffffffff)),
        throwsMozLz4(MozLz4Error.tooLarge),
      );
    });

    test('corrupt blocks', () {
      const cases = <String, (List<int>, int)>{
        'size larger than content': ([0x30, 0x61, 0x62, 0x63], 4),
        'size smaller than content': ([0x30, 0x61, 0x62, 0x63], 2),
        'literals past input end': ([0x50, 0x61, 0x62], 5),
        'truncated offset': ([0x10, 0x61, 0x01], 10),
        'zero offset': ([0x10, 0x61, 0x00, 0x00, 0x00], 10),
        'offset before start': ([0x10, 0x61, 0x05, 0x00, 0x00], 10),
        'match past output end': ([0x1f, 0x61, 0x01, 0x00, 0x00], 5),
        'truncated length extension': ([0xf0, 0xff], 300),
        'empty block with content declared': (<int>[], 3),
      };
      for (final MapEntry(key: reason, value: (block, size)) in cases.entries) {
        expect(
          () => decodeMozLz4(mozFile(block, size)),
          throwsMozLz4(MozLz4Error.corrupt),
          reason: reason,
        );
      }
    });

    test('truncated real file', () {
      final compressed = File('test/fixtures/mozilla/search.json.mozlz4')
          .readAsBytesSync();
      expect(
        () => decodeMozLz4(Uint8List.sublistView(compressed, 0, 600)),
        throwsMozLz4(MozLz4Error.corrupt),
      );
    });
  });

  test('isMozLz4 checks the magic', () {
    expect(isMozLz4(mozFile([0x00], 0)), isTrue);
    expect(isMozLz4(Uint8List.fromList([1, 2, 3])), isFalse);
  });
}
