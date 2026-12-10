import 'dart:io';

import '../data/engine_collection_codec.dart';
import '../data/engine_store.dart';
import '../l10n/app_localizations.dart';

/// User-facing description of a storage failure.
String storageErrorMessage(AppLocalizations l10n, StorageException error) =>
    switch (error) {
      StorageFormatException(:final cause)
          when cause.error == CollectionFormatError.unsupportedVersion =>
        l10n.storageUnsupportedVersion,
      StorageFormatException(:final cause) => l10n.storageDamaged(
        cause.detail ?? cause.error.name,
      ),
      StorageReadException(:final cause) => l10n.storageReadFailed(
        describeError(cause),
      ),
      StorageWriteException(:final cause) => l10n.storageWriteFailed(
        describeError(cause),
      ),
    };

/// Short, user-facing description of an I/O or parsing error.
String describeError(Exception cause) => switch (cause) {
  FileSystemException(:final osError?) => osError.message,
  FileSystemException(:final message) => message,
  FormatException(:final message) => message,
  _ => cause.toString(),
};
