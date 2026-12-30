# RainWater Calculator — Implementation Plan

## 1. Goal (Problem Statement & Outcome)
Build an offline-first **RainWater Calculator** mobile app in Flutter (`Source-Code/`) that helps homeowners and planners quickly estimate how much rainwater a roof can harvest, recommend an appropriate storage tank size, keep a local history of calculations, and learn rainwater harvesting best practices.

**Outcome:** A clean, Material 3 (light + dark) Flutter app with four navigable tabs, accurate unit-converted calculations, persistent local history via `shared_preferences`, passing `flutter analyze` and `flutter test`, and verified screenshots in `assets/screenshots/`.

---

## 2. Screens & Bottom Navigation

### Bottom Navigation (`NavigationBar` with `IndexedStack`)
1. **Home** — `Icons.home_outlined` / `Icons.home` → `DashboardScreen`
2. **Calculate** — `Icons.calculate_outlined` / `Icons.calculate` → `CalculatorScreen`
3. **History** — `Icons.history_outlined` / `Icons.history` → `HistoryScreen`
4. **Guide** — `Icons.menu_book_outlined` / `Icons.menu_book` → `GuideScreen`

### Screen Summaries (one line each)
- **`DashboardScreen` (Home):** Overview with hero CTA to start calculating, latest saved estimate summary, and quick stats.
- **`CalculatorScreen` (Calculate):** Form for roof area, rainfall depth, roof material (runoff coefficient), and unit toggle (metric/imperial) with live results and a Save button.
- **`HistoryScreen` (History):** Chronological list of saved calculations with detail view, delete action, and empty-state prompt.
- **`GuideScreen` (Guide):** Offline reference covering harvesting components, runoff coefficients by roof type, and maintenance tips.

---

## 3. Data Model & Local Persistence (Offline-First)

### `HarvestCalculation` (`lib/models/harvest_calculation.dart`)
| Field | Type | Description |
| :--- | :--- | :--- |
| `id` | `String` | Unique ID (timestamp-based) |
| `label` | `String` | Optional user label (e.g., "Main House") |
| `roofAreaSqM` | `double` | Normalized roof catchment area in m² |
| `rainfallMm` | `double` | Rainfall depth in mm (annual or event) |
| `roofMaterial` | `String` | Material key (e.g., `metal`, `tile`, `concrete`, `asphalt`) |
| `runoffCoefficient` | `double` | Derived coefficient (e.g., 0.90, 0.85, 0.80, 0.75) |
| `harvestedLiters` | `double` | Computed yield: `roofAreaSqM * rainfallMm * runoffCoefficient` |
| `recommendedTankLiters` | `double` | Suggested storage size rounded to practical tank capacity |
| `createdAt` | `DateTime` | Creation timestamp (ISO-8601 in JSON) |

### Persistence Approach
- **Engine:** `shared_preferences` (already in `Source-Code/pubspec.yaml`, version `^2.5.3`).
- **Storage Service:** `lib/services/storage_service.dart` serializes `List<HarvestCalculation>` as a JSON string under key `harvest_history_v1`, plus user preferences (`preferred_unit`, `theme_mode`).
- **Offline-First:** Zero network dependencies; all formulas, coefficients, guide content, and history live locally on device.

---

## 4. Theme & `lib/` Folder Structure

### Theme (`lib/theme/app_theme.dart`)
- **Material 3** (`useMaterial3: true`) seeded from `Color(0xFF177B86)` (teal).
- **Light mode:** `scaffoldBackgroundColor: Color(0xFFF5F9F8)`, flat rounded cards (`borderRadius: 20`).
- **Dark mode:** `scaffoldBackgroundColor: Color(0xFF101718)`, flat rounded cards (`borderRadius: 20`).
- **Mode selection:** Defaults to `ThemeMode.system`, with optional light/dark toggle persisted locally.

