import '../../l10n/ui_localized_text.dart';

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/router.dart';
import '../../data/models/app_settings.dart';
import '../../data/models/storage_image_size.dart';
import '../../data/services/local_drafts_service.dart';
import '../../state/controllers/app_settings_controller.dart';
import '../../state/controllers/dynamic_color_controller.dart';
import '../../state/controllers/hid_status_controller.dart';
import '../../state/controllers/storage_loot_controller.dart';
import '../../widgets/configuration_page.dart';
import 'about_screen.dart';
import 'bluetooth_settings.dart';
import 'script_reference_screen.dart';
import 'usb_hid_settings.dart';
import 'widgets/donation_sheet.dart';
import 'widgets/section_card.dart';
import 'widgets/dynamic_colors_tile.dart';
import 'widgets/local_draft_settings.dart';
import 'widgets/support_pill.dart';
import '../storage/loot_preview.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  static String _repoUrl = 'https://github.com/iodn/tap-ducky';
  static String _issuesUrl = 'https://github.com/iodn/tap-ducky/issues';
  static String _liberapayUrl = 'https://liberapay.com/KaijinLab/donate';

  Future<void> _launchUrl(BuildContext context, String url) async {
    try {
      final uri = Uri.parse(url);
      final canLaunch = await canLaunchUrl(uri);
      if (!canLaunch) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.noBrowser),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(uiText(context, 'Failed to open: $e')),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _confirmResetAll(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(uiText(context, 'Reset general preferences?')),
        content: Text(
          uiText(
            context,
            'Restore the theme, execution, and session preferences to their defaults.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(uiText(context, 'Reset')),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final updated = await _applySetting(
      context,
      ref.read(appSettingsControllerProvider.notifier).resetAllToDefaults,
    );
    if (!context.mounted || !updated) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(uiText(context, 'General preferences reset'))),
    );
  }

  Future<bool> _applySetting(
    BuildContext context,
    Future<void> Function() update,
  ) async {
    try {
      await update();
      return true;
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                uiText(context, 'Could not apply the change. Try again.'),
              ),
            ),
          );
      }
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(appSettingsControllerProvider);
    final hid = ref.watch(hidStatusControllerProvider);
    final model = ref.watch(localModelStatusProvider).value;
    final dynamicColors = ref.watch(dynamicColorsControllerProvider);
    final s = settingsAsync.value;
    final groups = _settingsGroups(s, hid, model, dynamicColors);
    final query = _query.trim().toLowerCase();
    final matches = query.isEmpty
        ? <_SettingsDestination>[]
        : groups
              .expand((group) => group.destinations)
              .where((destination) => destination.matches(query))
              .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.settings),
        actions: [
          IconButton(
            tooltip: AppLocalizations.of(context)!.device,
            onPressed: () => context.push(DeviceRoute().location),
            icon: Icon(Icons.phone_android),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _SettingsSearchField(
            controller: _searchCtrl,
            query: _query,
            onChanged: (value) => setState(() => _query = value),
            onClear: () {
              _searchCtrl.clear();
              setState(() => _query = '');
            },
          ),
          SizedBox(height: 12),
          if (query.isEmpty)
            for (final group in groups) ...[
              _SettingsGroupCard(group: group),
              SizedBox(height: 14),
            ]
          else if (matches.isEmpty)
            _SettingsEmptyResult(query: _query)
          else
            _SettingsGroupCard(group: _SettingsGroup('Results', matches)),
        ],
      ),
    );
  }

  List<_SettingsGroup> _settingsGroups(
    AppSettings? s,
    HidStatus hid,
    LocalModelStatus? model,
    bool dynamicColors,
  ) {
    final appearance = _SettingsDestination(
      icon: Icons.palette_outlined,
      title: AppLocalizations.of(context)!.appearance,
      subtitle: s == null
          ? 'Theme and colors'
          : '${_getThemeName(s.themeMode)} · ${dynamicColors ? 'Dynamic color' : 'Static colors'}',
      keywords: [
        'theme',
        'dark',
        'light',
        'auto',
        'color',
        'dynamic',
        'appearance',
      ],
      builder: _appearancePage,
    );
    final language = _SettingsDestination(
      icon: Icons.language,
      title: AppLocalizations.of(context)!.language,
      subtitle: _getLanguageName(s?.localeCode),
      keywords: [
        'language',
        'locale',
        'system default',
        'english',
        'chinese',
        '简体中文',
        '中文',
      ],
      builder: _languagePage,
    );
    final aiDraft = _SettingsDestination(
      icon: Icons.auto_awesome_outlined,
      title: uiText(context, 'AI Drafting'),
      subtitle: switch (model?.state) {
        'ready' => model?.name ?? 'Local model ready',
        'missing' => 'No local model selected',
        _ => 'Offline DuckyScript drafting',
      },
      keywords: [
        'ai',
        'draft',
        'model',
        'litert',
        'offline',
        'duckyscript',
        'generate',
      ],
      builder: _aiDraftPage,
    );
    final execution = _SettingsDestination(
      icon: Icons.keyboard_outlined,
      title: uiText(context, 'Execution & Typing'),
      subtitle: uiText(
        context,
        'Script pauses, keyboard timing, and reliability',
      ),
      keywords: [
        'execution',
        'typing',
        'speed',
        'delay',
        'timing',
        'log',
        'unicode',
        'screen',
        'grace',
        'payload',
      ],
      builder: _executionPage,
    );
    final usb = _SettingsDestination(
      icon: Icons.usb,
      title: uiText(context, 'USB & HID'),
      subtitle: hid.usbRestoring
          ? 'Restoring USB…'
          : hid.sessionArmed
          ? 'Session armed'
          : 'Session disarmed',
      keywords: [
        'usb',
        'hid',
        'gadget',
        'root',
        'keyboard',
        'layout',
        'controller',
        'udc',
        'identity',
        'vid',
        'pid',
        'product',
        'manufacturer',
      ],
      builder: _usbPage,
    );
    final bluetooth = _SettingsDestination(
      icon: Icons.bluetooth,
      title: uiText(context, 'Bluetooth device'),
      subtitle: s == null
          ? 'Advertised name'
          : 'Advertised as ${s.bleAdvertisedName}',
      keywords: [
        'bluetooth',
        'ble',
        'name',
        'advertise',
        'advertising',
        'pair',
        'pairing',
        'device',
      ],
      builder: _bluetoothPage,
    );
    final storage = _SettingsDestination(
      icon: Icons.sd_storage_outlined,
      title: uiText(context, 'USB storage'),
      subtitle: uiText(context, 'Image size and loot'),
      keywords: [
        'storage',
        'usb',
        'fat16',
        'mass storage',
        'image',
        'size',
        'loot',
        'exfil',
        'mb',
        'gb',
      ],
      builder: _storagePage,
    );
    final advanced = _SettingsDestination(
      icon: Icons.tune,
      title: AppLocalizations.of(context)!.advanced,
      subtitle: uiText(context, 'Presets, hotkeys, and dial shortcuts'),
      keywords: ['advanced', 'hotkey', 'preset', 'dial', 'shortcut'],
      onTap: (context) => context.push(AdvancedSettingsRoute().location),
    );
    final store = _SettingsDestination(
      icon: Icons.storefront_outlined,
      title: uiText(context, 'Payload Store'),
      subtitle: uiText(context, 'Browse GitHub payload repositories'),
      keywords: ['store', 'github', 'payload', 'import', 'repository'],
      onTap: (context) => context.push(PayloadsStoreRoute().location),
    );
    final scriptReference = _SettingsDestination(
      icon: Icons.menu_book_outlined,
      title: uiText(context, 'DuckyScript reference'),
      subtitle: uiText(context, 'DuckyScript 3.0 commands and variables'),
      keywords: [
        'script',
        'syntax',
        'commands',
        'variables',
        'offline',
        'duckyscript',
        'ds3',
        '3.0',
        'reference',
      ],
      onTap: (context) =>
          showConfigurationPage<void>(context, (_) => ScriptReferenceScreen()),
    );
    final updates = _SettingsDestination(
      icon: Icons.system_update_outlined,
      title: uiText(context, 'App updates'),
      subtitle: uiText(context, 'GitHub releases and update notifications'),
      keywords: ['update', 'version', 'install', 'release', 'notifications'],
      onTap: (context) => context.push(AppUpdatesRoute().location),
    );
    final about = _SettingsDestination(
      icon: Icons.info_outline,
      title: uiText(context, 'About TapDucky'),
      subtitle: uiText(context, 'Version, licenses, repository'),
      keywords: ['about', 'version', 'license', 'repo', 'github', 'app'],
      builder: _aboutPage,
    );
    final support = _SettingsDestination(
      icon: Icons.volunteer_activism_outlined,
      title: uiText(context, 'Support the Project'),
      subtitle: uiText(context, 'Donate or star the repository'),
      keywords: [
        'support',
        'donate',
        'donation',
        'star',
        'liberapay',
        'bitcoin',
        'ethereum',
      ],
      builder: _supportPage,
    );
    final reset = _SettingsDestination(
      icon: Icons.restart_alt,
      title: uiText(context, 'Reset general preferences'),
      subtitle: uiText(
        context,
        'Restore the theme, execution, and session preferences',
      ),
      keywords: ['reset', 'default', 'erase', 'restore'],
      danger: true,
      onTap: (context) => _confirmResetAll(context, ref),
    );

    return [
      _SettingsGroup('Personalize', [
        appearance,
        language,
        if (model == null || model.state != 'unsupported') aiDraft,
      ]),
      _SettingsGroup('Keyboard & USB', [execution, usb, storage, advanced]),
      _SettingsGroup('Bluetooth', [bluetooth]),
      _SettingsGroup('Library', [scriptReference, store]),
      _SettingsGroup('About & Support', [updates, about, support, reset]),
    ];
  }

  Widget _appearancePage(BuildContext context, WidgetRef ref) {
    final async = ref.watch(appSettingsControllerProvider);
    final s = async.value;
    if (s == null) return _SettingsLoading(error: async.error);
    return ListView(
      padding: EdgeInsets.only(top: 8, bottom: 24),
      children: [_buildAppearanceSection(context, ref, s.themeMode)],
    );
  }

  Widget _languagePage(BuildContext context, WidgetRef ref) {
    final async = ref.watch(appSettingsControllerProvider);
    final settings = async.value;
    if (settings == null) return _SettingsLoading(error: async.error);

    final l10n = AppLocalizations.of(context)!;
    final controller = ref.read(appSettingsControllerProvider.notifier);
    final colors = Theme.of(context).colorScheme;
    return ListView(
      padding: EdgeInsets.only(top: 8, bottom: 24),
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: SectionCard(
            title: l10n.language,
            leading: Icon(Icons.language, color: colors.primary),
            child: Column(
              children: [
                RadioListTile<String>(
                  value: 'system',
                  groupValue: settings.localeCode,
                  title: Text(l10n.systemDefault),
                  onChanged: (value) {
                    if (value != null) {
                      _applySetting(
                        context,
                        () => controller.setLocaleCode(value),
                      );
                    }
                  },
                ),
                RadioListTile<String>(
                  value: 'zh',
                  groupValue: settings.localeCode,
                  title: Text(l10n.simplifiedChinese),
                  onChanged: (value) {
                    if (value != null) {
                      _applySetting(
                        context,
                        () => controller.setLocaleCode(value),
                      );
                    }
                  },
                ),
                RadioListTile<String>(
                  value: 'en',
                  groupValue: settings.localeCode,
                  title: Text(l10n.englishLanguage),
                  onChanged: (value) {
                    if (value != null) {
                      _applySetting(
                        context,
                        () => controller.setLocaleCode(value),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _executionPage(BuildContext context, WidgetRef ref) {
    final async = ref.watch(appSettingsControllerProvider);
    final s = async.value;
    if (s == null) return _SettingsLoading(error: async.error);
    return ListView(
      padding: EdgeInsets.only(top: 8, bottom: 24),
      children: [
        _buildExecutionSection(context, ref, s),
        SizedBox(height: 8),
        _buildStealthSection(context, ref, s),
      ],
    );
  }

  Widget _aiDraftPage(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: EdgeInsets.only(top: 8, bottom: 24),
      children: [LocalDraftSettings()],
    );
  }

  Widget _usbPage(BuildContext context, WidgetRef ref) {
    return UsbHidSettings();
  }

  Widget _bluetoothPage(BuildContext context, WidgetRef ref) {
    return BluetoothSettings();
  }

  Widget _storagePage(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(storageLootControllerProvider);
    final storage = snapshot.value?.storage;
    final failed = snapshot.hasError && storage == null;
    final configured =
        storage?.configuredSizeBytes ?? defaultStorageImageSizeBytes;
    final sizeSummary = failed
        ? 'Unavailable'
        : storage == null
        ? 'Loading…'
        : formatByteCount(configured);
    final currentSummary = failed
        ? 'Could not load'
        : storage == null
        ? 'Loading…'
        : !storage.exists
        ? 'Not created'
        : !storage.readable
        ? 'Unreadable'
        : '${formatByteCount(storage.totalBytes)} · '
              '${storage.fileCount} '
              '${storage.fileCount == 1 ? 'file' : 'files'}'
              '${storage.truncated ? ' · partial' : ''}'
              '${storage.totalBytes != configured ? ' · format to apply' : ''}';
    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        Card(
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.sd_storage_outlined),
                title: Text(uiText(context, 'Image size')),
                subtitle: Text(sizeSummary),
                trailing: Icon(Icons.chevron_right),
                onTap: storage == null
                    ? null
                    : () => _pickStorageSize(ref, configured),
              ),
              Divider(height: 1),
              ListTile(
                leading: Icon(Icons.folder_open_outlined),
                title: Text(uiText(context, 'Current image')),
                subtitle: Text(currentSummary),
                trailing: Icon(failed ? Icons.refresh : Icons.chevron_right),
                onTap: failed
                    ? () => ref
                          .read(storageLootControllerProvider.notifier)
                          .refresh()
                    : () => context.push(StorageLootRoute().location),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _pickStorageSize(WidgetRef ref, int configured) async {
    final selected = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(uiText(context, 'Image size')),
        children: [
          for (final size in storageImageSizePresets)
            SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(size),
              child: Row(
                children: [
                  Expanded(child: Text(formatByteCount(size))),
                  if (size == configured) Icon(Icons.check, size: 20),
                ],
              ),
            ),
        ],
      ),
    );
    if (selected == null || selected == configured || !mounted) return;
    bool saved;
    try {
      saved = await ref
          .read(storageLootControllerProvider.notifier)
          .setImageSize(selected);
    } catch (_) {
      saved = false;
    }
    if (!mounted) return;
    if (!saved) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(uiText(context, 'Could not save the image size')),
        ),
      );
    }
  }

  Widget _aboutPage(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: EdgeInsets.only(top: 8, bottom: 24),
      children: [_buildAboutSection(context)],
    );
  }

  Widget _supportPage(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: EdgeInsets.only(top: 8, bottom: 24),
      children: [_buildDonationsSection(context, ref)],
    );
  }

  Widget _buildDonationsSection(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: SectionCard(
        title: uiText(context, 'Support Development'),
        leading: Icon(Icons.volunteer_activism_rounded, color: cs.primary),
        child: Padding(
          padding: EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      cs.secondaryContainer.withOpacity(0.7),
                      cs.secondaryContainer.withOpacity(0.4),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: cs.outlineVariant.withOpacity(0.3)),
                ),
                child: Text(
                  uiText(
                    context,
                    'No ads, no tracking, no locked features. Your support keeps this Rubber Ducky alternative independent and freely available to penetration testers worldwide.',
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: cs.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
              ),
              SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _openDonationSheet(context),
                      icon: Icon(Icons.favorite_rounded),
                      label: Text(AppLocalizations.of(context)!.donate),
                      style: FilledButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _launchUrl(
                        context,
                        'https://github.com/iodn/tap-ducky',
                      ),
                      onLongPress: () => _copyToClipboard(
                        context,
                        text: 'https://github.com/iodn/tap-ducky',
                        message: uiText(context, 'Repository link copied'),
                      ),
                      icon: Icon(Icons.star_border_rounded),
                      label: Text(AppLocalizations.of(context)!.starRepo),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SupportPill(
                    icon: Icons.lock_outline_rounded,
                    label: uiText(context, 'Local-only'),
                  ),
                  SupportPill(
                    icon: Icons.shield_outlined,
                    label: uiText(context, 'No tracking'),
                  ),
                  SupportPill(
                    icon: Icons.speed_rounded,
                    label: uiText(context, 'Lightweight'),
                  ),
                  SupportPill(
                    icon: Icons.code_rounded,
                    label: uiText(context, 'Open-source'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppearanceSection(
    BuildContext context,
    WidgetRef ref,
    ThemeMode mode,
  ) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: SectionCard(
        title: AppLocalizations.of(context)!.appearance,
        leading: Icon(Icons.palette_outlined, color: cs.primary),
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      cs.primaryContainer.withOpacity(0.6),
                      cs.primaryContainer.withOpacity(0.3),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: cs.primary.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: cs.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _getThemeIcon(mode),
                        size: 20,
                        color: cs.onPrimary,
                      ),
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getThemeName(mode),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: cs.onPrimaryContainer,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            _getThemeDescription(mode),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onPrimaryContainer.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _ThemeCard(
                      icon: Icons.auto_awesome_rounded,
                      label: uiText(context, 'Auto'),
                      isSelected: mode == ThemeMode.system,
                      onTap: () => _changeTheme(ref, ThemeMode.system),
                      theme: theme,
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: _ThemeCard(
                      icon: Icons.light_mode_rounded,
                      label: uiText(context, 'Light'),
                      isSelected: mode == ThemeMode.light,
                      onTap: () => _changeTheme(ref, ThemeMode.light),
                      theme: theme,
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: _ThemeCard(
                      icon: Icons.dark_mode_rounded,
                      label: uiText(context, 'Dark'),
                      isSelected: mode == ThemeMode.dark,
                      onTap: () => _changeTheme(ref, ThemeMode.dark),
                      theme: theme,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              DynamicColorsTile(),
              SizedBox(height: 12),
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHighest.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: cs.outlineVariant.withOpacity(0.3)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.lightbulb_outline, size: 16, color: cs.primary),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _getThemeHint(mode),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExecutionSection(
    BuildContext context,
    WidgetRef ref,
    AppSettings settings,
  ) {
    final controller = ref.read(appSettingsControllerProvider.notifier);
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionCard(
            title: uiText(context, 'Timing'),
            leading: Icon(Icons.timer_outlined, color: colors.primary),
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ExecutionSlider(
                    title: uiText(context, 'Script pauses'),
                    summary: 'Scales delays written in the script. At 2×, a 1-second pause takes 2 seconds.',
                    value: settings.delayMultiplier,
                    min: 0.1,
                    max: 4,
                    divisions: 39,
                    format: (value) => '${value.toStringAsFixed(2)}×',
                    onChanged: controller.setDelayMultiplier,
                  ),
                  Divider(),
                  _ExecutionSlider(
                    title: uiText(context, 'Keyboard timing'),
                    summary: 'Adjusts key hold time and the gap between USB key reports. Higher values give the host more time.',
                    value: settings.typingSpeedFactor,
                    min: 0.1,
                    max: 10,
                    divisions: 99,
                    format: (value) => '${value.toStringAsFixed(2)}×',
                    onChanged: (value) => _applySetting(
                      context,
                      () => controller.setTypingSpeedFactor(value),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 12),
          SectionCard(
            title: AppLocalizations.of(context)!.execution,
            leading: Icon(Icons.play_arrow_outlined, color: colors.primary),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SwitchListTile(
                  value: settings.enableLogging,
                  onChanged: controller.setEnableLogging,
                  title: Text(uiText(context, 'Save execution history')),
                ),
                SwitchListTile(
                  value: settings.keepScreenOn,
                  onChanged: (value) => _applySetting(
                    context,
                    () => controller.setKeepScreenOn(value),
                  ),
                  title: Text(AppLocalizations.of(context)!.keepScreenOn),
                  subtitle: Text(uiText(context, 'While TapDucky is open')),
                ),
                ExpansionTile(
                  leading: Icon(Icons.tune),
                  title: Text(uiText(context, 'Keyboard reliability')),
                  childrenPadding: EdgeInsets.fromLTRB(16, 4, 16, 12),
                  expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ExecutionSlider(
                      title: uiText(context, 'Direct USB report wait'),
                      summary: 'How long raw keyboard and media controls wait for USB.',
                      value: settings.hidGraceWindowMs.toDouble(),
                      min: 0,
                      max: 5000,
                      divisions: 50,
                      format: (value) => '${value.round()} ms',
                      onChanged: (value) => _applySetting(
                        context,
                        () => controller.setHidGraceWindowMs(value.round()),
                      ),
                    ),
                    Text(uiText(context, 'Unsupported characters')),
                    DropdownButton<String>(
                      value: settings.unicodeFallbackMode,
                      isExpanded: true,
                      items: [
                        DropdownMenuItem(
                          value: 'warn',
                          child: Text(
                            uiText(context, 'Skip and log a warning'),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'skip',
                          child: Text(uiText(context, 'Skip')),
                        ),
                        DropdownMenuItem(
                          value: 'ascii',
                          child: Text(
                            uiText(context, 'Use nearest ASCII character'),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          _applySetting(
                            context,
                            () => controller.setUnicodeFallbackMode(value),
                          );
                        }
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: settings.riskyFastMode,
                      onChanged: (value) => _applySetting(
                        context,
                        () => controller.setRiskyFastMode(value),
                      ),
                      title: Text(uiText(context, 'Allow shorter key timings')),
                      subtitle: Text(
                        uiText(context, 'May cause missed or stuck keys.'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () =>
                  _applySetting(context, controller.resetExecutionDefaults),
              child: Text(uiText(context, 'Reset execution settings')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStealthSection(
    BuildContext context,
    WidgetRef ref,
    AppSettings s,
  ) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: SectionCard(
        title: uiText(context, 'Hidden execution'),
        leading: Icon(Icons.visibility_off, color: cs.primary),
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: s.hiddenExecution,
                onChanged: (v) => ref
                    .read(appSettingsControllerProvider.notifier)
                    .setHiddenExecution(v),
                title: Text(uiText(context, 'Allow hidden execution')),
                subtitle: Text(
                  uiText(
                    context,
                    s.hiddenExecution
                        ? 'Scheduled payloads and dial shortcuts can run while the app is in the background.'
                        : 'Scheduled payloads and dial shortcuts run only while the app is open.',
                  ),
                ),
              ),
              SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: cs.onSurfaceVariant,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      uiText(
                        context,
                        'Applies to automatic runs from schedules and dial shortcuts. '
                        'Manual execution always works, and "Keep screen on" is a separate setting.',
                      ),
                      style: TextStyle(
                        fontSize: 12,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAboutSection(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: SectionCard(
        title: AppLocalizations.of(context)!.about,
        leading: Icon(Icons.info_outline, color: cs.primary),
        child: Column(
          children: [
            FutureBuilder<PackageInfo>(
              future: PackageInfo.fromPlatform(),
              builder: (context, snapshot) {
                final info = snapshot.data;
                final version = info == null
                    ? '—'
                    : '${info.version}+${info.buildNumber}';
                return ListTile(
                  leading: Icon(Icons.apps),
                  title: Text(uiText(context, 'TapDucky - KaijinLab Inc.')),
                  subtitle: Text(uiText(context, 'Version $version')),
                  trailing: Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => AboutScreen(
                          repoUrl: _repoUrl,
                          issuesUrl: _issuesUrl,
                          liberapayUrl: _liberapayUrl,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            Divider(height: 1),
            ListTile(
              leading: Icon(Icons.gavel),
              title: Text(AppLocalizations.of(context)!.licenses),
              subtitle: Text(AppLocalizations.of(context)!.openSourceLicenses),
              trailing: Icon(Icons.chevron_right),
              onTap: () {
                showLicensePage(
                  context: context,
                  applicationName: 'TapDucky',
                  applicationVersion: 'by KaijinLab Inc.',
                  applicationIcon: Padding(
                    padding: EdgeInsets.all(16),
                    child: Icon(Icons.security, size: 48, color: cs.primary),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _changeTheme(WidgetRef ref, ThemeMode mode) async {
    await ref.read(appSettingsControllerProvider.notifier).setThemeMode(mode);
    HapticFeedback.selectionClick();
  }

  String _getThemeName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'Auto Theme';
      case ThemeMode.light:
        return 'Light Theme';
      case ThemeMode.dark:
        return 'Dark Theme';
    }
  }

  String _getLanguageName(String? localeCode) {
    final l10n = AppLocalizations.of(context)!;
    return switch (localeCode) {
      'zh' => l10n.simplifiedChinese,
      'en' => l10n.englishLanguage,
      _ => l10n.systemDefault,
    };
  }

  IconData _getThemeIcon(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return Icons.auto_awesome_rounded;
      case ThemeMode.light:
        return Icons.light_mode_rounded;
      case ThemeMode.dark:
        return Icons.dark_mode_rounded;
    }
  }

  String _getThemeDescription(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'Follows your device settings';
      case ThemeMode.light:
        return 'Always bright and clear';
      case ThemeMode.dark:
        return 'Easy on the eyes';
    }
  }

  String _getThemeHint(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'Theme automatically switches when you change your device settings between light and dark mode';
      case ThemeMode.light:
        return 'Perfect for daytime use and well-lit environments';
      case ThemeMode.dark:
        return 'Reduces eye strain in low-light conditions and saves battery on OLED screens';
    }
  }

  void _openDonationSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return FractionallySizedBox(
          heightFactor: 0.92,
          child: DonationSheet(
            repoUrl: 'https://github.com/iodn/tap-ducky',
            btcAddress: 'bc1qtf79uecssueu4u4u86zct46vcs0vcd2cnmvw6f',
            ethAddress: '0xCaCc52Cd2D534D869a5C61dD3cAac57455f3c2fD',
            liberapayUrl: 'https://liberapay.com/KaijinLab/donate',
            onCopy: (text, message) =>
                _copyToClipboard(ctx, text: text, message: message),
          ),
        );
      },
    );
  }

  Future<void> _copyToClipboard(
    BuildContext context, {
    required String text,
    required String message,
  }) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(uiText(context, message))));
    HapticFeedback.selectionClick();
  }
}

class _ExecutionSlider extends StatelessWidget {
  const _ExecutionSlider({
    required this.title,
    required this.summary,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.format,
    required this.onChanged,
  });

  final String title;
  final String summary;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String Function(double) format;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(min, max);
    final formatted = format(clamped);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(title, style: theme.textTheme.titleSmall),
            Text(formatted),
          ],
        ),
        Slider(
          value: clamped,
          min: min,
          max: max,
          divisions: divisions,
          label: formatted,
          semanticFormatterCallback: (value) => '$title, ${format(value)}',
          onChanged: onChanged,
        ),
        Text(summary, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

class _ThemeCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final ThemeData theme;

  const _ThemeCard({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final cs = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? cs.primaryContainer.withOpacity(0.7)
              : cs.surfaceContainerHighest.withOpacity(0.4),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? cs.primary.withOpacity(0.5)
                : cs.outlineVariant.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected ? cs.primary : cs.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 24,
                color: isSelected ? cs.onPrimary : cs.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 8),
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? cs.onPrimaryContainer : cs.onSurfaceVariant,
              ),
            ),
            if (isSelected) ...[
              SizedBox(height: 4),
              Icon(Icons.check_circle, size: 16, color: cs.primary),
            ],
          ],
        ),
      ),
    );
  }
}

class _SettingsGroup {
  const _SettingsGroup(this.title, this.destinations);

  final String title;
  final List<_SettingsDestination> destinations;
}

class _SettingsDestination {
  const _SettingsDestination({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.keywords,
    this.builder,
    this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<String> keywords;
  final Widget Function(BuildContext, WidgetRef)? builder;
  final void Function(BuildContext)? onTap;
  final bool danger;

  bool matches(String query) {
    final haystack = '$title $subtitle ${keywords.join(' ')}'.toLowerCase();
    return haystack.contains(query);
  }
}

class _SettingsGroupCard extends StatelessWidget {
  const _SettingsGroupCard({required this.group});

  final _SettingsGroup group;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: group.title,
      child: Column(
        children: [
          for (var i = 0; i < group.destinations.length; i++) ...[
            if (i > 0) Divider(height: 1),
            _SettingsDestinationTile(destination: group.destinations[i]),
          ],
        ],
      ),
    );
  }
}

class _SettingsDestinationTile extends StatelessWidget {
  const _SettingsDestinationTile({required this.destination});

  final _SettingsDestination destination;

  void _open(BuildContext context) {
    final onTap = destination.onTap;
    if (onTap != null) {
      onTap(context);
      return;
    }
    final builder = destination.builder;
    if (builder == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            _SettingsCategoryPage(title: destination.title, builder: builder),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final accent = destination.danger ? cs.error : cs.primary;
    final accentContainer = destination.danger
        ? cs.errorContainer
        : cs.primaryContainer;
    final onAccentContainer = destination.danger
        ? cs.onErrorContainer
        : cs.onPrimaryContainer;

    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: accentContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(destination.icon, size: 20, color: onAccentContainer),
      ),
      title: Text(
        destination.title,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: destination.danger ? accent : null,
        ),
      ),
      subtitle: Text(
        destination.subtitle,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
      onTap: () => _open(context),
    );
  }
}

class _SettingsCategoryPage extends ConsumerWidget {
  const _SettingsCategoryPage({required this.title, required this.builder});

  final String title;
  final Widget Function(BuildContext, WidgetRef) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: builder(context, ref),
    );
  }
}

class _SettingsSearchField extends StatelessWidget {
  const _SettingsSearchField({
    required this.controller,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: uiText(context, 'Search settings'),
        prefixIcon: Icon(Icons.search),
        suffixIcon: query.isEmpty
            ? null
            : IconButton(
                tooltip: uiText(context, 'Clear search'),
                icon: Icon(Icons.close),
                onPressed: onClear,
              ),
        filled: true,
        fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}

class _SettingsEmptyResult extends StatelessWidget {
  const _SettingsEmptyResult({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      child: Column(
        children: [
          Icon(Icons.search_off, size: 42, color: cs.onSurfaceVariant),
          SizedBox(height: 12),
          Text(
            uiText(context, 'No settings match “$query”'),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 6),
          Text(
            uiText(
              context,
              'Try “theme”, “speed”, “model”, “USB”, or “license”.',
            ),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsLoading extends StatelessWidget {
  const _SettingsLoading({this.error});

  final Object? error;

  @override
  Widget build(BuildContext context) {
    if (error == null) {
      return Center(child: CircularProgressIndicator());
    }
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          uiText(context, 'Failed to load settings: $error'),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
