<p align="center">
  <img src="./assets/Lomho_Logo.webp" alt="Lomho logo" width="120" />
</p>

<h1 align="center">Lomho</h1>

<p align="center">
  A money tracker for people who live in <b>dollars and riels</b>, with challenges that help you spend less and save more.
</p>

<p align="center">
  Built with Flutter · Mobile Development, Term 1 – Gen 11
</p>

---

## About

**Lomho** helps students, young workers, and anyone who wants to manage their own money. Record what comes in and goes out, keep several accounts, see where your money went, and challenge yourself to spend less.

Most people in Cambodia hold both US dollars and Cambodian riels. In Lomho, **every account has two pockets, one for \$ and one for ៛**. You pay in whichever you have, and Lomho adds it all up using a fixed exchange rate (**\$1 = ៛4,100**).

## Features

- **Income and expense records** with predefined categories, notes, dates and a calculator
- **Records history** by month, with a filter for type, category, account and currency. Tap a record to change or delete it
- **Transfers** between accounts, or between \$ and ៛, that never count as income or spending
- **Multiple accounts** (Cash, Bank Account, Saving) with a balance for each currency
- **Saving Budget challenge**: a spending limit for one category until an end date
- **Saving Goal challenge**: an amount to reach in a Saving account until an end date
- **Settings**: your name, default currency, and delete all data
- **Hide amounts** on Home
- **Works offline**: all data stays in the phone's own storage

### Money rules

- Money is stored as a **whole number** (cents for dollars, riels for riels), so there are no rounding errors when adding.
- When money is converted, it is rounded down, so a transfer never creates extra money.
- An expense or a transfer can never be bigger than the money in that currency's pocket.

### Saving data

`StorageService` writes all accounts, records and challenges as one JSON text with the `shared_preferences` package, after every change. It reads the text back when the app starts.

## Use case diagram

![Lomho use case diagram](./assets/Lomho%20Use%20Case.drawio.jpg)

## Project structure

```text
lib/
├── model/        The things in the app (Account, MoneyRecord, Challenge, SavingGoal, Calculator...)
├── service/      What the app can do (business rules), and saving on the phone
└── ui/
    ├── screens/  One folder for each part of the app
    ├── widgets/  Small widgets used by many screens
    └── theme/    Colors
test/             Tests for the services and the screens
assets/           Logo, images and fonts
```

The app follows three layers:

- **Model** holds the data and its own small rules (for example, an account never goes below 0).
- **Service** holds the business operations and checks every rule before changing anything. Wrong input throws an `ArgumentError`. A state that does not allow the action (not enough money, a duplicate) throws a `StateError`. When a rule fails, nothing is saved.
- **UI** shows the data and calls the services. It also checks what the user types, to show an error under the right box.

The record class is called `MoneyRecord` because Dart 3 already has a built-in type named `Record`.

## Getting started

### Requirements

- [Flutter](https://docs.flutter.dev/get-started/install) (Dart SDK `^3.13.5`, as set in `pubspec.yaml`)
- An emulator, a physical device, or a browser

### Run the app

```bash
git clone https://github.com/Iam-Meng/Lomho-App.git
cd Lomho-App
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
- [x] **Milestone 2:** model, services and tests
- [x] **Milestone 3:** user interface

## Credits

**Team Developer**

- Phal Sambathoudom
- Poch Seavmeng
