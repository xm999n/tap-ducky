import '../../l10n/ui_localized_text.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/models/device_snapshot.dart';
import '../../state/controllers/hid_status_controller.dart';
import '../../state/controllers/host_os_controller.dart';
import '../../state/providers.dart';
import '../../widgets/host_os_label.dart';
import 'widgets/host_diagnostics_card.dart';

final deviceSnapshotProvider = FutureProvider<DeviceSnapshot>((ref) async {
  final svc = ref.read(deviceInfoServiceProvider);
  return svc.getSnapshot();
});

final deviceDiagnosticsProvider =
    FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
      final svc = ref.read(platformGadgetServiceProvider);
      return svc.getDiagnostics();
    });

class DeviceScreen extends ConsumerWidget {
  const DeviceScreen({super.key});

  void _copyToClipboard(BuildContext context, String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(uiText(context, '$label copied to clipboard')),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hid = ref.watch(hidStatusControllerProvider);
    final snapshotAsync = ref.watch(deviceSnapshotProvider);
    final diagnosticsAsync = ref.watch(deviceDiagnosticsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(uiText(context, 'Device')),
        actions: [
          IconButton(
            tooltip: uiText(context, 'Refresh diagnostics'),
            onPressed: () => ref.invalidate(deviceDiagnosticsProvider),
            icon: Icon(Icons.refresh),
          ),
        ],
      ),
      body: snapshotAsync.when(
        loading: () => Center(child: CircularProgressIndicator()),
        error: (e, st) => _ErrorView(error: e.toString()),
        data: (snap) {
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(deviceSnapshotProvider);
              ref.invalidate(deviceDiagnosticsProvider);
              await Future.delayed(Duration(milliseconds: 500));
            },
            child: ListView(
              padding: EdgeInsets.all(16),
              children: [
                _SectionTitle(
                  icon: Icons.security,
                  title: uiText(context, 'USB readiness'),
                ),
                SizedBox(height: 12),
                _HidReadinessCard(hid: hid),
                SizedBox(height: 24),

                _SectionTitle(
                  icon: Icons.computer,
                  title: uiText(context, 'Host'),
                ),
                SizedBox(height: 12),
                HostDiagnosticsCard(),
                SizedBox(height: 24),

                if (hid.udcState != null) ...[
                  _SectionTitle(
                    icon: Icons.usb,
                    title: uiText(context, 'USB controller'),
                  ),
                  SizedBox(height: 12),
                  _UdcStateCard(hid: hid),
                  SizedBox(height: 24),
                ],

                _SectionTitle(
                  icon: Icons.phone_android,
                  title: uiText(context, 'Device details'),
                ),
                SizedBox(height: 12),
                _DeviceInfoCard(
                  snapshot: snap,
                  onCopy: (text, label) =>
                      _copyToClipboard(context, text, label),
                ),
                SizedBox(height: 24),

                _SectionTitle(
                  icon: Icons.bug_report,
                  title: uiText(context, 'Kernel diagnostics'),
                ),
                SizedBox(height: 12),
                diagnosticsAsync.when(
                  loading: () => Card(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ),
                  error: (e, st) => _ErrorCard(error: e.toString()),
                  data: (diag) => _DiagnosticsCard(diagnostics: diag),
                ),
                SizedBox(height: 24),

                _SectionTitle(
                  icon: Icons.info_outline,
                  title: uiText(context, 'Compatibility'),
                ),
                SizedBox(height: 12),
                _CompatibilityCard(isPhysical: snap.isPhysicalDevice),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HidReadinessCard extends StatelessWidget {
  final HidStatus hid;

  const _HidReadinessCard({required this.hid});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      child: Column(
        children: [
          ListTile(
            leading: Icon(Icons.security),
            title: Text(uiText(context, 'Root access')),
            subtitle: Text(
              uiText(context, hid.rootAvailable ? 'Granted' : 'Required'),
            ),
          ),
          Divider(height: 1),
          ListTile(
            leading: Icon(Icons.usb),
            title: Text(uiText(context, 'USB gadget support')),
            subtitle: Text(
              uiText(context, hid.hidSupported ? 'Supported' : 'Unavailable'),
            ),
          ),
          Divider(height: 1),
          ListTile(
            leading: Icon(
              hid.sessionArmed ? Icons.lock_open : Icons.lock_outline,
            ),
            title: Text(uiText(context, 'Session')),
            subtitle: Text(
              hid.usbRestoring
                  ? (hid.message ?? uiText(context, 'Restoring USB…'))
                  : !hid.sessionArmed
                  ? uiText(context, 'Disarmed')
                  : hid.gadgetBound
                  ? uiText(context, 'Armed')
                  : (hid.message ?? uiText(context, 'HID setup pending')),
            ),
          ),
          if (hid.udcList.isNotEmpty) ...[
            Divider(height: 1),
            Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.developer_board, size: 18, color: cs.primary),
                      SizedBox(width: 8),
                      Text(
                        uiText(context, 'Available UDC Controllers'),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  ...hid.udcList.map(
                    (udc) => Padding(
                      padding: EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: cs.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              udc,
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 12,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _UdcStateCard extends ConsumerWidget {
  final HidStatus hid;

  const _UdcStateCard({required this.hid});

  IconData _getStateIcon(String state) {
    switch (state.toLowerCase()) {
      case 'configured':
        return Icons.check_circle;
      case 'not attached':
        return Icons.usb_off;
      case 'attached':
      case 'powered':
      case 'default':
      case 'addressed':
        return Icons.sync;
      default:
        return Icons.help_outline;
    }
  }

  Color _getStateColor(BuildContext context, String state) {
    final cs = Theme.of(context).colorScheme;
    switch (state.toLowerCase()) {
      case 'configured':
        return cs.success;
      case 'not attached':
        return cs.error;
      case 'attached':
      case 'powered':
      case 'default':
      case 'addressed':
        return cs.warning;
      default:
        return cs.onSurfaceVariant;
    }
  }

  String _getStateDescription(BuildContext context, String state) {
    switch (state.toLowerCase()) {
      case 'configured':
        return uiText(
          context,
          'Host has enumerated the device. Ready for HID communication.',
        );
      case 'not attached':
        return uiText(
          context,
          'No USB cable connected or host is powered off.',
        );
      case 'attached':
        return uiText(
          context,
          'USB cable connected, waiting for power negotiation.',
        );
      case 'powered':
        return uiText(context, 'Device is powered, waiting for enumeration.');
      case 'default':
        return uiText(
          context,
          'Enumeration started, device is being configured.',
        );
      case 'addressed':
        return uiText(
          context,
          'Device has been addressed by host, configuration in progress.',
        );
      default:
        return uiText(context, 'Unknown UDC state: $state');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final state = hid.udcState!;
    final stateColor = _getStateColor(context, state);
    final host = ref.watch(hostOsControllerProvider);

    return Card(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: stateColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: stateColor.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Row(
                children: [
                  Icon(_getStateIcon(state), size: 32, color: stateColor),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.toUpperCase(),
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                            color: stateColor,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          _getStateDescription(context, state),
                          style: TextStyle(
                            fontSize: 13,
                            color: cs.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                        if (hid.sessionArmed && hid.pcConnected) ...[
                          SizedBox(height: 6),
                          HostOsLabel(
                            diagnostic: host,
                            showTitle: true,
                            detecting: hid.isDetectingHostOs,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 16, color: cs.primary),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      uiText(context, 'USB status refreshes automatically.'),
                      style: TextStyle(
                        fontSize: 11,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeviceInfoCard extends StatelessWidget {
  final DeviceSnapshot snapshot;
  final Function(String, String) onCopy;

  const _DeviceInfoCard({required this.snapshot, required this.onCopy});

  @override
  Widget build(BuildContext context) {
    final info = snapshot.asMap();
    final entries = info.entries.toList();

    return Card(
      child: Column(
        children: [
          for (int i = 0; i < entries.length; i++) ...[
            _InfoRow(
              label: entries[i].key,
              value: entries[i].value ?? uiText(context, 'N/A'),
              onCopy: () => onCopy(entries[i].value ?? '', entries[i].key),
            ),
            if (i != entries.length - 1) Divider(height: 1),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onCopy;

  const _InfoRow({
    required this.label,
    required this.value,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onCopy,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: Text(
                label,
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              flex: 3,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      value,
                      style: TextStyle(
                        fontSize: 13,
                        color: cs.onSurfaceVariant,
                        fontFamily: value.length > 20 ? 'monospace' : null,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.copy, size: 14, color: cs.onSurfaceVariant),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DiagnosticsCard extends StatefulWidget {
  final Map<String, dynamic> diagnostics;

  const _DiagnosticsCard({required this.diagnostics});

  @override
  State<_DiagnosticsCard> createState() => _DiagnosticsCardState();
}

class _DiagnosticsCardState extends State<_DiagnosticsCard> {
  bool _kernelExpanded = false;
  bool _pathsExpanded = false;
  bool _rawExpanded = false;

  Map<String, dynamic>? _castMap(dynamic value) {
    if (value == null) return null;
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), v));
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final kernelConfig = _castMap(widget.diagnostics['kernelConfig']);
    final paths = _castMap(widget.diagnostics['paths']);
    final rootId = widget.diagnostics['rootId']?.toString();
    final udcList =
        (widget.diagnostics['udcList'] as List<dynamic>?)?.cast<String>() ?? [];
    final configfsBases =
        (widget.diagnostics['configfsBases'] as List<dynamic>?)
            ?.cast<String>() ??
        [];
    final existingGadgets =
        (widget.diagnostics['existingGadgetsInConfig'] as List<dynamic>?)
            ?.cast<String>() ??
        [];
    final rawLines =
        (widget.diagnostics['kernelConfigRawFirstLines'] as List<dynamic>?)
            ?.cast<String>() ??
        [];

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (rootId != null) ...[
              _DiagnosticItem(
                icon: Icons.admin_panel_settings,
                label: uiText(context, 'Root Shell ID'),
                value: rootId,
                isMonospace: true,
              ),
              SizedBox(height: 16),
            ],
            if (udcList.isNotEmpty) ...[
              _DiagnosticList(
                icon: Icons.developer_board,
                label: uiText(context, 'UDC Controllers'),
                items: udcList,
              ),
              SizedBox(height: 16),
            ],
            if (configfsBases.isNotEmpty) ...[
              _DiagnosticList(
                icon: Icons.folder_open,
                label: uiText(context, 'ConfigFS Mount Points'),
                items: configfsBases,
              ),
              SizedBox(height: 16),
            ],
            if (existingGadgets.isNotEmpty) ...[
              _DiagnosticList(
                icon: Icons.usb,
                label: uiText(context, 'Active Gadget Directories'),
                items: existingGadgets,
              ),
              SizedBox(height: 16),
            ],
            if (kernelConfig != null && kernelConfig.isNotEmpty) ...[
              _ExpandableSection(
                title: uiText(
                  context,
                  'Kernel Config Flags (${kernelConfig.length})',
                ),
                icon: Icons.settings_system_daydream,
                isExpanded: _kernelExpanded,
                onToggle: () =>
                    setState(() => _kernelExpanded = !_kernelExpanded),
                child: Column(
                  children: kernelConfig.entries.map((entry) {
                    return _KernelConfigRow(
                      configKey: entry.key,
                      value: entry.value.toString(),
                    );
                  }).toList(),
                ),
              ),
              SizedBox(height: 16),
            ],
            if (paths != null && paths.isNotEmpty) ...[
              _ExpandableSection(
                title: uiText(context, 'System Paths'),
                icon: Icons.folder_special,
                isExpanded: _pathsExpanded,
                onToggle: () =>
                    setState(() => _pathsExpanded = !_pathsExpanded),
                child: Column(
                  children: paths.entries.map((entry) {
                    return _PathRow(
                      label: entry.key,
                      path: entry.value.toString(),
                    );
                  }).toList(),
                ),
              ),
              SizedBox(height: 16),
            ],
            if (rawLines.isNotEmpty) ...[
              _ExpandableSection(
                title: uiText(
                  context,
                  'Raw Kernel Config (${rawLines.length} lines)',
                ),
                icon: Icons.code,
                isExpanded: _rawExpanded,
                onToggle: () => setState(() => _rawExpanded = !_rawExpanded),
                child: Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: rawLines.map((line) {
                      return Padding(
                        padding: EdgeInsets.only(bottom: 4),
                        child: Text(
                          line,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 10,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DiagnosticItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isMonospace;

  const _DiagnosticItem({
    required this.icon,
    required this.label,
    required this.value,
    this.isMonospace = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: cs.primary),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
              ),
              SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontFamily: isMonospace ? 'monospace' : null,
                  fontSize: 12,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DiagnosticList extends StatelessWidget {
  final IconData icon;
  final String label;
  final List<String> items;

  const _DiagnosticList({
    required this.icon,
    required this.label,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: cs.primary),
            SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
            ),
          ],
        ),
        SizedBox(height: 8),
        ...items.map(
          (item) => Padding(
            padding: EdgeInsets.only(left: 30, bottom: 4),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color: cs.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ExpandableSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isExpanded;
  final VoidCallback onToggle;
  final Widget child;

  const _ExpandableSection({
    required this.title,
    required this.icon,
    required this.isExpanded,
    required this.onToggle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onToggle,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Icon(icon, size: 18, color: cs.primary),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                ),
                Icon(
                  isExpanded ? Icons.expand_less : Icons.expand_more,
                  color: cs.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
        if (isExpanded) ...[
          SizedBox(height: 12),
          Container(
            constraints: BoxConstraints(maxHeight: 300),
            child: SingleChildScrollView(child: child),
          ),
        ],
      ],
    );
  }
}

class _KernelConfigRow extends StatelessWidget {
  final String configKey;
  final String value;

  const _KernelConfigRow({required this.configKey, required this.value});

  Color _getValueColor(BuildContext context, String value) {
    final cs = Theme.of(context).colorScheme;
    final lower = value.toLowerCase();
    if (lower == 'yes' || lower == 'y' || lower == 'module' || lower == 'm') {
      return cs.success;
    }
    if (lower == 'not set' || lower == 'no' || lower == 'n') {
      return cs.error;
    }
    return cs.onSurfaceVariant;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final valueColor = _getValueColor(context, value);

    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Container(
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Text(
                configKey,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: Text(
                value,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  color: valueColor,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PathRow extends StatelessWidget {
  final String label;
  final String path;

  const _PathRow({required this.label, required this.path});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
          ),
          SizedBox(height: 4),
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                Icon(Icons.folder, size: 14, color: cs.primary),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    path,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 10,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CompatibilityCard extends StatelessWidget {
  final bool isPhysical;

  const _CompatibilityCard({required this.isPhysical});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      color: isPhysical
          ? cs.primaryContainer.withOpacity(0.3)
          : cs.errorContainer.withOpacity(0.3),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isPhysical ? Icons.check_circle : Icons.warning_amber_rounded,
                  color: isPhysical ? cs.primary : cs.error,
                  size: 24,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    uiText(
                      context,
                      isPhysical
                          ? 'Physical Device Detected'
                          : 'Emulator Detected',
                    ),
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                      color: isPhysical
                          ? cs.onPrimaryContainer
                          : cs.onErrorContainer,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Text(
              isPhysical
                  ? uiText(
                      context,
                      'This is a physical device - the recommended environment for USB gadget operations. All HID features should work as expected.',
                    )
                  : uiText(
                      context,
                      'This appears to be an emulator. Emulators typically cannot validate USB gadget/ConfigFS behavior. Use a physical rooted device for real HID operations.',
                    ),
              style: TextStyle(
                fontSize: 13,
                color: isPhysical
                    ? cs.onPrimaryContainer.withOpacity(0.9)
                    : cs.onErrorContainer.withOpacity(0.9),
                height: 1.5,
              ),
            ),
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cs.surface.withOpacity(0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.checklist, size: 16, color: cs.primary),
                      SizedBox(width: 8),
                      Text(
                        uiText(context, 'Requirements for Real HID'),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  _RequirementBullet(
                    icon: Icons.security,
                    text: uiText(
                      context,
                      'Root access (Magisk, KernelSU, or SuperSU)',
                    ),
                  ),
                  SizedBox(height: 6),
                  _RequirementBullet(
                    icon: Icons.usb,
                    text: uiText(
                      context,
                      'USB gadget / ConfigFS kernel support',
                    ),
                  ),
                  SizedBox(height: 6),
                  _RequirementBullet(
                    icon: Icons.cable,
                    text: uiText(context, 'USB OTG cable or USB-C data cable'),
                  ),
                  SizedBox(height: 6),
                  _RequirementBullet(
                    icon: Icons.computer,
                    text: uiText(context, 'Target host with USB HID support'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequirementBullet extends StatelessWidget {
  final IconData icon;
  final String text;

  const _RequirementBullet({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: cs.primary),
        SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: cs.onSurfaceVariant,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionTitle({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: cs.primaryContainer.withOpacity(0.5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 20, color: cs.primary),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String error;

  const _ErrorView({required this.error});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 64, color: cs.error),
            SizedBox(height: 16),
            Text(
              uiText(context, 'Failed to Load Device Info'),
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String error;

  const _ErrorCard({required this.error});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      color: cs.errorContainer.withOpacity(0.3),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: cs.error),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    uiText(context, 'Failed to Load Diagnostics'),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: cs.onErrorContainer,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    error,
                    style: TextStyle(
                      fontSize: 12,
                      color: cs.onErrorContainer.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
