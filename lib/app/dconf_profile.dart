import 'package:path/path.dart' as p;

/// Whether Yaru can safely read the desktop accent color from dconf.
///
/// Yaru reads it through the pure-Dart `gsettings` package, whose dconf client
/// only understands `user-db` and `system-db` profile sources and throws an
/// unhandled exception on any other (for example the `file-db` sources that
/// NixOS writes to `/etc/dconf/profile/user`). This mirrors that client's
/// profile lookup so the app can skip accent detection when it would fail.
///
/// [readLines] returns the lines of a file, or `null` if it does not exist or
/// cannot be read.
bool canReadDconfAccent({
  required Map<String, String> environment,
  required List<String>? Function(String path) readLines,
}) {
  for (final path in _profileCandidates(environment)) {
    final lines = readLines(path);
    if (lines != null) return lines.every(_isSupportedSourceLine);
  }
  // No profile file: the client falls back to the default user database.
  return true;
}

const _supportedSources = {'user-db', 'system-db'};

bool _isSupportedSourceLine(String rawLine) {
  final commentStart = rawLine.lastIndexOf('#');
  final line =
      (commentStart >= 0 ? rawLine.substring(0, commentStart) : rawLine).trim();
  if (line.isEmpty) return true;
  final separator = line.indexOf(':');
  return separator > 0 &&
      _supportedSources.contains(line.substring(0, separator));
}

Iterable<String> _profileCandidates(Map<String, String> environment) sync* {
  final profile = environment['DCONF_PROFILE'];
  if (profile != null && profile.isNotEmpty) {
    if (p.isAbsolute(profile)) {
      yield profile;
    } else {
      yield* _namedProfilePaths(profile, environment);
    }
    return;
  }
  final runtimeDir = environment['XDG_RUNTIME_DIR'];
  if (runtimeDir != null && runtimeDir.isNotEmpty) {
    yield p.join(runtimeDir, 'dconf', 'profile');
  }
  yield* _namedProfilePaths('user', environment);
}

Iterable<String> _namedProfilePaths(
  String name,
  Map<String, String> environment,
) sync* {
  yield p.join('/etc', 'dconf', 'profile', name);
  final dataDirs = environment['XDG_DATA_DIRS'];
  final dirs = dataDirs == null || dataDirs.isEmpty
      ? const ['/usr/local/share', '/usr/share']
      : dataDirs.split(':').where((dir) => dir.isNotEmpty);
  for (final dir in dirs) {
    yield p.join(dir, 'dconf', 'profile', name);
  }
}
