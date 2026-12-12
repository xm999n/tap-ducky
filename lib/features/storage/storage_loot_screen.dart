import '../../l10n/ui_localized_text.dart';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/theme.dart';
import '../../data/models/storage_image_size.dart';
import '../../data/services/storage_loot_service.dart';
import '../../state/controllers/storage_loot_controller.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../settings/widgets/section_card.dart';
import 'loot_preview.dart';

class StorageLootScreen extends ConsumerStatefulWidget {
  const StorageLootScreen({super.key});

  @override
  ConsumerState<StorageLootScreen> createState() => _StorageLootScreenState();
}

class _StorageLootScreenState extends ConsumerState<StorageLootScreen> {
  static final DateFormat _timestampFormat = DateFormat('yyyy-MM-dd HH:mm');

  LootViewMode _lootMode = LootViewMode.hex;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final current = ref.read(storageLootControllerProvider);
      if (current.hasValue || current.hasError) {
        ref.read(storageLootControllerProvider.notifier).refresh(silent: true);
      }
    });
  }

  Future<void> _refresh() =>
      ref.read(storageLootControllerProvider.notifier).refresh();

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(uiText(context, message)),
        duration: Duration(seconds: 3),
      ),
    );
  }

  Future<void> _shareStorageEntry(StorageEntry entry) async {
    setState(() => _busy = true);
    try {
      final path = await ref
          .read(storageLootControllerProvider.notifier)
          .exportStorageFile(entry.path);
      if (!mounted) return;
      if (path == null) {
        _showMessage(uiText(context, 'Could not export ${entry.name}'));
        return;
      }
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(path)],
          subject: uiText(context, 'TapDucky storage: ${entry.name}'),
        ),
      );
    } catch (error) {
      _showMessage(uiText(context, 'Share failed: $error'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _shareLoot(LootOverview loot) async {
    setState(() => _busy = true);
    try {
      final path = await ref
          .read(storageLootControllerProvider.notifier)
          .exportLoot();
      if (!mounted) return;
      if (path == null) {
        _showMessage(uiText(context, 'Could not export loot.bin'));
        return;
      }
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(path)],
          subject: uiText(context, 'TapDucky loot'),
        ),
      );
    } catch (error) {
      _showMessage(uiText(context, 'Share failed: $error'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _formatStorageImage() async {
    final storage = ref.read(storageLootControllerProvider).value?.storage;
    final exists = storage?.exists ?? false;
    final configured =
        storage?.configuredSizeBytes ?? defaultStorageImageSizeBytes;
    final sizeText = formatByteCount(configured);
    final confirmed = await showConfirmDialog(
      context,
      title: uiText(
        context,
        exists ? 'Format storage image?' : 'Create storage image?',
      ),
      message: exists
          ? uiText(
              context,
              'Erases all files and recreates the image as $sizeText.',
            )
          : uiText(context, 'Creates a $sizeText FAT16 image.'),
      confirmLabel: uiText(context, exists ? 'Format' : 'Create'),
      dangerous: exists,
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
    try {
      final formatted = await ref
          .read(storageLootControllerProvider.notifier)
          .resetStorageImage();
      _showMessage(
        formatted
            ? (exists ? 'Storage image formatted' : 'Storage image created')
            : 'Could not format the storage image',
      );
    } catch (error) {
      _showMessage(
        uiText(context, 'Could not format the storage image: $error'),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _clearLoot() async {
    final confirmed = await showConfirmDialog(
      context,
      title: uiText(context, 'Clear loot?'),
      message: uiText(context, 'Deletes loot.bin.'),
      confirmLabel: uiText(context, 'Clear'),
      dangerous: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
    try {
      final cleared = await ref
          .read(storageLootControllerProvider.notifier)
          .clearLoot();
      _showMessage(
        uiText(context, cleared ? 'Loot cleared' : 'Could not clear loot.bin'),
      );
    } catch (error) {
      _showMessage(uiText(context, 'Could not clear loot.bin: $error'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = ref.watch(storageLootControllerProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(uiText(context, 'Storage & loot')),
        actions: [
          IconButton(
            tooltip: uiText(context, 'Refresh'),
            onPressed: _busy ? null : _refresh,
            icon: Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            snapshot.when(
              data: (data) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _StorageCard(
                    storage: data.storage,
                    busy: _busy,
                    timestampFormat: _timestampFormat,
                    onShareEntry: _shareStorageEntry,
                    onFormat: _formatStorageImage,
                  ),
                  SizedBox(height: 20),
                  _LootCard(
                    loot: data.loot,
                    mode: _lootMode,
                    busy: _busy,
                    timestampFormat: _timestampFormat,
                    onModeChanged: (mode) => setState(() => _lootMode = mode),
                    onShare: () => _shareLoot(data.loot),
                    onClear: _clearLoot,
                  ),
                ],
              ),
              loading: () => Padding(
                padding: EdgeInsets.symmetric(vertical: 96),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, stackTrace) => EmptyState(
                icon: Icons.error_outline,
                title: uiText(context, 'Could not read storage'),
                subtitle: '$error',
                action: FilledButton.icon(
                  onPressed: _refresh,
                  icon: Icon(Icons.refresh),
                  label: Text(uiText(context, 'Retry')),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StorageCard extends StatelessWidget {
  const _StorageCard({
    required this.storage,
    required this.busy,
    required this.timestampFormat,
    required this.onShareEntry,
    required this.onFormat,
  });

  final StorageOverview storage;
  final bool busy;
  final DateFormat timestampFormat;
  final Future<void> Function(StorageEntry) onShareEntry;
  final Future<void> Function() onFormat;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final canFormat = !busy && !storage.attached && !storage.executionActive;
    final statusColor = storage.attached
        ? cs.tertiary
        : storage.exists
        ? (storage.readable ? cs.success : cs.error)
        : cs.outline;
    final statusText = uiText(
      context,
      storage.attached
          ? 'In use by the host'
          : storage.exists
          ? (storage.readable ? 'Ready' : 'Unreadable image')
          : 'Not created',
    );

    return SectionCard(
      title: uiText(context, 'USB storage image'),
      leading: Icon(Icons.sd_storage_outlined),
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, 4, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _StatusDot(color: statusColor),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    statusText,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                if (storage.exists && storage.readable)
                  Text(
                    formatByteCount(storage.totalBytes),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
            if (!storage.exists)
              _StorageEmptyState(enabled: canFormat, onFormat: onFormat)
            else if (!storage.readable) ...[
              Padding(
                padding: EdgeInsets.only(top: 12),
                child: Text(uiText(context, "Can't read this image.")),
              ),
              SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: canFormat ? onFormat : null,
                  icon: Icon(Icons.delete_sweep_outlined),
                  label: Text(uiText(context, 'Format image')),
                ),
              ),
            ] else ...[
              SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: storage.usedFraction,
                  minHeight: 8,
                ),
              ),
              SizedBox(height: 6),
              Text(
                uiText(
                  context,
                  '${formatByteCount(storage.usedBytes)} used · '
                  '${formatByteCount(storage.freeBytes)} free · '
                  '${storage.fileCount} ${storage.fileCount == 1 ? 'file' : 'files'}'
                  '${storage.truncated ? ' · partial' : ''}',
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (storage.executionActive) ...[
                SizedBox(height: 10),
                _InfoBanner(
                  icon: Icons.play_circle_outline,
                  text: uiText(context, 'A script is running.'),
                ),
              ],
              if (storage.totalBytes != storage.configuredSizeBytes) ...[
                SizedBox(height: 10),
                _InfoBanner(
                  icon: Icons.straighten,
                  text: uiText(
                    context,
                    'Configured size: '
                    '${formatByteCount(storage.configuredSizeBytes)} · '
                    'format to apply.',
                  ),
                ),
              ],
              SizedBox(height: 4),
              if (storage.entries.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    uiText(context, 'No files.'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                )
              else
                for (final entry in storage.entries.take(100))
                  _StorageEntryTile(
                    entry: entry,
                    timestampFormat: timestampFormat,
                    onShare: busy || entry.directory
                        ? null
                        : () => onShareEntry(entry),
                  ),
              if (storage.entries.length > 100)
                Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text(
                    uiText(
                      context,
                      storage.truncated
                          ? 'Showing 100 entries; listing capped.'
                          : '…and ${storage.entries.length - 100} more entries.',
                    ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              Divider(height: 24),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: canFormat ? onFormat : null,
                  icon: Icon(Icons.delete_sweep_outlined),
                  label: Text(
                    uiText(
                      context,
                      storage.exists ? 'Format image' : 'Create image',
                    ),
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

class _StorageEmptyState extends StatelessWidget {
  const _StorageEmptyState({required this.enabled, required this.onFormat});

  final bool enabled;
  final Future<void> Function() onFormat;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(uiText(context, 'No image yet.')),
          SizedBox(height: 12),
          FilledButton.icon(
            onPressed: enabled ? onFormat : null,
            icon: Icon(Icons.add),
            label: Text(uiText(context, 'Create image')),
          ),
        ],
      ),
    );
  }
}

class _StorageEntryTile extends StatelessWidget {
  const _StorageEntryTile({
    required this.entry,
    required this.timestampFormat,
    required this.onShare,
  });

  final StorageEntry entry;
  final DateFormat timestampFormat;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final details = <String>[
      entry.directory
          ? uiText(context, 'Folder')
          : formatByteCount(entry.sizeBytes),
      if (entry.modified != null) timestampFormat.format(entry.modified!),
    ];
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        entry.directory
            ? Icons.folder_outlined
            : Icons.insert_drive_file_outlined,
      ),
      title: Text(entry.path, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(details.join(' · ')),
      trailing: onShare == null
          ? null
          : IconButton(
              tooltip: uiText(context, 'Share file'),
              onPressed: onShare,
              icon: Icon(Icons.ios_share),
            ),
    );
  }
}

class _LootCard extends StatelessWidget {
  const _LootCard({
    required this.loot,
    required this.mode,
    required this.busy,
    required this.timestampFormat,
    required this.onModeChanged,
    required this.onShare,
    required this.onClear,
  });

  final LootOverview loot;
  final LootViewMode mode;
  final bool busy;
  final DateFormat timestampFormat;
  final ValueChanged<LootViewMode> onModeChanged;
  final Future<void> Function() onShare;
  final Future<void> Function() onClear;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final statusColor = loot.exists ? cs.primary : cs.outline;
    return SectionCard(
      title: uiText(context, 'Loot'),
      leading: Icon(Icons.inventory_2_outlined),
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, 4, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _StatusDot(color: statusColor),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    loot.exists ? 'loot.bin' : uiText(context, 'No loot yet'),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                if (loot.exists)
                  Text(
                    formatByteCount(loot.sizeBytes),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
            if (loot.exists && loot.modified != null)
              Padding(
                padding: EdgeInsets.only(top: 2, left: 18),
                child: Text(
                  uiText(
                    context,
                    'Updated ${timestampFormat.format(loot.modified!)}',
                  ),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            if (loot.exists) ...[
              if (loot.preview.isEmpty)
                Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text(
                    loot.sizeBytes == 0
                        ? uiText(context, 'loot.bin is empty.')
                        : uiText(
                            context,
                            'Could not read a preview of loot.bin.',
                          ),
                  ),
                )
              else ...[
                SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SegmentedButton<LootViewMode>(
                    segments: [
                      ButtonSegment(
                        value: LootViewMode.hex,
                        label: Text(uiText(context, 'Hex')),
                      ),
                      ButtonSegment(
                        value: LootViewMode.ascii,
                        label: Text(uiText(context, 'ASCII')),
                      ),
                      ButtonSegment(
                        value: LootViewMode.utf16,
                        label: Text(uiText(context, 'UTF-16LE')),
                      ),
                    ],
                    selected: {mode},
                    showSelectedIcon: false,
                    onSelectionChanged: (selection) =>
                        onModeChanged(selection.first),
                  ),
                ),
                SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  constraints: BoxConstraints(maxHeight: 220),
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: cs.outlineVariant.withOpacity(0.5),
                    ),
                  ),
                  child: SingleChildScrollView(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SelectableText(
                        formatLootPreview(loot.preview, mode),
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ),
                ),
                if (loot.previewTruncated)
                  Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text(
                      uiText(
                        context,
                        'Showing the first ${formatByteCount(loot.preview.length)} '
                        'of ${formatByteCount(loot.sizeBytes)}.',
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
              ],
              if (loot.reflectionActive) ...[
                SizedBox(height: 10),
                _InfoBanner(
                  icon: Icons.keyboard,
                  text: uiText(context, 'Reflection is active.'),
                ),
              ],
              SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  FilledButton.tonalIcon(
                    onPressed: busy ? null : onShare,
                    icon: Icon(Icons.ios_share),
                    label: Text(uiText(context, 'Share')),
                  ),
                  TextButton.icon(
                    onPressed: busy || loot.reflectionActive ? null : onClear,
                    style: TextButton.styleFrom(foregroundColor: cs.error),
                    icon: Icon(Icons.delete_outline),
                    label: Text(uiText(context, 'Clear')),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: cs.tertiaryContainer.withOpacity(0.45),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: cs.onTertiaryContainer),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: cs.onTertiaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
