import 'package:flutter_test/flutter_test.dart';
import 'package:tap_ducky/data/models/app_settings.dart';

void main() {
  group('AppSettings locale preference', () {
    test('defaults to the system locale', () {
      expect(AppSettings.defaults().localeCode, 'system');
    });

    test('persists a selected locale through JSON', () {
      for (final localeCode in ['system', 'zh', 'en']) {
        final settings = AppSettings.defaults().copyWith(
          localeCode: localeCode,
        );
        final restored = AppSettings.fromJson(settings.toJson());

        expect(restored.localeCode, localeCode);
      }
    });

    test('falls back to system for unknown or absent locale values', () {
      expect(
        AppSettings.fromJson({'localeCode': 'fr'}).localeCode,
        'system',
      );
      expect(AppSettings.fromJson({}).localeCode, 'system');
    });
  });
}
