import '../../l10n/ui_localized_text.dart';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'widgets/section_card.dart';
import 'widgets/support_pill.dart';

class AboutScreen extends StatefulWidget {
  final String repoUrl;
  final String issuesUrl;
  final String liberapayUrl;

  const AboutScreen({
    super.key,
    required this.repoUrl,
    required this.issuesUrl,
    required this.liberapayUrl,
  });

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  PackageInfo? _info;
  String? _logoAssetPath;

  static List<String> _logoCandidates = <String>[
    'assets/images/logo.png',
    'assets/logo.png',
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final info = await PackageInfo.fromPlatform();
    final logo = await _findFirstExistingAsset(_logoCandidates);
    if (!mounted) return;
    setState(() {
      _info = info;
      _logoAssetPath = logo;
    });
  }

  Future<String?> _findFirstExistingAsset(List<String> candidates) async {
    for (final p in candidates) {
      try {
        await rootBundle.load(p);
        return p;
      } catch (_) {}
    }
    return null;
  }

  Future<void> _copy(BuildContext context, String text, String message) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(uiText(context, message)),
        behavior: SnackBarBehavior.floating,
      ),
    );
    HapticFeedback.selectionClick();
  }

  Future<void> _launchExternal(BuildContext context, String url) async {
    try {
      final uri = Uri.parse(url);
      final ok = await canLaunchUrl(uri);
      if (!ok) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(uiText(context, 'No browser available')),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(uiText(context, 'Failed to open link')),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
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

  String _buildModeLabel() {
    if (kReleaseMode) return 'Release';
    if (kProfileMode) return 'Profile';
    return 'Debug';
  }

  String _versionLabel() {
    final info = _info;
    if (info == null) return '—';
    final v = info.version.trim().isEmpty ? '—' : info.version.trim();
    final b = info.buildNumber.trim().isEmpty ? '—' : info.buildNumber.trim();
    return '$v+$b';
  }

  String _packageName() => _info?.packageName ?? '—';
  String _appName() =>
      (_info?.appName.trim().isNotEmpty ?? false) ? _info!.appName : 'TapDucky';

  List<_OtherApp> _otherApps() {
    return <_OtherApp>[
      const _OtherApp(
        name: 'IR Blaster',
        url: 'https://github.com/iodn/android-ir-blaster',
      ),
      _OtherApp(
        name: 'USBDevInfo',
        url: 'https://github.com/iodn/android-usb-device-info',
      ),
      _OtherApp(name: 'GadgetFS', url: 'https://github.com/iodn/gadgetfs'),
      _OtherApp(name: 'TapDucky', url: 'https://github.com/iodn/tap-ducky'),
      _OtherApp(name: 'HIDWiggle', url: 'https://github.com/iodn/hid-wiggle'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final appName = _appName();
    final ver = _versionLabel();
    final pkg = _packageName();
    final mode = _buildModeLabel();
    final year = DateTime.now().year;

    return Scaffold(
      appBar: AppBar(title: Text(uiText(context, 'About'))),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Center(
            child: Column(
              children: [
                _AppLogo(
                  assetPath: _logoAssetPath,
                  size: 88,
                  backgroundColor: cs.primaryContainer.withOpacity(0.7),
                  iconColor: cs.onPrimaryContainer,
                ),
                SizedBox(height: 12),
                Text(
                  appName,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 4),
                Text(
                  uiText(context, 'Version $ver'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurface.withOpacity(0.7),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  uiText(context, 'KaijinLab Inc.'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: cs.onSurface.withOpacity(0.8),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 18),
          SectionCard(
            title: uiText(context, 'Links'),
            subtitle: uiText(context, 'Repository, issues, and donations'),
            leading: Icon(Icons.link_rounded, color: cs.primary),
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.code_rounded),
                  title: Text(uiText(context, 'Repository')),
                  subtitle: Text(widget.repoUrl),
                  trailing: Icon(Icons.open_in_new_rounded),
                  onTap: () => _launchExternal(context, widget.repoUrl),
                  onLongPress: () => _copy(
                    context,
                    widget.repoUrl,
                    uiText(context, 'Repository link copied'),
                  ),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.bug_report_outlined),
                  title: Text(uiText(context, 'Report an issue')),
                  subtitle: Text(widget.issuesUrl),
                  trailing: Icon(Icons.open_in_new_rounded),
                  onTap: () => _launchExternal(context, widget.issuesUrl),
                  onLongPress: () => _copy(
                    context,
                    widget.issuesUrl,
                    uiText(context, 'Issues link copied'),
                  ),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.favorite_rounded),
                  title: Text(uiText(context, 'Donate via Liberapay')),
                  subtitle: Text(widget.liberapayUrl),
                  trailing: Icon(Icons.open_in_new_rounded),
                  onTap: () => _launchExternal(context, widget.liberapayUrl),
                  onLongPress: () => _copy(
                    context,
                    widget.liberapayUrl,
                    uiText(context, 'Liberapay link copied'),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12),
          SectionCard(
            title: uiText(context, 'What this app is'),
            subtitle: uiText(context, 'USB HID attack framework'),
            leading: Icon(Icons.keyboard, color: cs.primary),
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    uiText(
                      context,
                      'TapDucky executes keystroke injection payloads on Android devices with USB gadget support. It simulates keyboards and mice, schedules payloads, and supports DuckyScript-style flows. No accounts, no tracking, no ads.',
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: cs.onSurface.withOpacity(0.85),
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      SupportPill(
                        icon: Icons.keyboard,
                        label: uiText(context, 'HID Keyboard'),
                      ),
                      SupportPill(
                        icon: Icons.mouse,
                        label: uiText(context, 'Mouse Control'),
                      ),
                      SupportPill(
                        icon: Icons.code,
                        label: uiText(context, 'DuckyScript'),
                      ),
                      SupportPill(
                        icon: Icons.schedule,
                        label: uiText(context, 'Scheduling'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 12),
          SectionCard(
            title: uiText(context, 'Build information'),
            subtitle: uiText(context, 'Version, package, and build mode'),
            leading: Icon(Icons.info_outline, color: cs.primary),
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Column(
                children: [
                  _InfoRow(label: uiText(context, 'App'), value: appName),
                  SizedBox(height: 10),
                  _InfoRow(label: uiText(context, 'Version'), value: ver),
                  SizedBox(height: 10),
                  _InfoRow(label: uiText(context, 'Package'), value: pkg),
                  SizedBox(height: 10),
                  _InfoRow(label: uiText(context, 'Build'), value: mode),
                ],
              ),
            ),
          ),
          SizedBox(height: 12),
          SectionCard(
            title: uiText(context, 'Other apps by KaijinLab'),
            subtitle: uiText(
              context,
              'More security and hardware-adjacent tools',
            ),
            leading: Icon(Icons.apps_rounded, color: cs.primary),
            child: Column(
              children: [
                for (final a in _otherApps()) ...[
                  ListTile(
                    leading: Icon(Icons.launch_rounded),
                    title: Text(a.name),
                    subtitle: Text(uiText(context, 'Open GitHub repository')),
                    trailing: Icon(Icons.open_in_new_rounded),
                    onTap: () => _launchExternal(context, a.url),
                    onLongPress: () =>
                        _copy(context, a.url, 'Repository link copied'),
                  ),
                  if (a != _otherApps().last) Divider(height: 1),
                ],
              ],
            ),
          ),
          SizedBox(height: 12),
          SectionCard(
            title: uiText(context, 'Legal'),
            subtitle: uiText(
              context,
              'Open-source licenses and acknowledgements',
            ),
            leading: Icon(Icons.gavel_rounded, color: cs.primary),
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.article_outlined),
                  title: Text(uiText(context, 'Open-source licenses')),
                  subtitle: Text(
                    uiText(context, 'View third-party dependency licenses'),
                  ),
                  trailing: Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    showLicensePage(
                      context: context,
                      applicationName: appName,
                      applicationVersion: ver,
                      applicationIcon: Padding(
                        padding: EdgeInsets.all(16),
                        child: _AppLogo(
                          assetPath: _logoAssetPath,
                          size: 56,
                          backgroundColor: cs.primaryContainer.withOpacity(0.7),
                          iconColor: cs.onPrimaryContainer,
                        ),
                      ),
                    );
                  },
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.content_copy_rounded),
                  title: Text(uiText(context, 'Copy build details')),
                  subtitle: Text(
                    uiText(context, 'Version + package + build mode'),
                  ),
                  onTap: () {
                    final text =
                        '$appName\nVersion: $ver\nPackage: $pkg\nBuild: $mode\nRepo: ${widget.repoUrl}\n';
                    _copy(context, text, 'Build details copied');
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: 14),
          Center(
            child: Text(
              uiText(context, '© $year KaijinLab • Open-source software'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurface.withOpacity(0.55),
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 92,
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurface.withOpacity(0.65),
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: SelectableText(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: cs.onSurface.withOpacity(0.9),
              height: 1.25,
            ),
          ),
        ),
      ],
    );
  }
}

class _AppLogo extends StatelessWidget {
  final String? assetPath;
  final double size;
  final Color backgroundColor;
  final Color iconColor;

  const _AppLogo({
    required this.assetPath,
    required this.size,
    required this.backgroundColor,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    Widget child;
    if (assetPath != null) {
      child = ClipRRect(
        borderRadius: BorderRadius.circular(size / 5),
        child: Image.asset(
          assetPath!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.high,
          errorBuilder: (context, error, stackTrace) {
            return Icon(Icons.keyboard, size: size * 0.6, color: iconColor);
          },
        ),
      );
    } else {
      child = Icon(Icons.keyboard, size: size * 0.6, color: iconColor);
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(size / 4),
        border: Border.all(color: cs.outlineVariant.withOpacity(0.35)),
      ),
      alignment: Alignment.center,
      child: child,
    );
  }
}

class _OtherApp {
  final String name;
  final String url;

  const _OtherApp({required this.name, required this.url});
}
