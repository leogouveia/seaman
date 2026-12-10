import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
  ];

  /// Application name.
  ///
  /// In en, this message translates to:
  /// **'Seaman'**
  String get appTitle;

  /// No description provided for @addEngine.
  ///
  /// In en, this message translates to:
  /// **'Add search engine'**
  String get addEngine;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchHint;

  /// No description provided for @sortTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sortTooltip;

  /// No description provided for @sortByName.
  ///
  /// In en, this message translates to:
  /// **'Sort by name'**
  String get sortByName;

  /// No description provided for @sortByAlias.
  ///
  /// In en, this message translates to:
  /// **'Sort by alias'**
  String get sortByAlias;

  /// No description provided for @editAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editAction;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No search engines yet'**
  String get emptyTitle;

  /// No description provided for @emptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a search engine to manage it here.'**
  String get emptyMessage;

  /// No description provided for @noResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching search engines'**
  String get noResultsTitle;

  /// No description provided for @noResultsMessage.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches “{query}”.'**
  String noResultsMessage(String query);

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @loadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your search engines couldn\'t be loaded'**
  String get loadFailedTitle;

  /// No description provided for @storageUnsupportedVersion.
  ///
  /// In en, this message translates to:
  /// **'The data file was saved by a newer version of Seaman.'**
  String get storageUnsupportedVersion;

  /// No description provided for @storageDamaged.
  ///
  /// In en, this message translates to:
  /// **'The data file is damaged and can\'t be read ({detail}).'**
  String storageDamaged(String detail);

  /// No description provided for @storageReadFailed.
  ///
  /// In en, this message translates to:
  /// **'The data file couldn\'t be read: {detail}'**
  String storageReadFailed(String detail);

  /// No description provided for @storageWriteFailed.
  ///
  /// In en, this message translates to:
  /// **'Changes couldn\'t be saved: {detail}'**
  String storageWriteFailed(String detail);

  /// No description provided for @dataFile.
  ///
  /// In en, this message translates to:
  /// **'File: {path}'**
  String dataFile(String path);

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @openFolder.
  ///
  /// In en, this message translates to:
  /// **'Open folder'**
  String get openFolder;

  /// No description provided for @openFolderFailed.
  ///
  /// In en, this message translates to:
  /// **'The folder couldn\'t be opened.'**
  String get openFolderFailed;

  /// No description provided for @moveAside.
  ///
  /// In en, this message translates to:
  /// **'Start with an empty collection'**
  String get moveAside;

  /// No description provided for @moveAsideConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with an empty collection?'**
  String get moveAsideConfirmTitle;

  /// No description provided for @moveAsideConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'The current file will be renamed and kept in the same folder, so it can still be recovered.'**
  String get moveAsideConfirmMessage;

  /// No description provided for @moveAsideConfirm.
  ///
  /// In en, this message translates to:
  /// **'Rename and start empty'**
  String get moveAsideConfirm;

  /// No description provided for @movedAside.
  ///
  /// In en, this message translates to:
  /// **'The previous file was kept as {path}.'**
  String movedAside(String path);

  /// No description provided for @engineCreated.
  ///
  /// In en, this message translates to:
  /// **'“{name}” added'**
  String engineCreated(String name);

  /// No description provided for @engineUpdated.
  ///
  /// In en, this message translates to:
  /// **'“{name}” saved'**
  String engineUpdated(String name);

  /// No description provided for @engineDeleted.
  ///
  /// In en, this message translates to:
  /// **'“{name}” deleted'**
  String engineDeleted(String name);

  /// No description provided for @engineNotFound.
  ///
  /// In en, this message translates to:
  /// **'This search engine no longer exists. The list was refreshed.'**
  String get engineNotFound;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String deleteConfirmTitle(String name);

  /// No description provided for @deleteConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'It will be removed from Seaman. Browsers where it was already added are not changed.'**
  String get deleteConfirmMessage;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @discardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardTitle;

  /// No description provided for @discardMessage.
  ///
  /// In en, this message translates to:
  /// **'Your changes to this search engine will be lost.'**
  String get discardMessage;

  /// No description provided for @formTitleNew.
  ///
  /// In en, this message translates to:
  /// **'New search engine'**
  String get formTitleNew;

  /// No description provided for @formTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit search engine'**
  String get formTitleEdit;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldName;

  /// No description provided for @fieldAlias.
  ///
  /// In en, this message translates to:
  /// **'Alias'**
  String get fieldAlias;

  /// No description provided for @fieldAliasHelper.
  ///
  /// In en, this message translates to:
  /// **'Keyword typed before the search terms, such as @gh.'**
  String get fieldAliasHelper;

  /// No description provided for @fieldUrl.
  ///
  /// In en, this message translates to:
  /// **'Search URL'**
  String get fieldUrl;

  /// No description provided for @fieldUrlHelper.
  ///
  /// In en, this message translates to:
  /// **'Write {placeholder} where the search terms go.'**
  String fieldUrlHelper(String placeholder);

  /// No description provided for @fieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get fieldDescription;

  /// No description provided for @fieldIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon URL (optional)'**
  String get fieldIcon;

  /// No description provided for @fieldIconHelper.
  ///
  /// In en, this message translates to:
  /// **'An http(s) or data: URL. Only data: icons are shown in Seaman; nothing is downloaded.'**
  String get fieldIconHelper;

  /// No description provided for @testTitle.
  ///
  /// In en, this message translates to:
  /// **'Try it'**
  String get testTitle;

  /// No description provided for @testTerms.
  ///
  /// In en, this message translates to:
  /// **'Search terms'**
  String get testTerms;

  /// No description provided for @testOpen.
  ///
  /// In en, this message translates to:
  /// **'Open in browser'**
  String get testOpen;

  /// No description provided for @testOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'The browser couldn\'t be opened.'**
  String get testOpenFailed;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get nameRequired;

  /// No description provided for @aliasRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an alias.'**
  String get aliasRequired;

  /// No description provided for @aliasMissingPrefix.
  ///
  /// In en, this message translates to:
  /// **'The alias must start with @.'**
  String get aliasMissingPrefix;

  /// No description provided for @aliasEmptyAfterPrefix.
  ///
  /// In en, this message translates to:
  /// **'Add a keyword after @.'**
  String get aliasEmptyAfterPrefix;

  /// No description provided for @aliasContainsWhitespace.
  ///
  /// In en, this message translates to:
  /// **'The alias can\'t contain spaces.'**
  String get aliasContainsWhitespace;

  /// No description provided for @aliasDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Another search engine already uses this alias.'**
  String get aliasDuplicate;

  /// No description provided for @urlRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the search URL.'**
  String get urlRequired;

  /// No description provided for @urlContainsWhitespace.
  ///
  /// In en, this message translates to:
  /// **'The URL can\'t contain spaces.'**
  String get urlContainsWhitespace;

  /// No description provided for @urlMissingPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'The URL must contain {placeholder}.'**
  String urlMissingPlaceholder(String placeholder);

  /// No description provided for @urlInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a complete URL, starting with https://.'**
  String get urlInvalid;

  /// No description provided for @urlUnsupportedScheme.
  ///
  /// In en, this message translates to:
  /// **'Only http and https URLs are supported.'**
  String get urlUnsupportedScheme;

  /// No description provided for @urlMissingHost.
  ///
  /// In en, this message translates to:
  /// **'The URL needs a host name, such as example.com.'**
  String get urlMissingHost;

  /// No description provided for @iconInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a complete URL.'**
  String get iconInvalid;

  /// No description provided for @iconUnsupportedScheme.
  ///
  /// In en, this message translates to:
  /// **'Only http, https and data URLs are supported.'**
  String get iconUnsupportedScheme;

  /// No description provided for @mainMenuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Main menu'**
  String get mainMenuTooltip;

  /// No description provided for @exportMozillaPolicy.
  ///
  /// In en, this message translates to:
  /// **'Export Firefox policy…'**
  String get exportMozillaPolicy;

  /// No description provided for @exportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Firefox policy'**
  String get exportTitle;

  /// No description provided for @exportIntro.
  ///
  /// In en, this message translates to:
  /// **'Creates a policies.json file that adds the selected search engines to Firefox. Your browser is not changed: you choose where to save the file and how to install it.'**
  String get exportIntro;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @selectNone.
  ///
  /// In en, this message translates to:
  /// **'Select none'**
  String get selectNone;

  /// No description provided for @exportSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No search engines selected} =1{1 search engine selected} other{{count} search engines selected}}'**
  String exportSelectedCount(int count);

  /// No description provided for @exportDuplicateNames.
  ///
  /// In en, this message translates to:
  /// **'Firefox identifies search engines by name. Rename or deselect the ones that share a name: {names}'**
  String exportDuplicateNames(String names);

  /// No description provided for @exportChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose file…'**
  String get exportChooseFile;

  /// No description provided for @exportConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportConfirmButton;

  /// No description provided for @exportMergeTitle.
  ///
  /// In en, this message translates to:
  /// **'Update the existing policy file?'**
  String get exportMergeTitle;

  /// No description provided for @exportMergeMessage.
  ///
  /// In en, this message translates to:
  /// **'{file} already exists. Seaman will update its search engines and keep everything else.'**
  String exportMergeMessage(String file);

  /// No description provided for @exportMergeSummary.
  ///
  /// In en, this message translates to:
  /// **'Added: {added} · Replaced: {replaced} · Other search engines kept: {keptEngines} · Other policies kept: {keptPolicies}'**
  String exportMergeSummary(
    int added,
    int replaced,
    int keptEngines,
    int keptPolicies,
  );

  /// No description provided for @exportMergeBackup.
  ///
  /// In en, this message translates to:
  /// **'The current version will be kept as {file}.'**
  String exportMergeBackup(String file);

  /// No description provided for @exportMergeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Update file'**
  String get exportMergeConfirm;

  /// No description provided for @exportFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'The policy couldn\'t be exported'**
  String get exportFailedTitle;

  /// No description provided for @policyUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The existing file couldn\'t be read: {detail}'**
  String policyUnreadable(String detail);

  /// No description provided for @policyInvalid.
  ///
  /// In en, this message translates to:
  /// **'The existing file isn\'t a policy file Seaman can update safely ({detail}). Choose another file name or location.'**
  String policyInvalid(String detail);

  /// No description provided for @policyUnwritable.
  ///
  /// In en, this message translates to:
  /// **'The file couldn\'t be saved: {detail}. If you chose a system folder, save it somewhere in your home folder and copy it with administrator rights.'**
  String policyUnwritable(String detail);

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @instructionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Install the policy'**
  String get instructionsTitle;

  /// No description provided for @instructionsSaved.
  ///
  /// In en, this message translates to:
  /// **'The policy was saved to:'**
  String get instructionsSaved;

  /// No description provided for @instructionsWhere.
  ///
  /// In en, this message translates to:
  /// **'Copy it to the location your browser reads. This needs administrator rights, and the browser must be restarted.'**
  String get instructionsWhere;

  /// No description provided for @instructionsFirefoxPackage.
  ///
  /// In en, this message translates to:
  /// **'Firefox from your distribution\'s packages'**
  String get instructionsFirefoxPackage;

  /// No description provided for @instructionsFirefoxPackageAlt.
  ///
  /// In en, this message translates to:
  /// **'If that file does not exist, Firefox reads distribution/policies.json in its installation folder instead. Only one of them is used, never both:'**
  String get instructionsFirefoxPackageAlt;

  /// No description provided for @instructionsFlatpak.
  ///
  /// In en, this message translates to:
  /// **'Firefox Flatpak (system or user installation)'**
  String get instructionsFlatpak;

  /// No description provided for @instructionsNixos.
  ///
  /// In en, this message translates to:
  /// **'NixOS'**
  String get instructionsNixos;

  /// No description provided for @instructionsNixosHint.
  ///
  /// In en, this message translates to:
  /// **'/etc is managed by the system configuration. Keep the file next to configuration.nix. For Firefox:'**
  String get instructionsNixosHint;

  /// No description provided for @instructionsZen.
  ///
  /// In en, this message translates to:
  /// **'Zen Browser'**
  String get instructionsZen;

  /// No description provided for @instructionsZenHint.
  ///
  /// In en, this message translates to:
  /// **'Read from this location by Zen 1.25 (found in the browser itself; Zen\'s documentation does not mention it):'**
  String get instructionsZenHint;

  /// No description provided for @instructionsNixosZen.
  ///
  /// In en, this message translates to:
  /// **'For Zen:'**
  String get instructionsNixosZen;

  /// No description provided for @instructionsOther.
  ///
  /// In en, this message translates to:
  /// **'Snap and other Firefox-based browsers'**
  String get instructionsOther;

  /// No description provided for @instructionsOtherHint.
  ///
  /// In en, this message translates to:
  /// **'Not verified yet. Firefox-based browsers usually read /etc/<browser name>/policies/policies.json or distribution/policies.json in their installation folder; check the browser\'s documentation.'**
  String get instructionsOtherHint;

  /// No description provided for @instructionsVerify.
  ///
  /// In en, this message translates to:
  /// **'To check, restart the browser and open about:policies. The search engines are listed under Settings > Search.'**
  String get instructionsVerify;

  /// No description provided for @instructionsManaged.
  ///
  /// In en, this message translates to:
  /// **'Search engines added by a policy are loaded from the file every time the browser starts: to change them, export again and replace the file; removing them from the file removes them from the browser.'**
  String get instructionsManaged;

  /// No description provided for @importMozilla.
  ///
  /// In en, this message translates to:
  /// **'Import from Firefox or Zen…'**
  String get importMozilla;

  /// No description provided for @importPickConfirm.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get importPickConfirm;

  /// No description provided for @importFileType.
  ///
  /// In en, this message translates to:
  /// **'Firefox search settings (search.json.mozlz4)'**
  String get importFileType;

  /// No description provided for @importFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not import'**
  String get importFailedTitle;

  /// No description provided for @importUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The file could not be read: {details}'**
  String importUnreadable(String details);

  /// No description provided for @importTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is too large to be a Firefox search settings file.'**
  String get importTooLarge;

  /// No description provided for @importCorrupt.
  ///
  /// In en, this message translates to:
  /// **'The file is damaged and could not be decompressed.'**
  String get importCorrupt;

  /// No description provided for @importNotSearchFile.
  ///
  /// In en, this message translates to:
  /// **'This is not a Firefox search settings file. Choose search.json.mozlz4 in a Firefox or Zen profile folder.'**
  String get importNotSearchFile;

  /// No description provided for @importNoEngines.
  ///
  /// In en, this message translates to:
  /// **'The file has no search engines.'**
  String get importNoEngines;

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Import search engines'**
  String get importTitle;

  /// No description provided for @importSource.
  ///
  /// In en, this message translates to:
  /// **'From {file}'**
  String importSource(String file);

  /// No description provided for @importUntestedVersion.
  ///
  /// In en, this message translates to:
  /// **'This file uses format version {version}, which Seaman has not been tested with. Check the search engines before importing them.'**
  String importUntestedVersion(String version);

  /// No description provided for @importNoneImportable.
  ///
  /// In en, this message translates to:
  /// **'None of the search engines in this file can be imported.'**
  String get importNoneImportable;

  /// No description provided for @importStatusNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get importStatusNew;

  /// No description provided for @importStatusIdentical.
  ///
  /// In en, this message translates to:
  /// **'Already in your collection'**
  String get importStatusIdentical;

  /// No description provided for @importStatusConflict.
  ///
  /// In en, this message translates to:
  /// **'The alias is used by “{name}”'**
  String importStatusConflict(String name);

  /// No description provided for @importStatusReplaces.
  ///
  /// In en, this message translates to:
  /// **'Replaces “{name}”, which uses this alias'**
  String importStatusReplaces(String name);

  /// No description provided for @importProblemDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Another selected search engine has the same alias'**
  String get importProblemDuplicate;

  /// No description provided for @importProblemChanged.
  ///
  /// In en, this message translates to:
  /// **'Your collection changed; review this search engine'**
  String get importProblemChanged;

  /// No description provided for @importAddPrefix.
  ///
  /// In en, this message translates to:
  /// **'Add @'**
  String get importAddPrefix;

  /// No description provided for @importAddPrefixTooltip.
  ///
  /// In en, this message translates to:
  /// **'Change the alias to {alias}'**
  String importAddPrefixTooltip(String alias);

  /// No description provided for @importEditTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit before importing'**
  String get importEditTooltip;

  /// No description provided for @importSummary.
  ///
  /// In en, this message translates to:
  /// **'{create} new · {replace} replaced'**
  String importSummary(int create, int replace);

  /// No description provided for @importButton.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Import} other{Import ({count})}}'**
  String importButton(int count);

  /// No description provided for @importChangedSince.
  ///
  /// In en, this message translates to:
  /// **'Your collection changed since this preview was opened. Review the selection and try again.'**
  String get importChangedSince;

  /// No description provided for @importSkippedTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 search engine cannot be imported} other{{count} search engines cannot be imported}}'**
  String importSkippedTitle(int count);

  /// No description provided for @importSkipNotUser.
  ///
  /// In en, this message translates to:
  /// **'Built in, or added by a policy or an extension'**
  String get importSkipNotUser;

  /// No description provided for @importSkipNoUrl.
  ///
  /// In en, this message translates to:
  /// **'No search address'**
  String get importSkipNoUrl;

  /// No description provided for @importSkipPost.
  ///
  /// In en, this message translates to:
  /// **'Sends searches with POST, which Seaman does not support'**
  String get importSkipPost;

  /// No description provided for @importDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Import finished'**
  String get importDoneTitle;

  /// No description provided for @importDoneCreated.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No search engines added} =1{1 search engine added} other{{count} search engines added}}'**
  String importDoneCreated(int count);

  /// No description provided for @importDoneReplaced.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None replaced} =1{1 replaced} other{{count} replaced}}'**
  String importDoneReplaced(int count);

  /// No description provided for @importDoneSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None skipped} =1{1 skipped} other{{count} skipped}}'**
  String importDoneSkipped(int count);

  /// No description provided for @importDoneRejected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{All could be imported} =1{1 could not be imported} other{{count} could not be imported}}'**
  String importDoneRejected(int count);

  /// No description provided for @importBackup.
  ///
  /// In en, this message translates to:
  /// **'Import backup…'**
  String get importBackup;

  /// No description provided for @exportBackup.
  ///
  /// In en, this message translates to:
  /// **'Export backup…'**
  String get exportBackup;

  /// No description provided for @backupFileType.
  ///
  /// In en, this message translates to:
  /// **'Seaman backup (JSON)'**
  String get backupFileType;

  /// No description provided for @backupExportConfirm.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get backupExportConfirm;

  /// No description provided for @backupReplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace the existing file?'**
  String get backupReplaceTitle;

  /// No description provided for @backupReplaceMessage.
  ///
  /// In en, this message translates to:
  /// **'{file} already exists and will be replaced. The current version will be kept as {backup}.'**
  String backupReplaceMessage(String file, String backup);

  /// No description provided for @backupReplaceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get backupReplaceConfirm;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 search engine saved to {file}} other{{count} search engines saved to {file}}}'**
  String backupSaved(int count, String file);

  /// No description provided for @backupFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not save the backup'**
  String get backupFailedTitle;

  /// No description provided for @backupUnwritable.
  ///
  /// In en, this message translates to:
  /// **'The file could not be written: {details}'**
  String backupUnwritable(String details);

  /// No description provided for @backupTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is too large to be a Seaman backup.'**
  String get backupTooLarge;

  /// No description provided for @backupNotBackup.
  ///
  /// In en, this message translates to:
  /// **'This is not a Seaman backup. Choose a file saved with Export backup.'**
  String get backupNotBackup;

  /// No description provided for @backupNewerVersion.
  ///
  /// In en, this message translates to:
  /// **'This backup uses format version {version}, from a newer version of Seaman. Update Seaman to import it.'**
  String backupNewerVersion(String version);

  /// No description provided for @backupDamaged.
  ///
  /// In en, this message translates to:
  /// **'The backup is damaged: {details}'**
  String backupDamaged(String details);

  /// No description provided for @windowMaximize.
  ///
  /// In en, this message translates to:
  /// **'Maximize'**
  String get windowMaximize;

  /// No description provided for @windowMinimize.
  ///
  /// In en, this message translates to:
  /// **'Minimize'**
  String get windowMinimize;

  /// No description provided for @windowRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get windowRestore;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
