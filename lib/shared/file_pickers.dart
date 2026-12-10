import 'dart:io';

import 'package:file_selector/file_selector.dart';

/// Asks the user where to save a file. Resolves to the chosen path, or `null`
/// when cancelled. Injected so widgets can be tested without native dialogs.
typedef SaveLocationPicker = Future<String?> Function({
  required String suggestedName,
  required String confirmLabel,
});

/// [SaveLocationPicker] backed by the desktop's native save dialog.
Future<String?> pickSaveLocationWithDialog({
  required String suggestedName,
  required String confirmLabel,
}) async {
  final location = await getSaveLocation(
    suggestedName: suggestedName,
    confirmButtonText: confirmLabel,
    acceptedTypeGroups: const [
      XTypeGroup(label: 'JSON', extensions: ['json']),
    ],
  );
  return location?.path;
}

/// Asks the user for a file to open. Resolves to its path, or `null` when
/// cancelled. The dialog starts in the first of [initialDirectories] that
/// exists.
typedef OpenFilePicker = Future<String?> Function({
  required String confirmLabel,
  required String typeLabel,
  required List<String> extensions,
  List<String> initialDirectories,
});

/// [OpenFilePicker] backed by the desktop's native open dialog.
Future<String?> pickFileWithDialog({
  required String confirmLabel,
  required String typeLabel,
  required List<String> extensions,
  List<String> initialDirectories = const [],
}) async {
  final file = await openFile(
    confirmButtonText: confirmLabel,
    initialDirectory: initialDirectories
        .where((path) => Directory(path).existsSync())
        .firstOrNull,
    acceptedTypeGroups: [XTypeGroup(label: typeLabel, extensions: extensions)],
  );
  return file?.path;
}