### Folder-by-Folder Structure (`Source-Code/lib/`)
```text
lib/
├── main.dart                     # App entrypoint
├── app.dart                      # MaterialApp, theme wiring, IndexedStack shell
├── core/                         # Constants (runoff coefficients, tank presets, app keys)
├── models/                       # HarvestCalculation & RoofMaterial models + JSON mapping
├── providers/                    # ChangeNotifier state controller (calculations, prefs, theme)
├── routes/                       # Route helpers / navigation constants (if needed for details)
├── screens/                      # DashboardScreen, CalculatorScreen, HistoryScreen, GuideScreen
├── services/                     # StorageService (shared_preferences) & CalculationService
├── theme/                        # AppTheme (Material 3 light & dark)
├── utils/                        # Unit converters (m²/ft², mm/in, L/gal) & formatters
└── widgets/                      # Reusable cards, result tiles, stat chips, empty states
```

---

## 5. Milestones (M1–M6)

| Milestone | Deliverable | Screenshots Produced | Verification |
| :--- | :--- | :--- | :--- |
| **M1: Core Models & Calculation Engine** | `RoofMaterial`, `HarvestCalculation`, `CalculationService`, and unit conversion/formatting utils in `core/`, `models/`, `services/`, `utils/`. | None (headless logic) | `flutter analyze`, `flutter test` (unit tests for formulas & conversions) |
| **M2: Offline Persistence & State** | `StorageService` (`shared_preferences`) and `AppState` (`ChangeNotifier`) wired in `app.dart` for loading/saving/deleting calculations and preferences. | None (state layer) | `flutter analyze`, `flutter test` (mocked storage & state tests) |
| **M3: Calculator Screen** | Complete `CalculatorScreen` with input validation, roof material selector, metric/imperial toggle, live yield & tank recommendation card, and Save action. | `assets/screenshots/02-calculator-light.png` | `flutter analyze`, `flutter test` (widget tests for input, calculation & save) |
| **M4: History Screen & Dashboard Integration** | Full `HistoryScreen` (saved list, delete with undo, empty state) and updated `DashboardScreen` displaying latest estimate and quick totals. | `assets/screenshots/03-history.png`, `assets/screenshots/04-dashboard-populated.png` | `flutter analyze`, `flutter test` (list/delete/empty-state widget tests) |
| **M5: Guide Screen & Theme Toggle** | Offline `GuideScreen` (harvesting steps, runoff coefficient table, maintenance checklist) plus persisted light/dark/system theme switcher. | `assets/screenshots/05-guide.png`, `assets/screenshots/06-dark-mode.png` | `flutter analyze`, `flutter test` (navigation & theme toggle tests) |
| **M6: Polish, Accessibility & Final Release Check** | Edge-case polish, semantic labels, responsive spacing check, full README update, and final verification across light/dark modes. | Update any changed shots in `assets/screenshots/` | `flutter analyze`, `flutter test` (full suite green) |

*(Note: `assets/screenshots/01-app-shell.png` already exists from the initial template shell.)*

---

## 6. Risks & Open Questions
- **`material_ui` package compatibility:** `pubspec.yaml` uses `material_ui: ^1.14.0` instead of `flutter/material.dart`. Confirm all widgets we use are exported by `material_ui` as expected.
- **Rainfall input basis:** Should the default calculation assume **annual** rainfall (mm/year) or **single-event** rainfall (mm), or offer a toggle?
- **Tank recommendation formula:** Confirm preferred sizing rule (e.g., 30-day storage buffer vs. percentage of annual yield rounded to standard tank sizes like 500 L, 1,000 L, 2,500 L, 5,000 L, 10,000 L).
- **Theme toggle placement:** Confirm whether a light/dark toggle icon belongs in the `DashboardScreen` header or inside `GuideScreen`/settings.
- **Nested `Common-Template/` folder:** Present in the repo root from the initial commit; confirm it should be left untouched during app milestones.
