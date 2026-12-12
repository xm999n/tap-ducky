// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get deviceInfo => 'Device Info';

  @override
  String get panicStop => 'Panic Stop';

  @override
  String get logs => 'Logs';

  @override
  String get device => 'Device';

  @override
  String get recentPayloads => 'Recent Payloads';

  @override
  String get newItem => 'New';

  @override
  String get viewAllPayloads => 'View all payloads';

  @override
  String get quickAccess => 'Quick Access';

  @override
  String get execute => 'Execute';

  @override
  String get payloadManager => 'Payload Manager';

  @override
  String get createEditImportExport => 'Create, edit, import, export';

  @override
  String get scheduler => 'Scheduler';

  @override
  String get timeWindowsTriggers => 'Time windows & triggers';

  @override
  String get settings => 'Settings';

  @override
  String get themeLoggingHidConfig => 'Theme, logging, HID config';

  @override
  String get executionHistory => 'Execution history';

  @override
  String get diagnosticsCompatibility => 'Diagnostics & compatibility';

  @override
  String get emergencyStopAndTeardown => 'Emergency stop and gadget teardown';

  @override
  String get disarm => 'Disarm';

  @override
  String get armSession => 'Arm Session';

  @override
  String get stop => 'Stop';

  @override
  String get createPayload => 'Create Payload';

  @override
  String get importFromGithubStore => 'Import from GitHub Store';

  @override
  String get payloads => 'Payloads';

  @override
  String get schedule => 'Schedule';

  @override
  String get advancedSettings => 'Advanced settings';

  @override
  String get about => 'About';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get close => 'Close';

  @override
  String get run => 'Run';

  @override
  String get importAction => 'Import';

  @override
  String get exportAction => 'Export';

  @override
  String get search => 'Search';

  @override
  String get all => 'All';

  @override
  String get clearFilters => 'Clear Filters';

  @override
  String get newPayload => 'New Payload';

  @override
  String get newSchedule => 'New Schedule';

  @override
  String get createSchedule => 'Create schedule';

  @override
  String get createPayloadFirst =>
      'Create a payload first, then create a schedule.';

  @override
  String get noPayloadsAvailable => 'No payloads available';

  @override
  String get createOrImportPayload => 'Create or import a payload first.';

  @override
  String get noSchedulesConfigured => 'No schedules configured';

  @override
  String get createScheduleAutomatically =>
      'Create a schedule to automatically run a payload on a timer or trigger.';

  @override
  String get settingsReset => 'Settings reset to defaults';

  @override
  String get noBrowser => 'No browser available';

  @override
  String get resetAllSettings => 'Reset all settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get customizeVisualExperience => 'Customize your visual experience';

  @override
  String get execution => 'Execution';

  @override
  String get controlPayloadBehavior => 'Control payload behavior and timing';

  @override
  String get enableLogging => 'Enable logging';

  @override
  String get recordExecutionEvents => 'Record execution events and outcomes';

  @override
  String get randomizeTiming => 'Randomize timing';

  @override
  String get randomizeTimingDescription =>
      'Adds small jitter to mimic real typing';

  @override
  String get keepScreenOn => 'Keep screen on';

  @override
  String get preventsSleeping =>
      'Prevents screen from sleeping during execution';

  @override
  String get payloadsStore => 'Payloads Store';

  @override
  String get browseGithubRepos =>
      'Browse GitHub repositories and import payloads';

  @override
  String get advanced => 'Advanced';

  @override
  String get usbGadgetPresetsHotkeys => 'USB gadget, presets, and hotkeys';

  @override
  String get hidControl => 'HID Control';

  @override
  String get usbGadgetSessionStatus => 'USB gadget session status';

  @override
  String get rootAvailable => 'Root available';

  @override
  String get hidSupported => 'HID supported';

  @override
  String get hidSession => 'HID session';

  @override
  String get available => 'Available';

  @override
  String get unavailable => 'Unavailable';

  @override
  String get supported => 'Supported';

  @override
  String get unsupported => 'Unsupported';

  @override
  String get armed => 'Armed';

  @override
  String get disarmed => 'Disarmed';

  @override
  String get licenses => 'Licenses';

  @override
  String get openSourceLicenses => 'Open source licenses';

  @override
  String get repository => 'Repository';

  @override
  String get reportIssue => 'Report an issue';

  @override
  String get donate => 'Donate';

  @override
  String get starRepo => 'Star Repo';

  @override
  String get copy => 'Copy';

  @override
  String get failedToLoad => 'Failed to load';

  @override
  String get language => 'Language';

  @override
  String get systemDefault => 'System default';

  @override
  String get simplifiedChinese => '简体中文';

  @override
  String get englishLanguage => 'English';

  @override
  String get recentPayloadsTitle => 'Recent payloads';

  @override
  String get viewAll => 'View all';

  @override
  String failedToLoadPayloads(String error) {
    return 'Failed to load payloads: $error';
  }

  @override
  String get recheckDevice => 'Recheck device';

  @override
  String get retryRestoration => 'Retry restoration';

  @override
  String get details => 'Details';

  @override
  String get browseStore => 'Browse store';

  @override
  String get refreshDiagnostics => 'Refresh diagnostics';

  @override
  String get usbReadiness => 'USB readiness';

  @override
  String get rootAccess => 'Root access';

  @override
  String get usbGadgetSupport => 'USB gadget support';

  @override
  String get consoleLiveEvents => 'Console and live events';

  @override
  String get recordThisRun => 'Record this run';

  @override
  String get scriptPauses => 'Script pauses';

  @override
  String get sendCommand => 'Send command';

  @override
  String get presetSaved => 'Preset saved';

  @override
  String get noEventsYet => 'No events yet';

  @override
  String get executionHistoryTitle => 'Execution History';

  @override
  String get noExecutionHistory => 'No execution history';

  @override
  String get runDetails => 'Run details';

  @override
  String get shareThisRun => 'Share this run';

  @override
  String get logEntry => 'Log entry';

  @override
  String get noMetadata => 'No metadata';

  @override
  String get clearLogs => 'Clear logs';

  @override
  String get allLevels => 'All levels';

  @override
  String get draftWithAi => 'Draft with AI';

  @override
  String get reviewDraft => 'Review draft';

  @override
  String get request => 'Request';

  @override
  String get describeScript => 'Describe what the script should do';

  @override
  String get draftingOnDevice => 'Drafting on this device…';

  @override
  String get editRequest => 'Edit request';

  @override
  String get replaceScriptOnly => 'Replace script only';

  @override
  String get tags => 'Tags';

  @override
  String get discardChanges => 'Discard changes?';

  @override
  String get duplicate => 'Duplicate';

  @override
  String get payloadActions => 'Payload actions';

  @override
  String get builtInReadOnly => 'Built-in script · Read only';

  @override
  String get syntax => 'Syntax';

  @override
  String get setUpAiDrafting => 'Set up AI drafting';

  @override
  String get noParameters => 'No parameters';

  @override
  String get internalVariables => 'Internal variables';

  @override
  String get validationResults => 'Validation results';

  @override
  String get selectMultiple => 'Select multiple';

  @override
  String get manageSources => 'Manage Sources';

  @override
  String get importFromClipboard => 'Import from clipboard';

  @override
  String get exportAll => 'Export all';

  @override
  String get deleteSelected => 'Delete selected';

  @override
  String get collapse => 'Collapse';

  @override
  String get expandPreview => 'Expand preview';

  @override
  String get emptyScript => 'Empty script';

  @override
  String get choosePayload => 'Choose a payload';

  @override
  String get searchPayloads => 'Search payloads';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get noMatchingPayloads => 'No matching payloads';

  @override
  String get detectingHostOs => 'Detecting host OS…';

  @override
  String get detectionUnavailable => 'Detection unavailable';

  @override
  String get commandCopied => 'Command copied to clipboard';

  @override
  String get requirements => 'Requirements';

  @override
  String get storageLoot => 'Storage & loot';

  @override
  String get refresh => 'Refresh';

  @override
  String get couldNotReadStorage => 'Could not read storage';

  @override
  String get formatStorageImage => 'Format storage image?';

  @override
  String get createStorageImage => 'Create storage image?';

  @override
  String get clearLoot => 'Clear loot?';

  @override
  String get usbStorageImage => 'USB storage image';

  @override
  String get cannotReadImage => 'Can\'t read this image.';

  @override
  String get formatImage => 'Format image';

  @override
  String get createImage => 'Create image';

  @override
  String get noImageYet => 'No image yet.';

  @override
  String get folder => 'Folder';

  @override
  String get shareFile => 'Share file';

  @override
  String get loot => 'Loot';

  @override
  String get noLootYet => 'No loot yet';

  @override
  String get lootEmpty => 'loot.bin is empty.';

  @override
  String get couldNotPreviewLoot => 'Could not read a preview of loot.bin.';

  @override
  String get hex => 'Hex';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get payloadsNav => 'Payloads';

  @override
  String get scheduleNav => 'Schedule';

  @override
  String get settingsNav => 'Settings';
}
