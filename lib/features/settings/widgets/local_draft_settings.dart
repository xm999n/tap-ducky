import '../../../l10n/ui_localized_text.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/services/local_drafts_service.dart';
import 'section_card.dart';

class LocalDraftSettings extends ConsumerStatefulWidget {
  const LocalDraftSettings({super.key});

  @override
  ConsumerState<LocalDraftSettings> createState() => _LocalDraftSettingsState();
}

class _LocalDraftSettingsState extends ConsumerState<LocalDraftSettings> {
  bool _busy = false;
  String? _error;

  Future<void> _changeModel(bool remove) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final service = ref.read(localDraftsServiceProvider);
    try {
      if (remove) {
        await service.removeModel();
      } else {
        await service.pickModel();
      }
      if (mounted) ref.invalidate(localModelStatusProvider);
    } on PlatformException catch (e) {
      if (mounted) {
        setState(() => _error = e.message ?? 'Could not change the model.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(localModelStatusProvider).value;
    if (status == null || status.state == 'unsupported') {
      return SizedBox.shrink();
    }
    final ready = status.state == 'ready';
    final bytes = status.sizeBytes;
    final size = bytes == null
        ? null
        : bytes >= 1024 * 1024 * 1024
        ? '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GiB'
        : '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MiB';
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: SectionCard(
        title: uiText(context, 'Offline drafting'),
        subtitle: uiText(
          context,
          ready ? 'Local model selected' : 'Optional model setup',
        ),
        leading: Icon(Icons.auto_awesome_outlined),
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (ready) ...[
                Text(
                  uiText(context, status.name ?? 'Imported model'),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                SizedBox(height: 4),
                Text(
                  [
                    uiText(context, 'LiteRT-LM'),
                    if (size != null) size,
                    uiText(context, 'Stored on this device'),
                  ].join(' · '),
                ),
                if (status.name == null)
                  Text(
                    uiText(
                      context,
                      'The original filename was not recorded for this import.',
                    ),
                  ),
              ] else
                Text(
                  uiText(
                    context,
                    'Choose a .litertlm model for offline DuckyScript drafting. GGUF files are not supported by LiteRT-LM. TapDucky keeps a local copy on this device.',
                  ),
                ),
              SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: _busy ? null : () => _changeModel(false),
                    child: Text(
                      uiText(context, ready ? 'Replace model' : 'Choose model'),
                    ),
                  ),
                  if (ready)
                    TextButton(
                      onPressed: _busy ? null : () => _changeModel(true),
                      child: Text(uiText(context, 'Remove local copy')),
                    ),
                ],
              ),
              if (_busy)
                LinearProgressIndicator(
                  semanticsLabel: uiText(context, 'Updating model'),
                ),
              if (_error != null)
                Text(
                  uiText(context, _error!),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
