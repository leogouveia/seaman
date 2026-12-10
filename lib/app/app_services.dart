import '../data/backup_file_service.dart';
import '../integrations/mozilla/mozilla_search_reader.dart';
import '../integrations/mozilla/policy_file_service.dart';
import '../shared/file_pickers.dart';
import '../shared/url_opener.dart';

/// Desktop and file-system services the UI depends on, injected from `main`
/// so that widget tests can replace them.
final class AppServices {
  const AppServices({
    required this.openUrl,
    required this.pickSaveLocation,
    required this.pickFile,
    this.policyFiles = const PolicyFileService(),
    this.backupFiles = const BackupFileService(),
    this.mozillaReader = const MozillaSearchReader(),
    this.mozillaProfileRoots = const [],
  });

  final UrlOpener openUrl;
  final SaveLocationPicker pickSaveLocation;
  final OpenFilePicker pickFile;
  final PolicyFileService policyFiles;
  final BackupFileService backupFiles;
  final MozillaSearchReader mozillaReader;

  /// See [mozillaProfileRoots].
  final List<String> mozillaProfileRoots;
}
