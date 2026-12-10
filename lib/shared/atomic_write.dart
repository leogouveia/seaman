import 'dart:io';

/// Replaces [target]'s content with [content] without ever leaving a partially
/// written file:
///
/// 1. writes `<target>.tmp` in the same directory and flushes it to disk;
/// 2. when [keepBackup] is set and [target] exists, copies it to
///    `<target>.bak`;
/// 3. renames the temporary file over [target] (atomic on POSIX
///    filesystems).
///
/// On failure the temporary file is removed (best effort), [target] is left
/// untouched and the [FileSystemException] is rethrown.
Future<void> writeStringAtomically(
  File target,
  String content, {
  bool keepBackup = true,
}) async {
  final temporary = File('${target.path}.tmp');
  try {
    await temporary.writeAsString(content, flush: true);
    if (keepBackup && await target.exists()) {
      await target.copy('${target.path}.bak');
    }
    await temporary.rename(target.path);
  } on FileSystemException {
    await _deleteQuietly(temporary);
    rethrow;
  }
}

/// Best-effort cleanup after a failed write: the original error is the one
/// worth reporting, so a failure here is deliberately not propagated.
Future<void> _deleteQuietly(File file) async {
  try {
    await file.delete();
  } on FileSystemException {
    // A stray temporary file is harmless: the next write replaces it.
  }
}
