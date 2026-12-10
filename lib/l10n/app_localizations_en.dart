// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Seaman';

  @override
  String get addEngine => 'Add search engine';

  @override
  String get searchHint => 'Search';

  @override
  String get sortTooltip => 'Sort';

  @override
  String get sortByName => 'Sort by name';

  @override
  String get sortByAlias => 'Sort by alias';

  @override
  String get editAction => 'Edit';

  @override
  String get deleteAction => 'Delete';

  @override
  String get loading => 'Loading…';

  @override
  String get emptyTitle => 'No search engines yet';

  @override
  String get emptyMessage => 'Add a search engine to manage it here.';

  @override
  String get noResultsTitle => 'No matching search engines';

  @override
  String noResultsMessage(String query) {
    return 'Nothing matches “$query”.';
  }

  @override
  String get clearSearch => 'Clear search';

  @override
  String get loadFailedTitle => 'Your search engines couldn\'t be loaded';

  @override
  String get storageUnsupportedVersion =>
      'The data file was saved by a newer version of Seaman.';

  @override
  String storageDamaged(String detail) {
    return 'The data file is damaged and can\'t be read ($detail).';
  }

  @override
  String storageReadFailed(String detail) {
    return 'The data file couldn\'t be read: $detail';
  }

  @override
  String storageWriteFailed(String detail) {
    return 'Changes couldn\'t be saved: $detail';
  }

  @override
  String dataFile(String path) {
    return 'File: $path';
  }

  @override
  String get retry => 'Try again';

  @override
  String get openFolder => 'Open folder';

  @override
  String get openFolderFailed => 'The folder couldn\'t be opened.';

  @override
  String get moveAside => 'Start with an empty collection';

  @override
  String get moveAsideConfirmTitle => 'Start with an empty collection?';

  @override
  String get moveAsideConfirmMessage =>
      'The current file will be renamed and kept in the same folder, so it can still be recovered.';

  @override
  String get moveAsideConfirm => 'Rename and start empty';

  @override
  String movedAside(String path) {
    return 'The previous file was kept as $path.';
  }

  @override
  String engineCreated(String name) {
    return '“$name” added';
  }

  @override
  String engineUpdated(String name) {
    return '“$name” saved';
  }

  @override
  String engineDeleted(String name) {
    return '“$name” deleted';
  }

  @override
  String get engineNotFound =>
      'This search engine no longer exists. The list was refreshed.';

  @override
  String deleteConfirmTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get deleteConfirmMessage =>
      'It will be removed from Seaman. Browsers where it was already added are not changed.';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get discard => 'Discard';

  @override
  String get discardTitle => 'Discard changes?';

  @override
  String get discardMessage =>
      'Your changes to this search engine will be lost.';

  @override
  String get formTitleNew => 'New search engine';

  @override
  String get formTitleEdit => 'Edit search engine';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldAlias => 'Alias';

  @override
  String get fieldAliasHelper =>
      'Keyword typed before the search terms, such as @gh.';

  @override
  String get fieldUrl => 'Search URL';

  @override
  String fieldUrlHelper(String placeholder) {
    return 'Write $placeholder where the search terms go.';
  }

  @override
  String get fieldDescription => 'Description (optional)';

  @override
  String get fieldIcon => 'Icon URL (optional)';

  @override
  String get fieldIconHelper =>
      'An http(s) or data: URL. Only data: icons are shown in Seaman; nothing is downloaded.';

  @override
  String get testTitle => 'Try it';

  @override
  String get testTerms => 'Search terms';

  @override
  String get testOpen => 'Open in browser';

  @override
  String get testOpenFailed => 'The browser couldn\'t be opened.';

  @override
  String get nameRequired => 'Enter a name.';

  @override
  String get aliasRequired => 'Enter an alias.';

  @override
  String get aliasMissingPrefix => 'The alias must start with @.';

  @override
  String get aliasEmptyAfterPrefix => 'Add a keyword after @.';

  @override
  String get aliasContainsWhitespace => 'The alias can\'t contain spaces.';

  @override
  String get aliasDuplicate => 'Another search engine already uses this alias.';

  @override
  String get urlRequired => 'Enter the search URL.';

  @override
  String get urlContainsWhitespace => 'The URL can\'t contain spaces.';

  @override
  String urlMissingPlaceholder(String placeholder) {
    return 'The URL must contain $placeholder.';
  }

  @override
  String get urlInvalid => 'Enter a complete URL, starting with https://.';

  @override
  String get urlUnsupportedScheme => 'Only http and https URLs are supported.';

  @override
  String get urlMissingHost =>
      'The URL needs a host name, such as example.com.';

  @override
  String get iconInvalid => 'Enter a complete URL.';

  @override
  String get iconUnsupportedScheme =>
      'Only http, https and data URLs are supported.';

  @override
  String get mainMenuTooltip => 'Main menu';

  @override
  String get exportMozillaPolicy => 'Export Firefox policy…';

  @override
  String get exportTitle => 'Export Firefox policy';

  @override
  String get exportIntro =>
      'Creates a policies.json file that adds the selected search engines to Firefox. Your browser is not changed: you choose where to save the file and how to install it.';

  @override
  String get selectAll => 'Select all';

  @override
  String get selectNone => 'Select none';

  @override
  String exportSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count search engines selected',
      one: '1 search engine selected',
      zero: 'No search engines selected',
    );
    return '$_temp0';
  }

  @override
  String exportDuplicateNames(String names) {
    return 'Firefox identifies search engines by name. Rename or deselect the ones that share a name: $names';
  }

  @override
  String get exportChooseFile => 'Choose file…';

  @override
  String get exportConfirmButton => 'Export';

  @override
  String get exportMergeTitle => 'Update the existing policy file?';

  @override
  String exportMergeMessage(String file) {
    return '$file already exists. Seaman will update its search engines and keep everything else.';
  }

  @override
  String exportMergeSummary(
    int added,
    int replaced,
    int keptEngines,
    int keptPolicies,
  ) {
    return 'Added: $added · Replaced: $replaced · Other search engines kept: $keptEngines · Other policies kept: $keptPolicies';
  }

  @override
  String exportMergeBackup(String file) {
    return 'The current version will be kept as $file.';
  }

  @override
  String get exportMergeConfirm => 'Update file';

  @override
  String get exportFailedTitle => 'The policy couldn\'t be exported';

  @override
  String policyUnreadable(String detail) {
    return 'The existing file couldn\'t be read: $detail';
  }

  @override
  String policyInvalid(String detail) {
    return 'The existing file isn\'t a policy file Seaman can update safely ($detail). Choose another file name or location.';
  }

  @override
  String policyUnwritable(String detail) {
    return 'The file couldn\'t be saved: $detail. If you chose a system folder, save it somewhere in your home folder and copy it with administrator rights.';
  }

  @override
  String get close => 'Close';

  @override
  String get instructionsTitle => 'Install the policy';

  @override
  String get instructionsSaved => 'The policy was saved to:';

  @override
  String get instructionsWhere =>
      'Copy it to the location your browser reads. This needs administrator rights, and the browser must be restarted.';

  @override
  String get instructionsFirefoxPackage =>
      'Firefox from your distribution\'s packages';

  @override
  String get instructionsFirefoxPackageAlt =>
      'If that file does not exist, Firefox reads distribution/policies.json in its installation folder instead. Only one of them is used, never both:';

  @override
  String get instructionsFlatpak =>
      'Firefox Flatpak (system or user installation)';

  @override
  String get instructionsNixos => 'NixOS';

  @override
  String get instructionsNixosHint =>
      '/etc is managed by the system configuration. Keep the file next to configuration.nix. For Firefox:';

  @override
  String get instructionsZen => 'Zen Browser';

  @override
  String get instructionsZenHint =>
      'Read from this location by Zen 1.25 (found in the browser itself; Zen\'s documentation does not mention it):';

  @override
  String get instructionsNixosZen => 'For Zen:';

  @override
  String get instructionsOther => 'Snap and other Firefox-based browsers';

  @override
  String get instructionsOtherHint =>
      'Not verified yet. Firefox-based browsers usually read /etc/<browser name>/policies/policies.json or distribution/policies.json in their installation folder; check the browser\'s documentation.';

  @override
  String get instructionsVerify =>
      'To check, restart the browser and open about:policies. The search engines are listed under Settings > Search.';

  @override
  String get instructionsManaged =>
      'Search engines added by a policy are loaded from the file every time the browser starts: to change them, export again and replace the file; removing them from the file removes them from the browser.';

  @override
  String get importMozilla => 'Import from Firefox or Zen…';

  @override
  String get importPickConfirm => 'Open';

  @override
  String get importFileType => 'Firefox search settings (search.json.mozlz4)';

  @override
  String get importFailedTitle => 'Could not import';

  @override
  String importUnreadable(String details) {
    return 'The file could not be read: $details';
  }

  @override
  String get importTooLarge =>
      'The file is too large to be a Firefox search settings file.';

  @override
  String get importCorrupt =>
      'The file is damaged and could not be decompressed.';

  @override
  String get importNotSearchFile =>
      'This is not a Firefox search settings file. Choose search.json.mozlz4 in a Firefox or Zen profile folder.';

  @override
  String get importNoEngines => 'The file has no search engines.';

  @override
  String get importTitle => 'Import search engines';

  @override
  String importSource(String file) {
    return 'From $file';
  }

  @override
  String importUntestedVersion(String version) {
    return 'This file uses format version $version, which Seaman has not been tested with. Check the search engines before importing them.';
  }

  @override
  String get importNoneImportable =>
      'None of the search engines in this file can be imported.';

  @override
  String get importStatusNew => 'New';

  @override
  String get importStatusIdentical => 'Already in your collection';

  @override
  String importStatusConflict(String name) {
    return 'The alias is used by “$name”';
  }

  @override
  String importStatusReplaces(String name) {
    return 'Replaces “$name”, which uses this alias';
  }

  @override
  String get importProblemDuplicate =>
      'Another selected search engine has the same alias';

  @override
  String get importProblemChanged =>
      'Your collection changed; review this search engine';

  @override
  String get importAddPrefix => 'Add @';

  @override
  String importAddPrefixTooltip(String alias) {
    return 'Change the alias to $alias';
  }

  @override
  String get importEditTooltip => 'Edit before importing';

  @override
  String importSummary(int create, int replace) {
    return '$create new · $replace replaced';
  }

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import ($count)',
      zero: 'Import',
    );
    return '$_temp0';
  }

  @override
  String get importChangedSince =>
      'Your collection changed since this preview was opened. Review the selection and try again.';

  @override
  String importSkippedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count search engines cannot be imported',
      one: '1 search engine cannot be imported',
    );
    return '$_temp0';
  }

  @override
  String get importSkipNotUser =>
      'Built in, or added by a policy or an extension';

  @override
  String get importSkipNoUrl => 'No search address';

  @override
  String get importSkipPost =>
      'Sends searches with POST, which Seaman does not support';

  @override
  String get importDoneTitle => 'Import finished';

  @override
  String importDoneCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count search engines added',
      one: '1 search engine added',
      zero: 'No search engines added',
    );
    return '$_temp0';
  }

  @override
  String importDoneReplaced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count replaced',
      one: '1 replaced',
      zero: 'None replaced',
    );
    return '$_temp0';
  }

  @override
  String importDoneSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skipped',
      one: '1 skipped',
      zero: 'None skipped',
    );
    return '$_temp0';
  }

  @override
  String importDoneRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count could not be imported',
      one: '1 could not be imported',
      zero: 'All could be imported',
    );
    return '$_temp0';
  }

  @override
  String get importBackup => 'Import backup…';

  @override
  String get exportBackup => 'Export backup…';

  @override
  String get backupFileType => 'Seaman backup (JSON)';

  @override
  String get backupExportConfirm => 'Save';

  @override
  String get backupReplaceTitle => 'Replace the existing file?';

  @override
  String backupReplaceMessage(String file, String backup) {
    return '$file already exists and will be replaced. The current version will be kept as $backup.';
  }

  @override
  String get backupReplaceConfirm => 'Replace';

  @override
  String backupSaved(int count, String file) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count search engines saved to $file',
      one: '1 search engine saved to $file',
    );
    return '$_temp0';
  }

  @override
  String get backupFailedTitle => 'Could not save the backup';

  @override
  String backupUnwritable(String details) {
    return 'The file could not be written: $details';
  }

  @override
  String get backupTooLarge => 'The file is too large to be a Seaman backup.';

  @override
  String get backupNotBackup =>
      'This is not a Seaman backup. Choose a file saved with Export backup.';

  @override
  String backupNewerVersion(String version) {
    return 'This backup uses format version $version, from a newer version of Seaman. Update Seaman to import it.';
  }

  @override
  String backupDamaged(String details) {
    return 'The backup is damaged: $details';
  }

  @override
  String get windowMaximize => 'Maximize';

  @override
  String get windowMinimize => 'Minimize';

  @override
  String get windowRestore => 'Restore';
}
