<p align="center">
  <img src="./lomho_app/assets/Lomho_Logo.webp" alt="Lomho logo" width="120" />
</p>

<h1 align="center">Lomho</h1>

<p align="center">
  A money tracker for people who live in <b>dollars and riels</b>, with spend-less challenges that reward you with medals.
</p>

<p align="center">
  Built with Flutter · Mobile Development, Term 1 – Gen 11
</p>

---

## About

**Lomho** helps students, young workers, and anyone who wants to manage their own money. Record what comes in and goes out, keep several accounts, see where your money went, and challenge yourself to spend less.

Most people in Cambodia hold both US dollars and Cambodian riels. In Lomho, **every account has two pockets, one for \$ and one for ៛**. You pay in whichever you have, and Lomho adds it all up using an exchange rate you control (default **\$1 = ៛4,100**).

## Features

- **Income and expense records** with predefined and custom categories, notes, and dates
- **Transfers** between accounts that never count as income or spending
- **Multiple accounts** (Cash, Bank, Savings) with a balance for each currency
- **Savings goals** on Savings accounts, with progress shown as a percentage
- **Spend-less challenges**: set a limit for one category and a time period, and earn a medal at the end
- **Reports** on spending by category, compared with last month, and by time of day
- **Hide amounts**, light and dark mode, and a profile you can change in Settings

### How the challenge medals work

You choose a limit for one category. The less you spend, the better the medal.

| Share of the limit spent | Result |
| --- | --- |
| 0% to 25% | Gold |
| over 25% to 50% | Silver |
| over 50% to 75% | Bronze |
| over 75% to 100% | Finished, no medal |
| over 100% | Failed |

### Money rules

- Money is stored as a **whole number** (cents for dollars, riels for riels), so there are no rounding errors.
- Each record keeps the **exchange rate of the day it was saved**, so changing the rate later does not change old totals. For example, a ៛41,000 expense counts as \$10 in a dollar challenge.
- An expense can never be bigger than the money in that currency's pocket.

## Use case diagram

![Lomho use case diagram](./lomho_app/assets/Lomho%20Use%20Case.drawio.jpg)

## Project structure

```text
lib/
├── model/        The things in the app
│   ├── currency.dart       Currency (usd, riel) and the default rate
│   ├── money.dart          Money (amount + currency)
│   ├── account.dart        Account, AccountType
│   ├── savings_goal.dart   SavingsGoal
│   ├── category.dart       Category and the predefined categories
│   ├── money_record.dart   MoneyRecord, RecordType
│   ├── challenge.dart      Challenge, ChallengeStatus, Medal
│   └── user_settings.dart  UserSettings
├── service/      What the app can do (business rules)
│   ├── storage_service.dart    Holds all of the user's data
│   ├── account_service.dart
│   ├── record_service.dart
│   ├── challenge_service.dart
│   ├── report_service.dart
│   └── settings_service.dart
├── utils/        Money and date formatting
└── ui/           Screens, widgets and theme
test/             Tests for the service operations
assets/           Logo and images
```

The app follows three layers:

- **Model** holds the data and its own small rules (for example, an account never goes below 0).
- **Service** holds the business operations and checks every rule before changing anything. Wrong input throws an `ArgumentError`. A state that does not allow the action (not enough money, a duplicate) throws a `StateError`. When a rule fails, nothing is saved.
- **UI** shows the data and calls the services. It holds no business rules.

The record class is called `MoneyRecord` because Dart 3 already has a built-in type named `Record`.

## Getting started

### Requirements

- [Flutter](https://docs.flutter.dev/get-started/install) (Dart SDK `^3.13.5`, as set in `pubspec.yaml`)
- An emulator, a physical device, or a browser

### Run the app

```bash
git clone https://github.com/<your-username>/lomho_app.git
cd lomho_app
flutter pub get
flutter run
```

### Run the tests

```bash
flutter test
```

## Status

This project is built in milestones for the Mobile Development course.

- [x] **Milestone 1:** business analysis, functional requirements, use case diagram
- [ ] **Milestone 2:** model, services and tests *(in progress)*
- [ ] **Milestone 3:** user interface *(in progress, Home screen first)*

## Credits

**Team Developer**

- Phal Sambathoudom
- Poch Seavmeng
