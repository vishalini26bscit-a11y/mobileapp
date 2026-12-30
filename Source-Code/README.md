# RainWater Calculator

Offline-first Material 3 (Light + Dark) Flutter application for estimating rainwater harvesting potential, recommending storage tank capacity, managing local calculation history, and reviewing harvesting best practices.

## Features
- **Home (`DashboardScreen`):** Hero call-to-action, latest saved estimate summary, and total saved count.
- **Calculate (`CalculatorScreen`):** Roof area, rainfall depth, roof material (runoff coefficient), Metric/Imperial unit toggle, live yield & recommended tank calculation, and Save button.
- **History (`HistoryScreen`):** Chronological saved estimates with delete and Undo `SnackBar`.
- **Guide (`GuideScreen`):** Persisted theme mode switcher (`System` / `Light` / `Dark`), runoff coefficient reference table, and maintenance tips.
- **Offline-first persistence:** All estimates and preferences are stored locally via `shared_preferences`.

## Run & Verify
```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run
```
