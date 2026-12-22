import 'package:flutter_test/flutter_test.dart';
import 'package:lomho_app/model/currency.dart';
import 'package:lomho_app/service/setting_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SettingsService settings;

  setUp(() {
    SharedPreferences.setMockInitialValues({}); // start with nothing saved
    settings = SettingsService();
  });

  group('SettingsService', () {
    test('S1 no name saved yet', () async {
      expect(await settings.loadFullName(), null);
      expect(await settings.loadFirstName(), '');
      expect(await settings.loadLastName(), '');
    });

    test('S2 save a name then load it', () async {
      await settings.saveName('Mary Ann', 'Sok');
      expect(await settings.loadFirstName(), 'Mary Ann');
      expect(await settings.loadLastName(), 'Sok');
      expect(await settings.loadFullName(), 'Mary Ann Sok');
    });

    test('S3 saving again replaces the old name', () async {
      await settings.saveName('Dara', 'Sok');
      await settings.saveName('Bopha', 'Chan');
      expect(await settings.loadFullName(), 'Bopha Chan');
    });

    test('S4 default currency is USD at the start', () async {
      expect(await settings.loadCurrency(), Currency.usd);
    });

    test('S5 save KHR, then change back to USD', () async {
      await settings.saveCurrency(Currency.khr);
      expect(await settings.loadCurrency(), Currency.khr);
      await settings.saveCurrency(Currency.usd);
      expect(await settings.loadCurrency(), Currency.usd);
    });

    test('S6 delete all data removes name and currency', () async {
      await settings.saveName('Dara', 'Sok');
      await settings.saveCurrency(Currency.khr);
      await settings.deleteAllData();
      expect(await settings.loadFullName(), null);
      expect(await settings.loadCurrency(), Currency.usd);
    });
  });
}
