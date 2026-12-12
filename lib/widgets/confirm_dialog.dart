import 'package:material_ui/material_ui.dart';

import '../l10n/ui_localized_text.dart';

Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  String cancelLabel = 'Cancel',
  bool dangerous = false,
}) async {
  final res = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        scrollable: true,
        title: Text(uiText(context, title)),
        content: Text(uiText(context, message)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(uiText(context, cancelLabel)),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: dangerous
                ? FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                  )
                : null,
            child: Text(uiText(context, confirmLabel)),
          ),
        ],
      );
    },
  );
  return res ?? false;
}
