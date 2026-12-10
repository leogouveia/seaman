import 'dart:convert';
import 'dart:io';

import '../../domain/search_engine.dart';
import '../../shared/atomic_write.dart';
import 'mozilla_policy.dart';

/// Upper bound for an existing `policies.json` to merge into. Real policy
/// files are a few kilobytes; anything far larger is not one.
const maxPolicyFileBytes = 4 * 1024 * 1024;

/// A computed export, ready to be written after the user confirms it.
final class PolicyExportPlan {
  const PolicyExportPlan({
    required this.path,
    required this.export,
    required this.replacesExistingFile,
  });

  final String path;
  final PolicyExport export;

  /// Whether [path] already holds a policy document that will be updated.
  final bool replacesExistingFile;
}

/// Reads and writes `policies.json` files chosen by the user.
///
/// Nothing is written by [plan]: the caller shows what will change and only
/// then calls [write]. The browser installation is never modified directly.
class PolicyFileService {
  const PolicyFileService();

  /// Computes the export of [engines] to [path], merging into the existing
  /// file if there is one.
  ///
  /// Throws [PolicyFileException] if the existing file cannot be read or is
  /// not a policy document that can be updated safely.
  Future<PolicyExportPlan> plan(
    String path,
    Iterable<SearchEngine> engines,
  ) async {
    final file = File(path);
    final String? existing;
    try {
      existing = await _readExisting(file);
    } on FileSystemException catch (e) {
      throw PolicyFileException(path, PolicyFileError.unreadable, e);
    } on FormatException catch (e) {
      throw PolicyFileException(path, PolicyFileError.invalidContent, e);
    }
    if (existing == null) {
      return PolicyExportPlan(
        path: path,
        export: MozillaPolicyExporter.create(engines),
        replacesExistingFile: false,
      );
    }
    try {
      return PolicyExportPlan(
        path: path,
        export: MozillaPolicyExporter.mergeInto(existing, engines),
        replacesExistingFile: true,
      );
    } on PolicyFormatException catch (e) {
      throw PolicyFileException(path, PolicyFileError.invalidContent, e);
    }
  }

  /// Writes [plan] atomically, keeping the previous file as `<path>.bak`.
  ///
  /// Throws [PolicyFileException] when the file cannot be written; the
  /// existing file is then left untouched.
  Future<void> write(PolicyExportPlan plan) async {
    try {
      await writeStringAtomically(File(plan.path), plan.export.content);
    } on FileSystemException catch (e) {
      throw PolicyFileException(plan.path, PolicyFileError.unwritable, e);
    }
  }

  /// Returns the file's text, or `null` when it does not exist.
  static Future<String?> _readExisting(File file) async {
    final RandomAccessFile handle;
    try {
      handle = await file.open();
    } on PathNotFoundException {
      return null;
    }
    try {
      final length = await handle.length();
      if (length > maxPolicyFileBytes) {
        throw const FormatException('File too large for a policy document');
      }
      return utf8.decode(await handle.read(length));
    } finally {
      await handle.close();
    }
  }
}

enum PolicyFileError { unreadable, invalidContent, unwritable }

final class PolicyFileException implements Exception {
  const PolicyFileException(this.path, this.error, this.cause);

  final String path;
  final PolicyFileError error;
  final Exception cause;

  @override
  String toString() => 'PolicyFileException(${error.name}, $path): $cause';
}
