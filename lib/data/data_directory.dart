import 'package:path/path.dart' as p;

/// Name of the application's directory under the XDG data home.
const appDataDirectoryName = 'seaman';

/// Resolves the application's data directory following the XDG Base
/// Directory specification: `$XDG_DATA_HOME/seaman`, falling back to
/// `$HOME/.local/share/seaman`. Relative values of `XDG_DATA_HOME` are invalid
/// per the specification and ignored.
///
/// Throws [StateError] when neither variable provides an absolute path.
String resolveDataDirectory(Map<String, String> environment) {
  final dataHome = environment['XDG_DATA_HOME'];
  if (dataHome != null && p.isAbsolute(dataHome)) {
    return p.join(dataHome, appDataDirectoryName);
  }
  final home = environment['HOME'];
  if (home != null && p.isAbsolute(home)) {
    return p.join(home, '.local', 'share', appDataDirectoryName);
  }
  throw StateError(
    'Cannot locate the data directory: neither XDG_DATA_HOME nor HOME is set '
    'to an absolute path.',
  );
}
