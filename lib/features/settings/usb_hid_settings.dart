import '../../l10n/ui_localized_text.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/advanced_settings.dart';
import '../../state/controllers/advanced_settings_controller.dart';
import '../../state/providers.dart';
import '../../widgets/configuration_page.dart';
import 'usb_identity_screen.dart';

class UsbHidSettings extends ConsumerStatefulWidget {
  const UsbHidSettings({super.key});

  @override
  ConsumerState<UsbHidSettings> createState() => _UsbHidSettingsState();
}

class _UsbHidSettingsState extends ConsumerState<UsbHidSettings> {
  late Future<List<String>> _udcsFuture;

  @override
  void initState() {
    super.initState();
    _udcsFuture = ref.read(platformGadgetServiceProvider).listUdcs();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(advancedSettingsControllerProvider);
    final settings = async.value;
    if (settings == null) {
      return Center(
        child: async.hasError
            ? Text(uiText(context, 'Could not load USB settings'))
            : CircularProgressIndicator(),
      );
    }
    final layouts = AdvancedSettings.supportedKeyboardLayouts.toList()
      ..sort((a, b) => a.label.compareTo(b.label));
    final selectedLayout = settings.keyboardLayoutOption;

    return ListView(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                InputDecorator(
                  decoration: InputDecoration(
                    labelText: uiText(context, 'Keyboard layout'),
                    helperText: selectedLayout == null
                        ? uiText(context, 'Saved layout unavailable. Using US.')
                        : null,
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedLayout?.id ?? 'us',
                      isExpanded: true,
                      items: [
                        for (final layout in layouts)
                          DropdownMenuItem(
                            value: layout.id,
                            child: Text(
                              uiText(context, layout.label),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (value) {
                        if (value == null) return;
                        _applySetting(
                          () => ref
                              .read(advancedSettingsControllerProvider.notifier)
                              .setKeyboardLayout(value),
                        );
                      },
                    ),
                  ),
                ),
                SizedBox(height: 12),
                FutureBuilder<List<String>>(
                  future: _udcsFuture,
                  builder: (context, snap) {
                    final currentRaw = settings.preferredUdc.trim();
                    final current = currentRaw.isEmpty ? 'auto' : currentRaw;
                    final udcs = (snap.data ?? <String>[])
                        .where((id) => id != 'auto')
                        .toSet();
                    final items = [
                      DropdownMenuItem(
                        value: 'auto',
                        child: Text(uiText(context, 'Automatic')),
                      ),
                      if (current != 'auto' && !udcs.contains(current))
                        DropdownMenuItem(
                          value: current,
                          child: Text(
                            uiText(context, 'Current ($current)'),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      for (final udc in udcs)
                        DropdownMenuItem(
                          value: udc,
                          child: Text(udc, overflow: TextOverflow.ellipsis),
                        ),
                    ];
                    return DropdownButtonFormField<String>(
                      key: ValueKey(current),
                      initialValue: current,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: uiText(context, 'USB controller'),
                        helperText:
                            snap.connectionState == ConnectionState.waiting
                            ? uiText(
                                context,
                                'Loading available controllers...',
                              )
                            : snap.hasError
                            ? uiText(context, 'USB controllers unavailable')
                            : null,
                      ),
                      items: items,
                      onChanged: (value) {
                        if (value == null) return;
                        _applySetting(
                          () => ref
                              .read(advancedSettingsControllerProvider.notifier)
                              .setPreferredUdc(value),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: Icon(Icons.usb),
            title: Text(uiText(context, 'USB identity')),
            subtitle: Text(
              _identitySummary(settings),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Icon(Icons.chevron_right),
            onTap: _pickIdentity,
          ),
        ),
      ],
    );
  }

  Future<void> _pickIdentity() async {
    final applied = await showConfigurationPage<bool>(
      context,
      (_) => UsbIdentityScreen(),
    );
    if (applied != true || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(uiText(context, 'USB identity updated'))),
      );
  }

  Future<void> _applySetting(Future<void> Function() update) async {
    try {
      await update();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(uiText(context, 'Could not apply the change.')),
          ),
        );
    }
  }

  String _identitySummary(AdvancedSettings settings) {
    final product = settings.defaultProduct.trim();
    final manufacturer = settings.defaultManufacturer.trim();
    final ids = '${settings.defaultVid}:${settings.defaultPid}';
    if (product.isNotEmpty) {
      return manufacturer.isEmpty
          ? '$product · $ids'
          : '$manufacturer · $product · $ids';
    }
    final defaults = AdvancedSettings.defaults();
    final isDefault =
        _sameHex(settings.defaultVid, defaults.defaultVid) &&
        _sameHex(settings.defaultPid, defaults.defaultPid);
    return isDefault ? 'TapDucky default · $ids' : 'Custom · $ids';
  }
}

bool _sameHex(String a, String b) {
  int value(String raw) {
    final s = raw.trim().toLowerCase();
    if (s.isEmpty) return -1;
    return int.tryParse(s.startsWith('0x') ? s.substring(2) : s, radix: 16) ??
        -1;
  }

  return value(a) == value(b);
}
