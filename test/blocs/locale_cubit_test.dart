import 'package:flutter_prakash_core/flutter_prakash_core.dart' hide test;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('LocaleCubit', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('defaults to en_US when no preference is stored', () async {
      final prefs = await SharedPreferences.getInstance();
      final cubit = LocaleCubit(prefs);

      expect(cubit.state, const Locale('en', 'US'));

      await cubit.close();
    });

    test('setLocale updates state and persists to SharedPreferences', () async {
      final prefs = await SharedPreferences.getInstance();
      final cubit = LocaleCubit(prefs);

      const nepali = Locale('ne', 'NP');
      await cubit.setLocale(nepali);
      expect(cubit.state, nepali);

      final restored = LocaleCubit(prefs);
      expect(restored.state, nepali);

      await cubit.close();
      await restored.close();
    });

    test('setLocale handles locale without countryCode', () async {
      final prefs = await SharedPreferences.getInstance();
      final cubit = LocaleCubit(
        prefs,
        supportedLocales: const [Locale('en', 'US'), Locale('fr')],
      );

      const french = Locale('fr');
      await cubit.setLocale(french);
      expect(cubit.state, french);

      await cubit.close();
    });
  });
}
