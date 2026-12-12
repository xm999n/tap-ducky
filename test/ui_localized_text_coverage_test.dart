import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tap_ducky/l10n/ui_localized_text.dart';

Widget _harness(Locale locale, String value) => WidgetsApp(
  locale: locale,
  supportedLocales: const [Locale('en'), Locale('zh')],
  color: const Color(0xFFFFFFFF),
  builder: (context, _) => Text(uiText(context, value)),
);

void main() {
  testWidgets('English locale preserves source text', (tester) async {
    await tester.pumpWidget(_harness(const Locale('en'), 'Payload'));
    expect(find.text('Payload'), findsOneWidget);
  });

  testWidgets('Chinese locale translates ordinary UI text', (tester) async {
    await tester.pumpWidget(_harness(const Locale('zh'), 'Payload'));
    expect(find.text('载荷'), findsOneWidget);
    expect(find.text('Payload'), findsNothing);
  });

  testWidgets(
    'Chinese locale translates dynamic error text and preserves value',
    (tester) async {
      await tester.pumpWidget(
        _harness(const Locale('zh'), 'Failed to load payloads: network-42'),
      );
      expect(find.text('加载载荷失败：network-42'), findsOneWidget);

      await tester.pumpWidget(
        _harness(const Locale('zh'), 'Failed to load logs: permission denied'),
      );
      expect(find.text('加载日志失败：permission denied'), findsOneWidget);

      await tester.pumpWidget(_harness(const Locale('zh'), 'Version 2.0.1'));
      expect(find.text('版本 2.0.1'), findsOneWidget);
    },
  );

  testWidgets('Chinese locale translates dynamic counts and time values', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(const Locale('zh'), 'Imported 3 payload(s).'),
    );
    expect(find.text('已导入 3 个载荷。'), findsOneWidget);

    await tester.pumpWidget(_harness(const Locale('zh'), '12m ago'));
    expect(find.text('12 分钟前'), findsOneWidget);

    await tester.pumpWidget(
      _harness(const Locale('zh'), 'Line 8: unknown command'),
    );
    expect(find.text('第 8 行：unknown command'), findsOneWidget);
  });

  testWidgets(
    'Chinese locale translates validator errors and preserves values',
    (tester) async {
      await tester.pumpWidget(
        _harness(const Locale('zh'), 'Unknown command: MYSTERY'),
      );
      expect(find.text('未知命令：MYSTERY'), findsOneWidget);

      await tester.pumpWidget(_harness(const Locale('zh'), '_OS is read-only'));
      expect(find.text('_OS 是只读变量'), findsOneWidget);

      await tester.pumpWidget(
        _harness(const Locale('zh'), 'DELAY minimum value is 5ms'),
      );
      expect(find.text('DELAY 最小值为 5 毫秒'), findsOneWidget);

      await tester.pumpWidget(
        _harness(
          const Locale('zh'),
          'REPEAT exceeds the script limit of 100 repetitions',
        ),
      );
      expect(find.text('REPEAT 超出脚本限制（最多 100 次）'), findsOneWidget);

      await tester.pumpWidget(
        _harness(const Locale('zh'), "unsupported ATTACKMODE token 'FOO'"),
      );
      expect(find.text('不支持的 ATTACKMODE 标记“FOO”'), findsOneWidget);

      await tester.pumpWidget(
        _harness(const Locale('zh'), 'Exception: GitHub error: 404'),
      );
      expect(find.text('GitHub 请求失败（HTTP 404）'), findsOneWidget);
    },
  );

  testWidgets('unknown external value is preserved safely', (tester) async {
    await tester.pumpWidget(
      _harness(const Locale('zh'), 'user-provided-device-name'),
    );
    expect(find.text('user-provided-device-name'), findsOneWidget);
  });

  testWidgets('advanced settings and donation copy is localized', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(const Locale('zh'), 'Arm / Disarm USB session'),
    );
    expect(find.text('武装/解除 USB 会话'), findsOneWidget);

    await tester.pumpWidget(
      _harness(
        const Locale('zh'),
        'Send "*#*#38250#*#* <payload name>" to arm USB and run that payload, or '
        '"*#*#38251#*#* <payload name>" to arm Bluetooth and run it. '
        'Notification access is required. Any app that can post a notification '
        'can trigger a payload.',
      ),
    );
    expect(
      find.text(
        '发送“*#*#38250#*#* <payload name>”以武装 USB 会话并运行该载荷，或发送“'
        '*#*#38251#*#* <payload name>”以武装 Bluetooth 会话并运行载荷。'
        '需要通知访问权限。任何可以发布通知的应用都可以触发载荷。',
      ),
      findsOneWidget,
    );

    await tester.pumpWidget(
      _harness(const Locale('zh'), 'Error opening Liberapay: network-42'),
    );
    expect(find.text('打开 Liberapay 时出错：network-42'), findsOneWidget);

    await tester.pumpWidget(
      _harness(const Locale('zh'), 'No settings match “keyboard”'),
    );
    expect(find.text('没有与“keyboard”匹配的设置'), findsOneWidget);

    await tester.pumpWidget(
      _harness(
        const Locale('zh'),
        'Failed to load settings: permission denied',
      ),
    );
    expect(find.text('加载设置失败：permission denied'), findsOneWidget);

    await tester.pumpWidget(_harness(const Locale('zh'), 'Current (udc0)'));
    expect(find.text('当前（udc0）'), findsOneWidget);

    await tester.pumpWidget(_harness(const Locale('zh'), 'French (AZERTY)'));
    expect(find.text('法语（AZERTY）'), findsOneWidget);
  });
}
