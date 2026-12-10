import 'dart:typed_data';

/// Magic bytes at the start of Mozilla's LZ4 files (`mozLz40\0`).
final mozLz4Magic = Uint8List.fromList('mozLz40\u0000'.codeUnits);

/// Default upper bound for the declared decompressed size. Real
/// `search.json` files are tens of kilobytes.
const defaultMaxDecompressedBytes = 64 * 1024 * 1024;

/// Decodes a Mozilla LZ4 file (`*.mozlz4`, `*.jsonlz4`).
///
/// Format, as written by Firefox's `IOUtils` (`compress: true`):
///
/// | Offset | Size | Content                                           |
/// |--------|------|---------------------------------------------------|
/// | 0      | 8    | magic `mozLz40\0`                                 |
/// | 8      | 4    | decompressed size, unsigned 32-bit little-endian  |
/// | 12     | …    | one LZ4 *block* (not the LZ4 frame format)        |
///
/// The input is treated as untrusted: every length and offset is
/// bounds-checked, the declared size is capped by [maxDecompressedBytes], and
/// the output must be exactly the declared size.
///
/// Throws [MozLz4Exception].
Uint8List decodeMozLz4(
  Uint8List input, {
  int maxDecompressedBytes = defaultMaxDecompressedBytes,
}) {
  const headerLength = 12;
  if (input.length < headerLength || !_startsWithMagic(input)) {
    throw const MozLz4Exception(MozLz4Error.invalidHeader);
  }
  final declared = ByteData.sublistView(
    input,
    8,
    headerLength,
  ).getUint32(0, Endian.little);
  if (declared > maxDecompressedBytes) {
    throw MozLz4Exception(MozLz4Error.tooLarge, 'declared $declared bytes');
  }
  return decodeLz4Block(
    Uint8List.sublistView(input, headerLength),
    decompressedSize: declared,
  );
}

/// Whether [bytes] starts with the Mozilla LZ4 magic.
bool isMozLz4(Uint8List bytes) =>
    bytes.length >= mozLz4Magic.length && _startsWithMagic(bytes);

bool _startsWithMagic(Uint8List bytes) {
  for (var i = 0; i < mozLz4Magic.length; i++) {
    if (bytes[i] != mozLz4Magic[i]) return false;
  }
  return true;
}

/// Decodes a raw LZ4 block whose decompressed size is known.
///
/// A block is a series of sequences: a token (high nibble: literal length,
/// low nibble: match length − 4; 15 means "more length bytes follow, each
/// added until one is not 255"), the literals, then a 2-byte little-endian
/// back-reference offset and the match. The last sequence has literals only.
///
/// Throws [MozLz4Exception] with [MozLz4Error.corrupt] on any inconsistency.
Uint8List decodeLz4Block(Uint8List src, {required int decompressedSize}) {
  final out = Uint8List(decompressedSize);
  var ip = 0;
  var op = 0;

  Never corrupt(String reason) =>
      throw MozLz4Exception(MozLz4Error.corrupt, reason);

  int readLength(int base) {
    var length = base;
    if (base != 15) return length;
    while (true) {
      if (ip >= src.length) corrupt('truncated length');
      final byte = src[ip++];
      length += byte;
      if (byte != 255) return length;
    }
  }

  if (src.isEmpty) {
    if (decompressedSize == 0) return out;
    corrupt('empty block');
  }

  while (true) {
    if (ip >= src.length) corrupt('truncated sequence');
    final token = src[ip++];

    final literalLength = readLength(token >> 4);
    if (literalLength > src.length - ip) corrupt('literals past input end');
    if (literalLength > out.length - op) corrupt('literals past output end');
    out.setRange(op, op + literalLength, src, ip);
    ip += literalLength;
    op += literalLength;

    if (ip == src.length) break; // the last sequence has no match

    if (src.length - ip < 2) corrupt('truncated offset');
    final offset = src[ip] | (src[ip + 1] << 8);
    ip += 2;
    if (offset == 0 || offset > op) corrupt('invalid match offset');

    final matchLength = readLength(token & 0x0f) + 4;
    if (matchLength > out.length - op) corrupt('match past output end');
    // Byte by byte: matches may overlap the bytes they produce.
    for (var i = 0; i < matchLength; i++) {
      out[op] = out[op - offset];
      op++;
    }
  }

  if (op != decompressedSize) {
    corrupt('decoded $op bytes, header declares $decompressedSize');
  }
  return out;
}

enum MozLz4Error { invalidHeader, tooLarge, corrupt }

final class MozLz4Exception implements Exception {
  const MozLz4Exception(this.error, [this.detail]);

  final MozLz4Error error;
  final String? detail;

  @override
  String toString() =>
      'MozLz4Exception(${error.name}${detail == null ? '' : ': $detail'})';
}
