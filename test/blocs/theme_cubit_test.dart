import 'package:flutter_prakash_core/flutter_prakash_core.dart' hide test;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ThemeCubit', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('defaults to ThemeMode.system when no preference is stored', () async {
      final prefs = await SharedPreferences.getInstance();
      final cubit = ThemeCubit(prefs);

      expect(cubit.state, ThemeMode.system);
      expect(cubit.isSystemMode, isTrue);
      expect(cubit.isDarkMode, isFalse);
      expect(cubit.isLightMode, isFalse);

      await cubit.close();
    });

    test('setThemeMode updates state and persists to SharedPreferences', () async {
      final prefs = await SharedPreferences.getInstance();
      final cubit = ThemeCubit(prefs);

      await cubit.setThemeMode(ThemeMode.dark);
      expect(cubit.state, ThemeMode.dark);
      expect(cubit.isDarkMode, isTrue);

      // Re-create cubit to verify persistence
      final restored = ThemeCubit(prefs);
      expect(restored.state, ThemeMode.dark);

      await cubit.close();
      await restored.close();
    });

    test('toggleTheme switches between light and dark', () async {
      final prefs = await SharedPreferences.getInstance();
      final cubit = ThemeCubit(prefs);

      await cubit.toggleTheme();
      expect(cubit.state, ThemeMode.dark);

      await cubit.toggleTheme();
      expect(cubit.state, ThemeMode.light);

      await cubit.close();
    });
  });
}
