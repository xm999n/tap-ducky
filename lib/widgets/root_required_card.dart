import '../l10n/ui_localized_text.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

class RootRequiredCard extends StatelessWidget {
  const RootRequiredCard({super.key});

  void _copyCommand(BuildContext context, String command) {
    Clipboard.setData(ClipboardData(text: command));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(uiText(context, 'Command copied to clipboard')),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Card(
      margin: EdgeInsets.all(16),
      elevation: 0,
      color: cs.errorContainer.withOpacity(0.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cs.error.withOpacity(0.3), width: 2),
      ),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: cs.error,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.security, color: cs.onError, size: 32),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        uiText(context, 'Root Access Required'),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                          color: cs.onErrorContainer,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        uiText(context, 'TapDucky needs elevated privileges'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: cs.onErrorContainer.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),

            // Explanation
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.surface.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: cs.outline.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, size: 20, color: cs.primary),
                      SizedBox(width: 8),
                      Text(
                        uiText(context, 'Why Root Access?'),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    uiText(
                      context,
                      'TapDucky requires root access to interact with the Linux kernel\'s USB gadget subsystem (ConfigFS). This low-level access is necessary to:',
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                  ),
                  SizedBox(height: 12),
                  _BulletPoint(
                    icon: Icons.keyboard,
                    text: uiText(context, 'Emulate USB HID keyboard devices'),
                  ),
                  SizedBox(height: 8),
                  _BulletPoint(
                    icon: Icons.mouse,
                    text: uiText(context, 'Simulate mouse and pointer input'),
                  ),
                  SizedBox(height: 8),
                  _BulletPoint(
                    icon: Icons.usb,
                    text: uiText(
                      context,
                      'Configure USB gadget drivers in /config/usb_gadget/',
                    ),
                  ),
                  SizedBox(height: 8),
                  _BulletPoint(
                    icon: Icons.code,
                    text: uiText(
                      context,
                      'Write HID reports to /dev/hidg* character devices',
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),

            // Requirements
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.primaryContainer.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: cs.primary.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.checklist, size: 20, color: cs.primary),
                      SizedBox(width: 8),
                      Text(
                        uiText(context, 'Requirements'),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  _RequirementItem(
                    number: '1',
                    title: uiText(context, 'Rooted Android Device'),
                    description: uiText(
                      context,
                      'Install Magisk, KernelSU, or SuperSU',
                    ),
                    colorScheme: cs,
                  ),
                  SizedBox(height: 12),
                  _RequirementItem(
                    number: '2',
                    title: uiText(context, 'USB Gadget Support'),
                    description: uiText(
                      context,
                      'Kernel must support ConfigFS USB gadgets',
                    ),
                    colorScheme: cs,
                  ),
                  SizedBox(height: 12),
                  _RequirementItem(
                    number: '3',
                    title: uiText(context, 'Grant Root Permission'),
                    description: uiText(
                      context,
                      'Allow TapDucky when prompted by root manager',
                    ),
                    colorScheme: cs,
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),

            // Test Command
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: cs.outline.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.terminal, size: 20, color: cs.primary),
                      SizedBox(width: 8),
                      Text(
                        uiText(context, 'Test Root Access'),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    uiText(
                      context,
                      'Open a terminal app (e.g., Termux) and run:',
                    ),
                    style: theme.textTheme.bodySmall,
                  ),
                  SizedBox(height: 8),
                  InkWell(
                    onTap: () => _copyCommand(context, 'su -c "id"'),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: cs.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: cs.outline.withOpacity(0.5)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'su -c "id"',
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 13,
                                color: cs.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Icon(Icons.copy, size: 18, color: cs.primary),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    uiText(
                      context,
                      'If you see \"uid=0(root)\", root access is working.',
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: cs.onSurface.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => _RootingGuideDialog(),
                      );
                    },
                    icon: Icon(Icons.help_outline),
                    label: Text(uiText(context, 'Rooting Guide')),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: cs.onErrorContainer,
                      side: BorderSide(
                        color: cs.onErrorContainer.withOpacity(0.5),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      // Trigger root check again
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            uiText(
                              context,
                              'Restart the app to re-check root access',
                            ),
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    icon: Icon(Icons.refresh),
                    label: Text(uiText(context, 'Retry')),
                    style: FilledButton.styleFrom(
                      backgroundColor: cs.error,
                      foregroundColor: cs.onError,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BulletPoint extends StatelessWidget {
  final IconData icon;
  final String text;

  const _BulletPoint({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: cs.primary),
        SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(height: 1.4),
          ),
        ),
      ],
    );
  }
}

class _RequirementItem extends StatelessWidget {
  final String number;
  final String title;
  final String description;
  final ColorScheme colorScheme;

  const _RequirementItem({
    required this.number,
    required this.title,
    required this.description,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: colorScheme.primary,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: TextStyle(
                color: colorScheme.onPrimary,
                fontWeight: FontWeight.w900,
                fontSize: 14,
              ),
            ),
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 2),
              Text(
                description,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colorScheme.onSurface.withOpacity(0.7)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RootingGuideDialog extends StatelessWidget {
  const _RootingGuideDialog();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(uiText(context, 'How to Root Your Device')),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              uiText(context, 'Popular Root Methods:'),
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 12),
            _GuideItem(
              title: uiText(context, 'Magisk (Recommended)'),
              description: uiText(
                context,
                'Universal systemless root solution',
              ),
              url: 'https://github.com/topjohnwu/Magisk',
              colorScheme: cs,
            ),
            SizedBox(height: 12),
            _GuideItem(
              title: 'KernelSU',
              description: uiText(
                context,
                'Kernel-based root for modern devices',
              ),
              url: 'https://kernelsu.org',
              colorScheme: cs,
            ),
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cs.errorContainer.withOpacity(0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: cs.error, size: 20),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      uiText(
                        context,
                        'Rooting may void warranty and has security implications. Proceed at your own risk.',
                      ),
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: cs.onErrorContainer),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(uiText(context, 'Close')),
        ),
      ],
    );
  }
}

class _GuideItem extends StatelessWidget {
  final String title;
  final String description;
  final String url;
  final ColorScheme colorScheme;

  const _GuideItem({
    required this.title,
    required this.description,
    required this.url,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.outline.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 4),
          Text(description, style: Theme.of(context).textTheme.bodySmall),
          SizedBox(height: 8),
          InkWell(
            onTap: () {
              Clipboard.setData(ClipboardData(text: url));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(uiText(context, 'URL copied to clipboard')),
                  behavior: SnackBarBehavior.floating,
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: Row(
              children: [
                Icon(Icons.link, size: 14, color: colorScheme.primary),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    url,
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.primary,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
                Icon(Icons.copy, size: 14, color: colorScheme.primary),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
