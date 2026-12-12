import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('zh'),
  ];

  /// No description provided for @deviceInfo.
  ///
  /// In en, this message translates to:
  /// **'Device Info'**
  String get deviceInfo;

  /// No description provided for @panicStop.
  ///
  /// In en, this message translates to:
  /// **'Panic Stop'**
  String get panicStop;

  /// No description provided for @logs.
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get logs;

  /// No description provided for @device.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get device;

  /// No description provided for @recentPayloads.
  ///
  /// In en, this message translates to:
  /// **'Recent Payloads'**
  String get recentPayloads;

  /// No description provided for @newItem.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newItem;

  /// No description provided for @viewAllPayloads.
  ///
  /// In en, this message translates to:
  /// **'View all payloads'**
  String get viewAllPayloads;

  /// No description provided for @quickAccess.
  ///
  /// In en, this message translates to:
  /// **'Quick Access'**
  String get quickAccess;

  /// No description provided for @execute.
  ///
  /// In en, this message translates to:
  /// **'Execute'**
  String get execute;

  /// No description provided for @payloadManager.
  ///
  /// In en, this message translates to:
  /// **'Payload Manager'**
  String get payloadManager;

  /// No description provided for @createEditImportExport.
  ///
  /// In en, this message translates to:
  /// **'Create, edit, import, export'**
  String get createEditImportExport;

  /// No description provided for @scheduler.
  ///
  /// In en, this message translates to:
  /// **'Scheduler'**
  String get scheduler;

  /// No description provided for @timeWindowsTriggers.
  ///
  /// In en, this message translates to:
  /// **'Time windows & triggers'**
  String get timeWindowsTriggers;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @themeLoggingHidConfig.
  ///
  /// In en, this message translates to:
  /// **'Theme, logging, HID config'**
  String get themeLoggingHidConfig;

  /// No description provided for @executionHistory.
  ///
  /// In en, this message translates to:
  /// **'Execution history'**
  String get executionHistory;

  /// No description provided for @diagnosticsCompatibility.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics & compatibility'**
  String get diagnosticsCompatibility;

  /// No description provided for @emergencyStopAndTeardown.
  ///
  /// In en, this message translates to:
  /// **'Emergency stop and gadget teardown'**
  String get emergencyStopAndTeardown;

  /// No description provided for @disarm.
  ///
  /// In en, this message translates to:
  /// **'Disarm'**
  String get disarm;

  /// No description provided for @armSession.
  ///
  /// In en, this message translates to:
  /// **'Arm Session'**
  String get armSession;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @createPayload.
  ///
  /// In en, this message translates to:
  /// **'Create Payload'**
  String get createPayload;

  /// No description provided for @importFromGithubStore.
  ///
  /// In en, this message translates to:
  /// **'Import from GitHub Store'**
  String get importFromGithubStore;

  /// No description provided for @payloads.
  ///
  /// In en, this message translates to:
  /// **'Payloads'**
  String get payloads;

  /// No description provided for @schedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get schedule;

  /// No description provided for @advancedSettings.
  ///
  /// In en, this message translates to:
  /// **'Advanced settings'**
  String get advancedSettings;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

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

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @run.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get run;

  /// No description provided for @importAction.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importAction;

  /// No description provided for @exportAction.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportAction;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear Filters'**
  String get clearFilters;

  /// No description provided for @newPayload.
  ///
  /// In en, this message translates to:
  /// **'New Payload'**
  String get newPayload;

  /// No description provided for @newSchedule.
  ///
  /// In en, this message translates to:
  /// **'New Schedule'**
  String get newSchedule;

  /// No description provided for @createSchedule.
  ///
  /// In en, this message translates to:
  /// **'Create schedule'**
  String get createSchedule;

  /// No description provided for @createPayloadFirst.
  ///
  /// In en, this message translates to:
  /// **'Create a payload first, then create a schedule.'**
  String get createPayloadFirst;

  /// No description provided for @noPayloadsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No payloads available'**
  String get noPayloadsAvailable;

  /// No description provided for @createOrImportPayload.
  ///
  /// In en, this message translates to:
  /// **'Create or import a payload first.'**
  String get createOrImportPayload;

  /// No description provided for @noSchedulesConfigured.
  ///
  /// In en, this message translates to:
  /// **'No schedules configured'**
  String get noSchedulesConfigured;

  /// No description provided for @createScheduleAutomatically.
  ///
  /// In en, this message translates to:
  /// **'Create a schedule to automatically run a payload on a timer or trigger.'**
  String get createScheduleAutomatically;

  /// No description provided for @settingsReset.
  ///
  /// In en, this message translates to:
  /// **'Settings reset to defaults'**
  String get settingsReset;

  /// No description provided for @noBrowser.
  ///
  /// In en, this message translates to:
  /// **'No browser available'**
  String get noBrowser;

  /// No description provided for @resetAllSettings.
  ///
  /// In en, this message translates to:
  /// **'Reset all settings'**
  String get resetAllSettings;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @customizeVisualExperience.
  ///
  /// In en, this message translates to:
  /// **'Customize your visual experience'**
  String get customizeVisualExperience;

  /// No description provided for @execution.
  ///
  /// In en, this message translates to:
  /// **'Execution'**
  String get execution;

  /// No description provided for @controlPayloadBehavior.
  ///
  /// In en, this message translates to:
  /// **'Control payload behavior and timing'**
  String get controlPayloadBehavior;

  /// No description provided for @enableLogging.
  ///
  /// In en, this message translates to:
  /// **'Enable logging'**
  String get enableLogging;

  /// No description provided for @recordExecutionEvents.
  ///
  /// In en, this message translates to:
  /// **'Record execution events and outcomes'**
  String get recordExecutionEvents;

  /// No description provided for @randomizeTiming.
  ///
  /// In en, this message translates to:
  /// **'Randomize timing'**
  String get randomizeTiming;

  /// No description provided for @randomizeTimingDescription.
  ///
  /// In en, this message translates to:
  /// **'Adds small jitter to mimic real typing'**
  String get randomizeTimingDescription;

  /// No description provided for @keepScreenOn.
  ///
  /// In en, this message translates to:
  /// **'Keep screen on'**
  String get keepScreenOn;

  /// No description provided for @preventsSleeping.
  ///
  /// In en, this message translates to:
  /// **'Prevents screen from sleeping during execution'**
  String get preventsSleeping;

  /// No description provided for @payloadsStore.
  ///
  /// In en, this message translates to:
  /// **'Payloads Store'**
  String get payloadsStore;

  /// No description provided for @browseGithubRepos.
  ///
  /// In en, this message translates to:
  /// **'Browse GitHub repositories and import payloads'**
  String get browseGithubRepos;

  /// No description provided for @advanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get advanced;

  /// No description provided for @usbGadgetPresetsHotkeys.
  ///
  /// In en, this message translates to:
  /// **'USB gadget, presets, and hotkeys'**
  String get usbGadgetPresetsHotkeys;

  /// No description provided for @hidControl.
  ///
  /// In en, this message translates to:
  /// **'HID Control'**
  String get hidControl;

  /// No description provided for @usbGadgetSessionStatus.
  ///
  /// In en, this message translates to:
  /// **'USB gadget session status'**
  String get usbGadgetSessionStatus;

  /// No description provided for @rootAvailable.
  ///
  /// In en, this message translates to:
  /// **'Root available'**
  String get rootAvailable;

  /// No description provided for @hidSupported.
  ///
  /// In en, this message translates to:
  /// **'HID supported'**
  String get hidSupported;

  /// No description provided for @hidSession.
  ///
  /// In en, this message translates to:
  /// **'HID session'**
  String get hidSession;

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// No description provided for @unavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get unavailable;

  /// No description provided for @supported.
  ///
  /// In en, this message translates to:
  /// **'Supported'**
  String get supported;

  /// No description provided for @unsupported.
  ///
  /// In en, this message translates to:
  /// **'Unsupported'**
  String get unsupported;

  /// No description provided for @armed.
  ///
  /// In en, this message translates to:
  /// **'Armed'**
  String get armed;

  /// No description provided for @disarmed.
  ///
  /// In en, this message translates to:
  /// **'Disarmed'**
  String get disarmed;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Licenses'**
  String get licenses;

  /// No description provided for @openSourceLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open source licenses'**
  String get openSourceLicenses;

  /// No description provided for @repository.
  ///
  /// In en, this message translates to:
  /// **'Repository'**
  String get repository;

  /// No description provided for @reportIssue.
  ///
  /// In en, this message translates to:
  /// **'Report an issue'**
  String get reportIssue;

  /// No description provided for @donate.
  ///
  /// In en, this message translates to:
  /// **'Donate'**
  String get donate;

  /// No description provided for @starRepo.
  ///
  /// In en, this message translates to:
  /// **'Star Repo'**
  String get starRepo;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @failedToLoad.
  ///
  /// In en, this message translates to:
  /// **'Failed to load'**
  String get failedToLoad;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get systemDefault;

  /// No description provided for @simplifiedChinese.
  ///
  /// In en, this message translates to:
  /// **'简体中文'**
  String get simplifiedChinese;

  /// No description provided for @englishLanguage.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get englishLanguage;

  /// No description provided for @recentPayloadsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent payloads'**
  String get recentPayloadsTitle;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @failedToLoadPayloads.
  ///
  /// In en, this message translates to:
  /// **'Failed to load payloads: {error}'**
  String failedToLoadPayloads(String error);

  /// No description provided for @recheckDevice.
  ///
  /// In en, this message translates to:
  /// **'Recheck device'**
  String get recheckDevice;

  /// No description provided for @retryRestoration.
  ///
  /// In en, this message translates to:
  /// **'Retry restoration'**
  String get retryRestoration;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @browseStore.
  ///
  /// In en, this message translates to:
  /// **'Browse store'**
  String get browseStore;

  /// No description provided for @refreshDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Refresh diagnostics'**
  String get refreshDiagnostics;

  /// No description provided for @usbReadiness.
  ///
  /// In en, this message translates to:
  /// **'USB readiness'**
  String get usbReadiness;

  /// No description provided for @rootAccess.
  ///
  /// In en, this message translates to:
  /// **'Root access'**
  String get rootAccess;

  /// No description provided for @usbGadgetSupport.
  ///
  /// In en, this message translates to:
  /// **'USB gadget support'**
  String get usbGadgetSupport;

  /// No description provided for @consoleLiveEvents.
  ///
  /// In en, this message translates to:
  /// **'Console and live events'**
  String get consoleLiveEvents;

  /// No description provided for @recordThisRun.
  ///
  /// In en, this message translates to:
  /// **'Record this run'**
  String get recordThisRun;

  /// No description provided for @scriptPauses.
  ///
  /// In en, this message translates to:
  /// **'Script pauses'**
  String get scriptPauses;

  /// No description provided for @sendCommand.
  ///
  /// In en, this message translates to:
  /// **'Send command'**
  String get sendCommand;

  /// No description provided for @presetSaved.
  ///
  /// In en, this message translates to:
  /// **'Preset saved'**
  String get presetSaved;

  /// No description provided for @noEventsYet.
  ///
  /// In en, this message translates to:
  /// **'No events yet'**
  String get noEventsYet;

  /// No description provided for @executionHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Execution History'**
  String get executionHistoryTitle;

  /// No description provided for @noExecutionHistory.
  ///
  /// In en, this message translates to:
  /// **'No execution history'**
  String get noExecutionHistory;

  /// No description provided for @runDetails.
  ///
  /// In en, this message translates to:
  /// **'Run details'**
  String get runDetails;

  /// No description provided for @shareThisRun.
  ///
  /// In en, this message translates to:
  /// **'Share this run'**
  String get shareThisRun;

  /// No description provided for @logEntry.
  ///
  /// In en, this message translates to:
  /// **'Log entry'**
  String get logEntry;

  /// No description provided for @noMetadata.
  ///
  /// In en, this message translates to:
  /// **'No metadata'**
  String get noMetadata;

  /// No description provided for @clearLogs.
  ///
  /// In en, this message translates to:
  /// **'Clear logs'**
  String get clearLogs;

  /// No description provided for @allLevels.
  ///
  /// In en, this message translates to:
  /// **'All levels'**
  String get allLevels;

  /// No description provided for @draftWithAi.
  ///
  /// In en, this message translates to:
  /// **'Draft with AI'**
  String get draftWithAi;

  /// No description provided for @reviewDraft.
  ///
  /// In en, this message translates to:
  /// **'Review draft'**
  String get reviewDraft;

  /// No description provided for @request.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get request;

  /// No description provided for @describeScript.
  ///
  /// In en, this message translates to:
  /// **'Describe what the script should do'**
  String get describeScript;

  /// No description provided for @draftingOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Drafting on this device…'**
  String get draftingOnDevice;

  /// No description provided for @editRequest.
  ///
  /// In en, this message translates to:
  /// **'Edit request'**
  String get editRequest;

  /// No description provided for @replaceScriptOnly.
  ///
  /// In en, this message translates to:
  /// **'Replace script only'**
  String get replaceScriptOnly;

  /// No description provided for @tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tags;

  /// No description provided for @discardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardChanges;

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// No description provided for @payloadActions.
  ///
  /// In en, this message translates to:
  /// **'Payload actions'**
  String get payloadActions;

  /// No description provided for @builtInReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Built-in script · Read only'**
  String get builtInReadOnly;

  /// No description provided for @syntax.
  ///
  /// In en, this message translates to:
  /// **'Syntax'**
  String get syntax;

  /// No description provided for @setUpAiDrafting.
  ///
  /// In en, this message translates to:
  /// **'Set up AI drafting'**
  String get setUpAiDrafting;

  /// No description provided for @noParameters.
  ///
  /// In en, this message translates to:
  /// **'No parameters'**
  String get noParameters;

  /// No description provided for @internalVariables.
  ///
  /// In en, this message translates to:
  /// **'Internal variables'**
  String get internalVariables;

  /// No description provided for @validationResults.
  ///
  /// In en, this message translates to:
  /// **'Validation results'**
  String get validationResults;

  /// No description provided for @selectMultiple.
  ///
  /// In en, this message translates to:
  /// **'Select multiple'**
  String get selectMultiple;

  /// No description provided for @manageSources.
  ///
  /// In en, this message translates to:
  /// **'Manage Sources'**
  String get manageSources;

  /// No description provided for @importFromClipboard.
  ///
  /// In en, this message translates to:
  /// **'Import from clipboard'**
  String get importFromClipboard;

  /// No description provided for @exportAll.
  ///
  /// In en, this message translates to:
  /// **'Export all'**
  String get exportAll;

  /// No description provided for @deleteSelected.
  ///
  /// In en, this message translates to:
  /// **'Delete selected'**
  String get deleteSelected;

  /// No description provided for @collapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get collapse;

  /// No description provided for @expandPreview.
  ///
  /// In en, this message translates to:
  /// **'Expand preview'**
  String get expandPreview;

  /// No description provided for @emptyScript.
  ///
  /// In en, this message translates to:
  /// **'Empty script'**
  String get emptyScript;

  /// No description provided for @choosePayload.
  ///
  /// In en, this message translates to:
  /// **'Choose a payload'**
  String get choosePayload;

  /// No description provided for @searchPayloads.
  ///
  /// In en, this message translates to:
  /// **'Search payloads'**
  String get searchPayloads;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @noMatchingPayloads.
  ///
  /// In en, this message translates to:
  /// **'No matching payloads'**
  String get noMatchingPayloads;

  /// No description provided for @detectingHostOs.
  ///
  /// In en, this message translates to:
  /// **'Detecting host OS…'**
  String get detectingHostOs;

  /// No description provided for @detectionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Detection unavailable'**
  String get detectionUnavailable;

  /// No description provided for @commandCopied.
  ///
  /// In en, this message translates to:
  /// **'Command copied to clipboard'**
  String get commandCopied;

  /// No description provided for @requirements.
  ///
  /// In en, this message translates to:
  /// **'Requirements'**
  String get requirements;

  /// No description provided for @storageLoot.
  ///
  /// In en, this message translates to:
  /// **'Storage & loot'**
  String get storageLoot;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @couldNotReadStorage.
  ///
  /// In en, this message translates to:
  /// **'Could not read storage'**
  String get couldNotReadStorage;

  /// No description provided for @formatStorageImage.
  ///
  /// In en, this message translates to:
  /// **'Format storage image?'**
  String get formatStorageImage;

  /// No description provided for @createStorageImage.
  ///
  /// In en, this message translates to:
  /// **'Create storage image?'**
  String get createStorageImage;

  /// No description provided for @clearLoot.
  ///
  /// In en, this message translates to:
  /// **'Clear loot?'**
  String get clearLoot;

  /// No description provided for @usbStorageImage.
  ///
  /// In en, this message translates to:
  /// **'USB storage image'**
  String get usbStorageImage;

  /// No description provided for @cannotReadImage.
  ///
  /// In en, this message translates to:
  /// **'Can\'t read this image.'**
  String get cannotReadImage;

  /// No description provided for @formatImage.
  ///
  /// In en, this message translates to:
  /// **'Format image'**
  String get formatImage;

  /// No description provided for @createImage.
  ///
  /// In en, this message translates to:
  /// **'Create image'**
  String get createImage;

  /// No description provided for @noImageYet.
  ///
  /// In en, this message translates to:
  /// **'No image yet.'**
  String get noImageYet;

  /// No description provided for @folder.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get folder;

  /// No description provided for @shareFile.
  ///
  /// In en, this message translates to:
  /// **'Share file'**
  String get shareFile;

  /// No description provided for @loot.
  ///
  /// In en, this message translates to:
  /// **'Loot'**
  String get loot;

  /// No description provided for @noLootYet.
  ///
  /// In en, this message translates to:
  /// **'No loot yet'**
  String get noLootYet;

  /// No description provided for @lootEmpty.
  ///
  /// In en, this message translates to:
  /// **'loot.bin is empty.'**
  String get lootEmpty;

  /// No description provided for @couldNotPreviewLoot.
  ///
  /// In en, this message translates to:
  /// **'Could not read a preview of loot.bin.'**
  String get couldNotPreviewLoot;

  /// No description provided for @hex.
  ///
  /// In en, this message translates to:
  /// **'Hex'**
  String get hex;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @payloadsNav.
  ///
  /// In en, this message translates to:
  /// **'Payloads'**
  String get payloadsNav;

  /// No description provided for @scheduleNav.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get scheduleNav;

  /// No description provided for @settingsNav.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsNav;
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
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
