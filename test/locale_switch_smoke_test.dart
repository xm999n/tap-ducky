import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tap_ducky/app/app.dart';
import 'package:tap_ducky/app/router.dart';
import 'package:tap_ducky/l10n/app_localizations.dart';
import 'package:tap_ducky/state/controllers/app_settings_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  Future<void> advance(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('locale changes keep application routes buildable', (
    WidgetTester tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(432, 960);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: TapDuckyApp()));
    await advance(tester);
    expect(tester.takeException(), isNull);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(TapDuckyApp)),
    );
    final router = container.read(appRouterProvider);
    final settings = container.read(appSettingsControllerProvider.notifier);
    const routes = <String>[
      '/dashboard',
      '/payloads',
      '/payloads/store',
      '/payloads/store/manage',
      '/execute',
      '/execute/history',
      '/schedule',
      '/settings',
      '/settings/advanced',
      '/logs',
      '/device',
      '/storage-loot',
    ];

    for (final route in routes) {
      router.go(route);
      await advance(tester);
      expect(
        tester.takeException(),
        isNull,
        reason: 'route $route before locale change',
      );
      expect(
        find.byType(Scaffold),
        findsWidgets,
        reason: 'route $route before locale change',
      );

      for (final locale in <String>['zh', 'en']) {
        await settings.setLocaleCode(locale);
        await advance(tester);
        expect(
          tester.takeException(),
          isNull,
          reason: 'route $route after switching to $locale',
        );
        expect(
          find.byType(Scaffold),
          findsWidgets,
          reason: 'route $route after switching to $locale',
        );
        final pageContext = tester.element(find.byType(Scaffold).first);
        expect(
          AppLocalizations.of(pageContext)?.localeName,
          locale,
          reason: 'route $route should load $locale translations',
        );
      }
    }
  });
}
