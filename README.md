# BestBefore

BestBefore is a Flutter smart pantry and expiry tracker built from the repository specification. It helps households record fridge, freezer, and pantry items, prioritize food by expiry urgency, mark items as used or wasted, and review simple savings insights.

## Included features

The app includes three-step onboarding, a dashboard grouped by urgency, search and category/status filters, add and edit item flows, expiry date selection, optional barcode-scan demo autofill, item detail actions, Stats & Insights, reminder lead-time settings, Light/Dark/System themes, category information, clear-data confirmation, and an About dialog. Onboarding completion, theme, and reminder lead time are persisted with `shared_preferences`.

## Run locally

```bash
flutter pub get
flutter analyze
flutter test
flutter build web --release
flutter run -d chrome
```

## Documentation and screenshots

The self-contained app documentation is available at [`docs/index.html`](docs/index.html). The six required screen captures are stored in [`docs/screenshots/`](docs/screenshots/).

## Continuous integration

GitHub Actions runs `flutter analyze`, `flutter test`, and `flutter build web --release` for pushes and pull requests targeting `main`. The web build is uploaded as a workflow artifact.
