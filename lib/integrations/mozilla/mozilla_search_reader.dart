import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import 'mozilla_import_mapper.dart';
import 'mozilla_search_file.dart';
import 'mozlz4_decoder.dart';

/// Upper bound for the file chosen for import. Real `search.json.mozlz4`
/// files are a few kilobytes.
const maxSearchFileBytes = 16 * 1024 * 1024;

/// What was read from a Firefox or Zen search settings file.
final class MozillaSearchImport {
  const MozillaSearchImport({
    required this.path,
    required this.version,
    required this.isTestedVersion,
    required this.engines,
  });

  final String path;
  final int? version;
  final bool isTestedVersion;
  final List<MozillaMappedEngine> engines;
}

/// Reads `search.json.mozlz4` files chosen by the user. Also accepts the
/// decompressed `search.json`.
///
/// The file is only read, never modified, and its content is never logged.
class MozillaSearchReader {
  const MozillaSearchReader();

  /// Throws [MozillaReadException].
  Future<MozillaSearchImport> read(String path) async {
    final Uint8List bytes;
    try {
      final file = File(path);
      if (await file.length() > maxSearchFileBytes) {
        throw MozillaReadException(path, MozillaReadError.tooLarge);
      }
      bytes = await file.readAsBytes();
    } on FileSystemException catch (e) {
      throw MozillaReadException(path, MozillaReadError.unreadable, e);
    }
    return parse(path, bytes);
  }

  /// Parses already read [bytes]. Throws [MozillaReadException].
  static MozillaSearchImport parse(String path, Uint8List bytes) {
    final Uint8List json;
    if (isMozLz4(bytes)) {
      try {
        json = decodeMozLz4(bytes);
      } on MozLz4Exception catch (e) {
        throw MozillaReadException(
          path,
          e.error == MozLz4Error.tooLarge
              ? MozillaReadError.tooLarge
              : MozillaReadError.corrupt,
          e,
        );
      }
    } else if (_looksLikeJson(bytes)) {
      json = bytes;
    } else {
      throw MozillaReadException(path, MozillaReadError.notSearchFile);
    }
    try {
      final file = MozillaSearchFile.parse(utf8.decode(json));
      return MozillaSearchImport(
        path: path,
        version: file.version,
        isTestedVersion: file.isTestedVersion,
        engines: mapMozillaEngines(file),
      );
    } on FormatException catch (e) {
      throw MozillaReadException(path, MozillaReadError.notSearchFile, e);
    } on MozillaSearchFormatException catch (e) {
      throw MozillaReadException(path, MozillaReadError.notSearchFile, e);
    }
  }

  static bool _looksLikeJson(Uint8List bytes) {
    for (final byte in bytes) {
      if (byte == 0x7b) return true; // {
      if (byte != 0x20 && byte != 0x09 && byte != 0x0a && byte != 0x0d) {
        return false;
      }
    }
    return false;
  }
}

enum MozillaReadError {
  /// The file could not be read (missing, permissions, I/O error).
  unreadable,

  /// Larger than the accepted limits.
  tooLarge,

  /// A Mozilla LZ4 file whose content is damaged.
  corrupt,

  /// Not a Firefox search settings file.
  notSearchFile,
}

final class MozillaReadException implements Exception {
  const MozillaReadException(this.path, this.error, [this.cause]);

  final String path;
  final MozillaReadError error;
  final Exception? cause;

  @override
  String toString() => 'MozillaReadException($path, ${error.name}: $cause)';
}

/// Folders where Firefox and Zen keep their profiles, most likely first, to
/// open the file dialog in a useful place. Only a hint: the user still picks
/// `search.json.mozlz4` inside a profile folder.
List<String> mozillaProfileRoots(Map<String, String> environment) {
  final home = environment['HOME'];
  if (home == null || !p.isAbsolute(home)) return const [];
  final configured = environment['XDG_CONFIG_HOME'];
  final config = configured != null && p.isAbsolute(configured)
      ? configured
      : p.join(home, '.config');
  return [
    p.join(config, 'mozilla', 'firefox'),
    p.join(home, '.mozilla', 'firefox'),
    p.join(config, 'zen'),
    p.join(home, '.zen'),
    p.join(home, '.var', 'app', 'org.mozilla.firefox', '.mozilla', 'firefox'),
    p.join(home, '.var', 'app', 'app.zen_browser.zen', '.zen'),
    p.join(home, 'snap', 'firefox', 'common', '.mozilla', 'firefox'),
  ];
}
