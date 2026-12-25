# AGENTS.md - SirfBill Hotel Flutter Project

## Project Overview
- **Type**: Flutter 3.22+ (Dart 3.5+) cross-platform app: Web, Android, Windows, macOS
- **State**: Riverpod (NotifierProvider pattern)
- **Routing**: GoRouter with declarative routes + redirect guards
- **Theme**: Light/Dark with `HotelTheme` (forced light on every launch)
- **API**: Dio + `flutter_dotenv` for `.env` (`API_BASE_URL`)
- **Auth**: JWT in `SharedPreferences` (`access_token`); logout on app exit (non-web)
- **Printing**: Custom Android USB OTG / LAN TCP 9100 / Bluetooth SPP via MethodChannels

---

## Essential Commands

| Task | Command |
|------|---------|
| Install deps | `flutter pub get` |
| Run web (dev) | `flutter run -d chrome` |
| Run Android | `flutter run -d <device-id>` |
| Run Windows | `flutter run -d windows` |
| Run macOS | `flutter run -d macos` |
| Analyze (lint) | `flutter analyze` |
| Run tests | `flutter test` |
| Build web (release) | `flutter build web --release --no-tree-shake-icons` |
| Build Android APK | `flutter build apk --release` |
| Build Windows | `flutter build windows --release` |
| Build macOS | `flutter build macos --release` |
| Docker web | `docker compose up --build` (serves on :5195) |

---

## Project Structure (Key Directories)

```
lib/
├── main.dart                      # App entry: ProviderScope, theme, router, zoom wrapper
├── router/app_router.dart         # GoRouter config + auth redirect + role-based routes
├── providers/                     # Riverpod global providers (theme, auth, zoom)
├── notifiers/                     # Riverpod Notifiers (auth, dashboard, settings)
├── services/                      # API services (auth, inventory, hotel, restaurant, etc.)
├── screens/                       # Feature screens grouped by module
│   ├── admin/                     # Admin dashboard, login
│   ├── front_desk/                # Rooms, reservations, buildings, floors
│   ├── housekeeping/              # HK operations, KPI
│   ├── accounts/                  # Accounting screens
│   ├── banquet/                   # Banquet management
│   ├── restaurant_pos/            # POS integration
│   ├── counter/                   # Inventory, shop, POS (legacy restaurant)
│   └── splash/                    # Splash screen
├── widgets/                       # Shared UI components
├── models/                        # DTO models
├── theme/hotel_theme.dart         # Light/Dark theme definitions
├── config/api_constants.dart      # API base URL, headers, Dio singleton
└── utils/                         # Printing, PDF, formatting, platform helpers
```

---

## Architecture Notes

### Routing & Auth (`lib/router/app_router.dart`)
- **Public routes**: `/splash`, `/dashboard`, `/role_login`, `/hotel-login`, `/hotel-dashboard`, `/front-desk`, `/housekeeping`, `/accounts`, `/inventory`, `/admin`, `/new-reservation`
- **Redirect**: Checks `SharedPreferences` for `access_token`; unauthenticated → `/splash`
- **Role routes**: `/hotel-dashboard`, `/front-desk`, `/housekeeping`, `/accounts`, `/inventory`, `/admin` all render `HotelDashboardScreen` with different `initialRole` (HotelRole enum)

### State Management
- **Riverpod**: `NotifierProvider` pattern (not legacy `StateNotifierProvider`)
- **Theme**: `themeProvider` → `ThemeNotifier`; **always starts in light mode** (clears saved dark preference on build)
- **Auth**: `authProvider` → `AuthNotifier` (see `lib/notifiers/auth_notifier.dart`)

### Platform-Specific Code
| Platform | Entry Point | Notes |
|----------|-------------|-------|
| Android | `android/app/src/main/kotlin/.../MainActivity.kt` | USB OTG + Bluetooth MethodChannels |
| iOS/macOS | Standard Flutter embedding | No native channels yet |
| Windows | Standard Flutter embedding | Uses `video_player_win` |
| Web | `web/index.html` + `lib/utils/web_platform_web.dart` | Platform detection stubs |

### Thermal Printing (Android Only)
Three MethodChannels in `MainActivity.kt` + `BluetoothPrinterManager.kt`:
1. **USB OTG**: `com.sirfbill.pos/usb_printer` — `getUsbDevices`, `hasPermission`, `requestPermission`, `printBytes`
2. **Bluetooth**: `com.sirfbill.pos/bluetooth_printer` — `hasPermission`, `requestPermission`, `getBondedDevices`, `printBytes`
3. **LAN**: Pure Dart (`lib/utils/lan_thermal_printer_service.dart`) — raw TCP port 9100

ESC/POS rasterizing: `lib/utils/esc_pos_raster_helper.dart` (1-bit dither, bottom trim, 58mm/80mm scaling)

