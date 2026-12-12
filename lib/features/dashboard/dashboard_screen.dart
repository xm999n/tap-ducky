import '../../l10n/ui_localized_text.dart';

import 'dart:async';

import '../../l10n/app_localizations.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../data/models/payload.dart';
import '../../data/models/usb_restore_phase.dart';
import '../../state/controllers/app_settings_controller.dart';
import '../../state/controllers/execution_controller.dart';
import '../../state/controllers/run_observation_controller.dart';
import '../../widgets/run_status_text.dart';
import '../../state/controllers/hid_status_controller.dart';
import '../../state/controllers/host_os_controller.dart';
import '../../state/controllers/payloads_controller.dart';
import '../../state/controllers/scheduler_controller.dart';
import '../../state/controllers/storage_loot_controller.dart';
import '../storage/loot_preview.dart';
import '../../widgets/section_header.dart';
import '../../widgets/host_os_label.dart';
import '../../widgets/arm_profile_sheet.dart';
import '../../widgets/root_required_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  Future<void> _armIfNeeded(WidgetRef ref) async {
    final hid = ref.read(hidStatusControllerProvider);
    if (hid.sessionArmed || hid.usbRestoring) return;

    final s = ref.read(appSettingsControllerProvider).value;
    final lastType = (s?.lastProfileType ?? 'usb').toLowerCase();

    final controller = ref.read(hidStatusControllerProvider.notifier);
    if (lastType == 'bluetooth' ||
        lastType == 'bluetoothle' ||
        lastType == 'ble' ||
        lastType == 'ble_hid') {
      await controller.activateBle();
    } else {
      await controller.activateComposite();
    }
  }

  Future<void> _runRecentPayload(WidgetRef ref, Payload payload) async {
    final exec = ref.read(executionControllerProvider);
    if (exec.isRunning) return;

    await _armIfNeeded(ref);

    final hidNow = ref.read(hidStatusControllerProvider);
    if (!hidNow.sessionArmed) return;

    await ref
        .read(executionControllerProvider.notifier)
        .runPayload(payload, <String, String>{});
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hid = ref.watch(hidStatusControllerProvider);
    final payloadsAsync = ref.watch(payloadsControllerProvider);
    final exec = ref.watch(executionControllerProvider);

    if (hid.isInitializing) {
      return Scaffold(
        appBar: AppBar(title: Text('TapDucky')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 48,
                height: 48,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
              SizedBox(height: 20),
              Text(
                uiText(context, 'Checking system status...'),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (!hid.rootAvailable && !hid.usbRestoring) {
      return Scaffold(
        appBar: AppBar(
          title: Text('TapDucky'),
          actions: [
            IconButton(
              tooltip: AppLocalizations.of(context)!.deviceInfo,
              onPressed: () => context.push(DeviceRoute().location),
              icon: Icon(Icons.phone_android),
            ),
          ],
        ),
        body: SingleChildScrollView(child: RootRequiredCard()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('TapDucky'),
        actions: [
          if (exec.isRunning)
            IconButton(
              tooltip: AppLocalizations.of(context)!.panicStop,
              onPressed: () =>
                  ref.read(executionControllerProvider.notifier).panicStop(),
              icon: Icon(Icons.warning_amber_rounded),
              color: Theme.of(context).colorScheme.error,
            ),
          IconButton(
            tooltip: AppLocalizations.of(context)!.logs,
            onPressed: () => context.push(LogsRoute().location),
            icon: Icon(Icons.list_alt),
          ),
          IconButton(
            tooltip: AppLocalizations.of(context)!.device,
            onPressed: () => context.push(DeviceRoute().location),
            icon: Icon(Icons.phone_android),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(payloadsControllerProvider);
          ref.invalidate(schedulerControllerProvider);
          ref.invalidate(storageLootControllerProvider);
          await Future.delayed(Duration(milliseconds: 500));
        },
        child: ListView(
          padding: EdgeInsets.symmetric(vertical: 12),
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: _HeroStatusCard(
                hid: hid,
                exec: exec,
                onArmToggle: () => toggleUsbSession(context, ref),
                onStop: exec.isRunning
                    ? () =>
                          ref.read(executionControllerProvider.notifier).stop()
                    : null,
              ),
            ),
            SizedBox(height: 12),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: _StorageLootCard(),
            ),
            SizedBox(height: 20),
            SectionHeader(
              title: uiText(context, 'Recent payloads'),
              trailing: payloadsAsync.value?.isNotEmpty == true
                  ? TextButton(
                      onPressed: () => context.go(PayloadsRoute().location),
                      child: Text(uiText(context, 'View all')),
                    )
                  : null,
            ),
            payloadsAsync.when(
              loading: () => Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, st) => Padding(
                padding: EdgeInsets.all(20),
                child: Text(uiText(context, 'Failed to load payloads: $e')),
              ),
              data: (payloads) {
                final top = payloads.take(5).toList();
                if (top.isEmpty) {
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: _EmptyPayloadsCard(
                      onCreateTap: () =>
                          context.go('${PayloadsRoute().location}/new'),
                      onOpenStoreTap: () =>
                          context.go(PayloadsStoreRoute().location),
                    ),
                  );
                }

                return Column(
                  children: [
                    for (final p in top)
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        child: _PayloadCard(
                          payload: p,
                          onTap: () => context.go(
                            '${PayloadsRoute().location}/${p.id}/edit',
                          ),
                          onRun: exec.isRunning || hid.usbRestoring
                              ? null
                              : () {
                                  unawaited(_runRecentPayload(ref, p));
                                },
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StorageLootCard extends ConsumerWidget {
  const _StorageLootCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final snapshot = ref.watch(storageLootControllerProvider);
    var hasLoot = false;
    String subtitle;

    if (snapshot.hasError) {
      subtitle = uiText(context, 'Storage details unavailable');
    } else if (!snapshot.hasValue) {
      subtitle = uiText(context, 'Checking the storage image…');
    } else {
      final data = snapshot.requireValue;
      final storage = data.storage;
      final loot = data.loot;
      hasLoot = loot.exists && loot.sizeBytes > 0;
      final storageText = !storage.exists
          ? uiText(context, 'No storage image')
          : !storage.readable
          ? uiText(context, 'Unreadable image')
          : '${formatByteCount(storage.usedBytes)} ${uiText(context, 'of')} '
                '${formatByteCount(storage.totalBytes)} ${uiText(context, 'used')}'
                '${storage.fileCount > 0 ? ' · ${storage.fileCount} '
                          '${uiText(context, storage.fileCount == 1 ? 'file' : 'files')}' : ''}'
                '${storage.truncated ? ' · ${uiText(context, 'partial')}' : ''}';
      final lootText = hasLoot
          ? '${uiText(context, 'Loot')} ${formatByteCount(loot.sizeBytes)}'
          : uiText(context, 'No loot');
      subtitle = '$storageText · $lootText';
    }

    return Card(
      elevation: 0,
      color: cs.surfaceContainerHighest.withOpacity(0.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cs.outlineVariant.withOpacity(0.3)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push(StorageLootRoute().location),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: cs.primaryContainer.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.sd_storage_outlined,
                  color: cs.onPrimaryContainer,
                ),
              ),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            uiText(context, 'Storage & loot'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (hasLoot) ...[
                          SizedBox(width: 8),
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: cs.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroStatusCard extends ConsumerWidget {
  const _HeroStatusCard({
    required this.hid,
    required this.exec,
    required this.onArmToggle,
    required this.onStop,
  });

  final HidStatus hid;
  final ExecutionState exec;
  final VoidCallback onArmToggle;
  final VoidCallback? onStop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final subtitle = _statusDetail(context);
    final host = ref.watch(hostOsControllerProvider);
    final restorePhase =
        hid.usbRestoring && hid.usbRestorePhase == UsbRestorePhase.idle
        ? UsbRestorePhase.restoring
        : hid.usbRestorePhase;
    final restoreBlocked =
        hid.usbRestoring && (!hid.rootAvailable || !hid.hidSupported);
    final showStatusIcon =
        restorePhase == UsbRestorePhase.idle ||
        MediaQuery.textScalerOf(context).scale(16) <= 24;
    final live = ref.watch(runObservationProvider);
    final observation = live?.id == exec.executionId ? live : null;
    final showProgress =
        observation?.determinate == true && observation?.waitUntil == null;

    String statusText;
    IconData statusIcon;
    Color statusColor;

    if (restoreBlocked) {
      statusText = uiText(context, 'USB restoration paused');
      statusIcon = Icons.error_outline;
      statusColor = cs.error;
    } else if (restorePhase != UsbRestorePhase.idle) {
      statusText = switch (restorePhase) {
        UsbRestorePhase.verifying => uiText(
          context,
          'Verifying original USB settings...',
        ),
        UsbRestorePhase.waitingForUnplug ||
        UsbRestorePhase.verified ||
        UsbRestorePhase.finished => uiText(context, 'Session disarmed'),
        UsbRestorePhase.failed => uiText(context, 'USB restoration incomplete'),
        _ => uiText(context, 'Restoring original USB settings...'),
      };
      (statusIcon, statusColor) = switch (restorePhase) {
        UsbRestorePhase.waitingForUnplug ||
        UsbRestorePhase.verified ||
        UsbRestorePhase.finished => (Icons.lock_outline, cs.tertiary),
        UsbRestorePhase.failed => (Icons.error_outline, cs.error),
        _ => (Icons.settings_input_component, cs.tertiary),
      };
    } else if (!hid.rootAvailable || (!hid.hidSupported && !hid.bleSupported)) {
      statusText = uiText(context, 'System Not Ready');
      statusIcon = Icons.error_outline;
      statusColor = cs.error;
    } else if (hid.externalSession) {
      statusText = uiText(context, 'USB already enabled in another app');
      statusIcon = Icons.usb;
      statusColor = cs.tertiary;
    } else if (!hid.sessionArmed) {
      statusText = uiText(context, 'Session disarmed');
      statusIcon = Icons.lock_outline;
      statusColor = cs.tertiary;
    } else if (hid.isBleActive) {
      if (exec.isRunning) {
        statusText = uiText(context, 'Executing');
        statusIcon = Icons.play_arrow;
        statusColor = cs.primary;
      } else if (hid.bleConnected) {
        statusText = uiText(context, 'Bluetooth LE connected');
        statusIcon = Icons.bluetooth_connected;
        statusColor = cs.success;
      } else if (hid.bleAdvertising) {
        statusText = uiText(context, 'Bluetooth LE advertising');
        statusIcon = Icons.bluetooth_searching;
        statusColor = cs.tertiary;
      } else {
        statusText = uiText(context, 'Bluetooth LE idle');
        statusIcon = Icons.bluetooth_disabled;
        statusColor = cs.warning;
      }
    } else if (hid.pcConnected && (!hid.gadgetBound || !hid.deviceConnected)) {
      statusText = uiText(context, 'USB host connected · HID pending');
      statusIcon = Icons.usb;
      statusColor = cs.tertiary;
    } else if (!hid.gadgetBound || !hid.deviceConnected) {
      statusText = uiText(context, 'Armed · Waiting for host');
      statusIcon = Icons.usb;
      statusColor = cs.warning;
    } else if (exec.isRunning) {
      statusText = uiText(context, 'Executing');
      statusIcon = Icons.play_arrow;
      statusColor = cs.primary;
    } else {
      statusText = uiText(context, 'Ready');
      statusIcon = Icons.usb;
      statusColor = cs.success;
    }

    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                if (showStatusIcon) ...[
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(statusIcon, size: 32, color: statusColor),
                  ),
                  SizedBox(width: 16),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        liveRegion: restorePhase != UsbRestorePhase.idle,
                        child: Text(
                          statusText,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (subtitle != null) ...[
                        SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                      if (hid.sessionArmed && hid.pcConnected) ...[
                        SizedBox(height: 4),
                        HostOsLabel(
                          diagnostic: host,
                          showTitle: true,
                          detecting: hid.isDetectingHostOs,
                          detectionAvailable: hid.hostOsDetectionAvailable,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (exec.isRunning) ...[
              SizedBox(height: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Text(
                          exec.payloadName ?? uiText(context, 'Running'),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (showProgress) ...[
                        SizedBox(width: 12),
                        Text(
                          '${(exec.progress * 100).round()}%',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: cs.primary,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (showProgress) ...[
                    SizedBox(height: 8),
                    LinearProgressIndicator(value: exec.progress),
                  ],
                  SizedBox(height: 4),
                  RunStatusText(
                    status: exec.status,
                    observation: observation,
                    style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ],
            if (restoreBlocked || restorePhase == UsbRestorePhase.failed) ...[
              SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: [
                  if (restoreBlocked)
                    FilledButton(
                      onPressed: () => ref.invalidate(hidStatusProvider),
                      child: Text(uiText(context, 'Recheck device')),
                    )
                  else if (hid.rootAvailable && hid.hidSupported)
                    FilledButton(
                      onPressed: () => _retryRestoration(context, ref),
                      child: Text(uiText(context, 'Retry restoration')),
                    ),
                  TextButton(
                    onPressed: () => _showRestorationDetails(context),
                    child: Text(uiText(context, 'Details')),
                  ),
                ],
              ),
            ],
            if (!hid.usbRestoring || exec.isRunning) ...[
              SizedBox(height: 16),
              Row(
                children: [
                  if (!hid.usbRestoring)
                    Expanded(
                      child: FilledButton.icon(
                        onPressed:
                            hid.rootAvailable &&
                                (hid.hidSupported || hid.bleSupported) &&
                                !hid.externalSession
                            ? onArmToggle
                            : null,
                        icon: Icon(
                          hid.sessionArmed
                              ? (hid.isBleActive ? Icons.bluetooth : Icons.usb)
                              : Icons.lock_outline,
                        ),
                        label: Text(
                          uiText(
                            context,
                            hid.externalSession
                                ? 'In use'
                                : hid.sessionArmed
                                ? 'Disarm'
                                : 'Arm Session',
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  if (exec.isRunning) ...[
                    if (!hid.usbRestoring) SizedBox(width: 12),
                    FilledButton.icon(
                      onPressed: onStop,
                      icon: Icon(Icons.stop),
                      label: Text(AppLocalizations.of(context)!.stop),
                      style: FilledButton.styleFrom(
                        backgroundColor: cs.error,
                        foregroundColor: cs.onError,
                        padding: EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 20,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  String? _statusDetail(BuildContext context) {
    if (hid.usbRestoring && !hid.rootAvailable) {
      return uiText(
        context,
        'Grant TapDucky root access, then recheck the device.',
      );
    }
    if (hid.usbRestoring && !hid.hidSupported) {
      return uiText(
        context,
        'Android cannot access USB gadget support. Recheck once it is available.',
      );
    }
    if (hid.usbRestorePhase == UsbRestorePhase.waitingForUnplug) {
      return uiText(
        context,
        'USB cleanup is deferred while the cable is connected.',
      );
    }
    if (hid.usbRestorePhase == UsbRestorePhase.finished ||
        hid.usbRestorePhase == UsbRestorePhase.verified) {
      return null;
    }
    if (!hid.rootAvailable) return uiText(context, 'Root access required');
    if (hid.isBleActive) {
      if (hid.bleConnected) {
        final name =
            hid.bleDeviceName ?? uiText(context, 'Bluetooth LE connected');
        return hid.bleReady ? name : '$name · waiting for reports';
      }
      if (hid.bleAdvertising) return uiText(context, 'Pair from your host');
      return hid.bleError ?? uiText(context, 'Bluetooth LE is not advertising');
    }
    if (!hid.hidSupported)
      return uiText(context, 'USB gadget support required');
    if (hid.usbRestorePhase == UsbRestorePhase.failed) {
      return hid.pcConnected
          ? uiText(context, 'Unplug the cable, then retry restoration.')
          : uiText(context, 'Retry to restore the saved USB settings.');
    }
    if (hid.usbRestoring) return null;
    final message = hid.message;
    if (message != null && message.isNotEmpty) return message;
    if (!hid.sessionArmed || exec.isRunning) return null;
    final profile = hid.activeProfileType;
    return profile == null ? null : GadgetProfileType.fromName(profile).label;
  }

  Future<void> _retryRestoration(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(hidStatusControllerProvider.notifier).deactivate();
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(uiText(context, 'Could not retry USB restoration')),
        ),
      );
    }
  }

  Future<void> _showRestorationDetails(BuildContext context) =>
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(uiText(context, 'USB restoration details')),
          content: SingleChildScrollView(
            child: SelectableText(
              hid.message ?? uiText(context, 'Android reported no details.'),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(uiText(context, 'Close')),
            ),
          ],
        ),
      );
}

class _PayloadCard extends StatelessWidget {
  const _PayloadCard({
    required this.payload,
    required this.onTap,
    required this.onRun,
  });

  final Payload payload;
  final VoidCallback onTap;
  final VoidCallback? onRun;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  payload.isBuiltin ? Icons.lock : Icons.code,
                  color: cs.onPrimaryContainer,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      payload.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (payload.description.isNotEmpty) ...[
                      SizedBox(height: 4),
                      Text(
                        payload.description,
                        style: TextStyle(
                          fontSize: 13,
                          color: cs.onSurfaceVariant,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (payload.tags.isNotEmpty) ...[
                      SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: payload.tags.take(3).map<Widget>((tag) {
                          return Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: cs.secondaryContainer,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              tag,
                              style: TextStyle(
                                fontSize: 11,
                                color: cs.onSecondaryContainer,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: 12),
              IconButton.filledTonal(
                onPressed: onRun,
                icon: Icon(Icons.play_arrow),
                tooltip: AppLocalizations.of(context)!.run,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyPayloadsCard extends StatelessWidget {
  const _EmptyPayloadsCard({
    required this.onCreateTap,
    required this.onOpenStoreTap,
  });

  final VoidCallback onCreateTap;
  final VoidCallback onOpenStoreTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 48,
              color: cs.onSurfaceVariant,
            ),
            SizedBox(height: 12),
            Text(
              uiText(context, 'No payloads yet'),
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onCreateTap,
              icon: Icon(Icons.add),
              label: Text(AppLocalizations.of(context)!.createPayload),
            ),
            SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: onOpenStoreTap,
              icon: Icon(Icons.cloud_download),
              label: Text(uiText(context, 'Browse store')),
            ),
          ],
        ),
      ),
    );
  }
}
