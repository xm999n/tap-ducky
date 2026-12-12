import '../../l10n/ui_localized_text.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/execution_group.dart';
import '../../data/models/execution_outcome.dart';
import '../../data/models/log_entry.dart';
import '../../state/controllers/execution_controller.dart';
import '../../state/controllers/logs_controller.dart';
import '../../state/controllers/run_observation_controller.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/configuration_page.dart';
import 'run_recording_screen.dart';

class ExecutionHistoryScreen extends ConsumerWidget {
  const ExecutionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(logsControllerProvider);
    final recordings = ref.watch(runRecordingsProvider).value;
    final activeId = ref.watch(
      executionControllerProvider.select(
        (state) => state.isRunning ? state.executionId : null,
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(uiText(context, 'Execution History')),
        actions: [
          IconButton(
            tooltip: uiText(context, 'Clear all'),
            onPressed: () async {
              final ok = await _showClearConfirmation(context);
              if (ok) {
                await ref.read(logsControllerProvider.notifier).clear();
              }
            },
            icon: Icon(Icons.delete_sweep),
          ),
        ],
      ),
      body: logsAsync.when(
        loading: () => Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Theme.of(context).colorScheme.error,
                ),
                SizedBox(height: 16),
                Text(
                  uiText(context, 'Failed to load history'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                SizedBox(height: 8),
                Text(uiText(context, '$e'), textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
        data: (logs) {
          final groups = ExecutionGroup.fromLogs(logs);

          if (groups.isEmpty) {
            return EmptyState(
              title: uiText(context, 'No execution history'),
              subtitle: uiText(
                context,
                'Run a payload to see execution history here.',
              ),
              icon: Icons.history,
            );
          }

          return Column(
            children: [
              _StatisticsBar(groups: groups),
              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  itemCount: groups.length,
                  separatorBuilder: (_, __) => Divider(height: 1, indent: 72),
                  itemBuilder: (context, i) => _ExecutionGroupTile(
                    key: ValueKey(groups[i].executionId),
                    group: groups[i],
                    isRunning: groups[i].executionId == activeId,
                    hasRecording:
                        recordings?.containsKey(groups[i].executionId) ?? false,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<bool> _showClearConfirmation(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(uiText(context, 'Clear execution history')),
        content: Text(
          uiText(
            context,
            'This will delete all execution logs. This cannot be undone.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(uiText(context, 'Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(uiText(context, 'Clear')),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}

class _StatisticsBar extends StatelessWidget {
  const _StatisticsBar({required this.groups});

  final List<ExecutionGroup> groups;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    final total = groups.length;
    final successful = groups
        .where((g) => g.outcome == ExecutionOutcome.completed)
        .length;
    final failed = groups
        .where((g) => g.outcome == ExecutionOutcome.failed)
        .length;
    final last24h = ExecutionGroup.countRecent(groups, Duration(hours: 24));

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        border: Border(bottom: BorderSide(color: cs.outlineVariant)),
      ),
      child: Row(
        children: [
          _StatChip(
            icon: Icons.history,
            label: uiText(context, 'Total'),
            value: '$total',
            color: cs.primary,
          ),
          SizedBox(width: 12),
          _StatChip(
            icon: Icons.check_circle,
            label: uiText(context, 'Completed'),
            value: '$successful',
            color: cs.primary,
          ),
          SizedBox(width: 12),
          _StatChip(
            icon: Icons.error,
            label: uiText(context, 'Failed'),
            value: '$failed',
            color: cs.error,
          ),
          SizedBox(width: 12),
          _StatChip(
            icon: Icons.access_time,
            label: uiText(context, '24h'),
            value: '$last24h',
            color: cs.tertiary,
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: color),
            SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            Text(label, style: TextStyle(fontSize: 10, color: color)),
          ],
        ),
      ),
    );
  }
}

class _ExecutionGroupTile extends StatefulWidget {
  const _ExecutionGroupTile({
    super.key,
    required this.group,
    required this.isRunning,
    required this.hasRecording,
  });

  final ExecutionGroup group;
  final bool isRunning;
  final bool hasRecording;

  @override
  State<_ExecutionGroupTile> createState() => _ExecutionGroupTileState();
}

class _ExecutionGroupTileState extends State<_ExecutionGroupTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final g = widget.group;
    final (icon, containerColor, iconColor) = switch (g.outcome) {
      _ when widget.isRunning => (
        Icons.hourglass_top,
        cs.secondaryContainer,
        cs.onSecondaryContainer,
      ),
      ExecutionOutcome.completed => (
        Icons.check_circle,
        cs.primaryContainer,
        cs.onPrimaryContainer,
      ),
      ExecutionOutcome.stopped => (
        Icons.stop_circle_outlined,
        cs.secondaryContainer,
        cs.onSecondaryContainer,
      ),
      ExecutionOutcome.timedOut => (
        Icons.timer_off_outlined,
        cs.tertiaryContainer,
        cs.onTertiaryContainer,
      ),
      ExecutionOutcome.interrupted => (
        Icons.remove_circle_outline,
        cs.tertiaryContainer,
        cs.onTertiaryContainer,
      ),
      ExecutionOutcome.failed => (
        Icons.error_outline,
        cs.errorContainer,
        cs.onErrorContainer,
      ),
    };
    final outcomeLabel = uiText(
      context,
      widget.isRunning ? 'Running' : g.outcome.label,
    );

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: containerColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, color: iconColor, size: 20),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          g.payloadName,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 4),
                        Text(
                          _formatTimestamp(context, g.startTime),
                          style: TextStyle(
                            fontSize: 12,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        SizedBox(height: 4),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            Text(
                              outcomeLabel,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            if (!widget.isRunning &&
                                g.outcome != ExecutionOutcome.interrupted)
                              Text(
                                g.durationFormatted,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                        if (g.inputReleaseUnconfirmed)
                          Text(
                            uiText(
                              context,
                              'Input release could not be confirmed.',
                            ),
                            style: TextStyle(fontSize: 12, color: cs.error),
                          ),
                      ],
                    ),
                  ),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: cs.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          if (_expanded) ...[
            Divider(height: 1),
            Container(
              padding: EdgeInsets.all(12),
              color: cs.surfaceContainerHighest,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, size: 16, color: cs.primary),
                      SizedBox(width: 8),
                      Text(
                        uiText(context, 'Execution Details'),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: cs.primary,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  _DetailRow(
                    label: uiText(context, 'Execution ID'),
                    value: g.executionId.characters.take(8).toString(),
                  ),
                  _DetailRow(
                    label: uiText(context, 'Started'),
                    value: _formatFullTimestamp(context, g.startTime),
                  ),
                  _DetailRow(
                    label: uiText(context, 'Finished'),
                    value:
                        widget.isRunning ||
                            g.outcome == ExecutionOutcome.interrupted
                        ? uiText(context, '—')
                        : _formatFullTimestamp(context, g.endTime),
                  ),
                  if (widget.hasRecording)
                    TextButton.icon(
                      onPressed: () => showConfigurationPage<void>(
                        context,
                        (_) => RunRecordingScreen(executionId: g.executionId),
                      ),
                      icon: Icon(Icons.receipt_long_outlined),
                      label: Text(uiText(context, 'View run details')),
                    ),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.list, size: 16, color: cs.primary),
                      SizedBox(width: 8),
                      Text(
                        uiText(context, 'Events (${g.events.length})'),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: cs.primary,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  ...g.events.map((e) => _EventRow(event: e)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatTimestamp(BuildContext context, DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inSeconds < 60) return uiText(context, '${diff.inSeconds}s ago');
    if (diff.inMinutes < 60) return uiText(context, '${diff.inMinutes}m ago');
    if (diff.inHours < 24) return uiText(context, '${diff.inHours}h ago');
    if (diff.inDays < 7) return uiText(context, '${diff.inDays}d ago');

    return uiText(
      context,
      '${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}',
    );
  }

  String _formatFullTimestamp(BuildContext context, DateTime dt) {
    return uiText(
      context,
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}:${dt.second.toString().padLeft(2, '0')}',
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: cs.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 11,
                fontFamily: 'monospace',
                color: cs.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow({required this.event});

  final LogEntry event;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    IconData icon;
    Color color;

    switch (event.level) {
      case 'error':
        icon = Icons.error_outline;
        color = cs.error;
        break;
      case 'warn':
        icon = Icons.warning_amber;
        color = cs.tertiary;
        break;
      case 'debug':
        icon = Icons.bug_report;
        color = cs.secondary;
        break;
      default:
        icon = Icons.info_outline;
        color = cs.primary;
    }

    return Padding(
      padding: EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: color),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              event.message,
              style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
