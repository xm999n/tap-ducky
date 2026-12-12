import '../../l10n/ui_localized_text.dart';

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../state/controllers/run_observation_controller.dart';

class RunRecordingScreen extends ConsumerWidget {
  const RunRecordingScreen({super.key, required this.executionId});

  final String executionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recording = ref.watch(runRecordingProvider(executionId));
    return Scaffold(
      appBar: AppBar(
        leading: CloseButton(),
        title: Text(uiText(context, 'Run details')),
        actions: [
          if (recording.value case final data?)
            IconButton(
              tooltip: uiText(context, 'Share this run'),
              icon: Icon(Icons.ios_share),
              onPressed: () => Share.share(
                JsonEncoder.withIndent('  ').convert(data.toShareJson()),
                subject: uiText(context, 'TapDucky run recording'),
              ),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: recording.when(
          loading: () => Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: Text(uiText(context, 'Could not load this recording')),
          ),
          data: (data) => data == null
              ? Center(
                  child: Text(uiText(context, 'No recording for this run')),
                )
              : ListView(
                  children: [
                    for (final event in data.events)
                      ListTile(
                        title: Text(event.kind.label),
                        subtitle: Text(
                          [
                            uiText(
                              context,
                              '+${(event.elapsedMs / 1000).toStringAsFixed(2)} s',
                            ),
                            if (event.line case final line?)
                              uiText(context, 'Line $line'),
                            if (event.waitMs case final ms?)
                              uiText(
                                context,
                                '${(ms / 1000).toStringAsFixed(1)} s wait',
                              ),
                          ].join(' · '),
                        ),
                      ),
                    if (data.omittedEvents > 0)
                      ListTile(
                        title: Text(
                          uiText(
                            context,
                            '${data.omittedEvents} additional events omitted',
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
