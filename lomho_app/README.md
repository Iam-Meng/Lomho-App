# lomho_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Theme & Colors

The app colours come from the Lomho logo:

| Name | Hex | Used for |
|---|---|---|
| Navy | `#0B1E3F` | Main buttons, headings, app bar text |
| Mint | `#4CC38A` | Step progress bar, avatar, focused input outline |
| Gold | `#C9A55C` | Accent (saved for highlights such as money amounts) |
| Background | `#F6F8FA` | Page background |
| Border | `#E4E6EE` | Card and input borders |
| Text secondary | `#6B7280` | Descriptions and hints |

What changed:

- `lib/ui/theme/app_colors.dart`: the colour palette (`AppColors`).
- `lib/ui/theme/app_theme.dart`: the app-wide theme (`AppTheme.light`).
- `lib/app.dart`: now uses `theme: AppTheme.light`.
- `lib/ui/screens/onboarding/welcome_screen.dart`: hardcoded colours replaced with `AppColors` (indigo is now mint, the black button is now navy).

To change a colour, edit `AppColors` and every screen picks it up.
