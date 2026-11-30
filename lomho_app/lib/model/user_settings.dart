import 'account.dart';
import 'currency.dart';

/// The user's profile and preferences.
/// Used by the Your name screen and the Settings screen.
class UserSettings {
  String firstName;
  String lastName;
  String? photoPath; // null = no profile photo
  Account? defaultAccount; // picked first on Add record
  Currency defaultCurrency; // $ or ៛ picked first on Add record
  int exchangeRate; // riels per dollar, the user can change it
  bool onboarded; // true after Welcome + Your name are done

  // Not final: the user can change all of these in Settings.
  UserSettings({
    this.firstName = '',
    this.lastName = '',
    this.photoPath,
    this.defaultAccount,
    this.defaultCurrency = Currency.usd,
    this.exchangeRate = defaultRate,
    this.onboarded = false,
  });

  /// "Dom Phal"
  String fullName() {
    // trim() removes spaces at the start and end: "  Dom " -> "Dom"
    String first = firstName.trim();
    String last = lastName.trim();
    return '$first $last'.trim();
  }

  /// "DP" for Dom Phal. Used in the round avatar.
  String initials() {
    String first = firstName.trim();
    String last = lastName.trim();
    String result = '';
    if (first.isNotEmpty) {
      result = result + first[0];
    }
    if (last.isNotEmpty) {
      result = result + last[0];
    }
    return result.toUpperCase();
  }

  /// "Hi, Dom" on Home, or "Hi there" when there is no name yet.
  String greeting() {
    String first = firstName.trim();
    if (first.isEmpty) {
      return 'Hi there';
    }
    return 'Hi, $first';
  }
}