---

## Testing
- **Framework**: `flutter_test` (widget tests)
- **Run all**: `flutter test`
- **Run single**: `flutter test test/hotel_rooms_test.dart`
- **Test patterns**: Widget tests with `WidgetTester`, `SharedPreferences.setMockInitialValues({})` for isolation, responsive size testing via `tester.view.physicalSize`

---

## Environment & Config
- **`.env`** (root, not committed): `API_BASE_URL=http://your-backend:8000`
- **Docker**: Builds Flutter web → nginx on port 5195; `.env` must exist (Dockerfile creates empty if missing)
- **Flutter version**: Dockerfile pins `flutter 3.47.5` (Dart SDK compatibility)
- **Icons/Splash**: `flutter_launcher_icons` + `flutter_native_splash` configured in `pubspec.yaml`

---

## Common Gotchas

1. **No `.env` file** → `flutter run` fails silently on `dotenv.load`; create `.env` with `API_BASE_URL`
2. **Theme always light on launch** — `ThemeNotifier.build()` calls `_clearSavedDarkTheme()`
3. **Auth logout on exit** — `main.dart` calls `AuthService.logout()` on `AppLifecycleListener.onExitRequested` / `onDetach` (non-web only)
4. **Android USB printing** — Requires `UsbManager` permission dialog; "Always allow" persists
5. **Bluetooth printing** — Pair printer in OS Settings first; app enumerates bonded devices
6. **LAN printing** — Device and printer must share subnet; port 9100 open
7. **Docker build** — `--no-tree-shake-icons` required (icon assets bundled)
8. **Windows build** — Requires Visual Studio 2022 with C++ Desktop workload
9. **Web platform detection** — `lib/utils/web_platform_web.dart` / `web_platform_stub.dart` handle `kIsWeb` branching

---

## Key Files to Reference

| Purpose | File |
|---------|------|
| App bootstrap | `lib/main.dart` |
| Routing + auth guard | `lib/router/app_router.dart` |
| Theme (light/dark) | `lib/theme/hotel_theme.dart` |
| API client (Dio) | `lib/config/api_constants.dart` |
| Auth state | `lib/notifiers/auth_notifier.dart` |
| USB printing (Android) | `android/app/src/main/kotlin/.../MainActivity.kt` |
| Bluetooth printing | `android/app/src/main/kotlin/.../BluetoothPrinterManager.kt` |
| LAN printing (Dart) | `lib/utils/lan_thermal_printer_service.dart` |
| ESC/POS rasterizer | `lib/utils/esc_pos_raster_helper.dart` |
| Docker build | `Dockerfile`, `docker-compose.yml`, `nginx/nginx.conf` |

---

## Mandatory Project Standards (All Future Work)

1. **Strict 500-Line File Limit:** No Dart file may exceed **500 lines**. Refactor into focused models, notifiers, services, and widget files whenever a file approaches 500 lines.
2. **Industrial-Standard Riverpod State Management:**
   - All feature modules must use **Riverpod `NotifierProvider`** (`lib/notifiers/` + `lib/providers/`) with `ConsumerStatefulWidget` / `ConsumerWidget` — never duplicate API fetching in local `StatefulWidget.initState()`.
   - Share `hotelPropertyContextProvider` (`ensureLoaded()` with in-flight deduplication) for `propertyId`, `propertyName`, `buildings`, and `rooms` instead of calling `resolveDefaultPropertyId()` or `fetchPropertyFullDetailsWithFallback()` per screen.
   - Keep cross-screen state synchronized via shared providers (e.g. `banquetProvider`, `guestCrmProvider`, `pricingRulesProvider`, `hotelDashboardProvider`).
   - Wrap screens in `ProviderScope(...)` in widget tests.
3. **Global Side Detail Panels:** Use `showResponsiveDetailPanel` (`lib/widgets/responsive_detail_panel.dart`) for detail drawers across modules.
4. **Uniform Fixed-Height Responsive Grid Cards:** All grid cards (Halls, Packages, Rooms, Buildings, Staff, Reservations) must use a consistent fixed height per card type with `maxLines` + `TextOverflow.ellipsis` and responsive column widths via `LayoutBuilder` so cards in a row never have mismatched heights regardless of optional fields.
5. **Skeleton Loading Everywhere & Always in Sync:** Never use bare `CircularProgressIndicator` or `LinearProgressIndicator` for screen, table, grid, dashboard, or detail-panel loading states. Always use the shared layout-matched shimmer skeletons in `lib/widgets/app_skeletons.dart` (`AppKpiStripSkeleton`, `AppCardGridSkeleton`, `AppTableSkeleton`, `AppDashboardSectionsSkeleton`, `AppHorizontalCardsSkeleton`, `AppDetailPanelSkeleton`), and whenever any UI layout is updated or added, update its matching skeleton in the same change.
