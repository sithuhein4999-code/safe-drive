# Safe Drive

**Safe Drive – A Smart Road Safety and Accident Prevention System for Taungoo**

A single Flutter project that contains both the Android driver/public-user
application and the Flutter Web administrator dashboard. Shared models,
services, theme tokens, validation and common widgets keep the two experiences
consistent.

> **Preview build:** this repository is an interface and architecture preview.
> It does not contain a live database, GPS tracking, emergency dispatch or
> automated accident detection. All records displayed in the UI are clearly
> labelled sample data.

---

## Project location

```
C:\Users\Si Thu Hein\Desktop\Safe Drive\safe_drive
```

The Flutter project is intentionally nested one level below the workspace folder
so the package root is named `safe_drive/`, matching the requested structure.

---

## Technology

| Area | Choice |
| --- | --- |
| Framework | Flutter 3.50.1 / Dart 3.14.0 |
| Platforms | Android, iOS, Flutter Web |
| UI | Material 3 via `package:material_ui` |
| Theme | Dark navy primary, sky-blue secondary, light-grey surfaces |
| Runtime packages | `material_ui`, `cupertino_icons`, `http`, `intl` |
| Charts | Custom Flutter widgets/painters (no chart package) |
| Planned backend | ASP.NET Core Web API + MySQL |
| Planned realtime/push | Not connected |

Flutter 3.50 ships the Material library as `package:material_ui/material_ui.dart`;
this project therefore imports `material_ui` rather than the older
`package:flutter/material.dart`.

---

## Features in this preview

### Driver / public-user app (Android-first)

- Animated branded splash screen.
- Sign-in and registration forms with local validation.
- Home dashboard with quick actions, sample road conditions and safety tips.
- Schematic Safe Map preview with hazard markers and filters. **Not live GPS.**
- Speed Monitor with an empty gauge, configured limit and integration status.
  **No speed is measured or simulated.**
- Emergency preparation screen with a prominent SOS control that opens safety
  guidance only. **No emergency call or dispatch is performed.**
- Accident reporting form with date/time, severity, injuries, descriptions and
  a photo-attachment placeholder. Submission is local-only.
- Road hazard reporting sheet and sample hazard feed with local filtering.
- Driving history layout with static trip summaries.
- Profile, sample vehicle, preferences and sign-out preview.

### Administrator dashboard (Flutter Web)

- Responsive administrator sign-in.
- Persistent sidebar on desktop and a drawer on smaller widths.
- Dashboard KPI cards, custom bar/donut chart placeholders and recent reports.
- User management with search, role filter, sample directory and detail dialog.
- Vehicle management with search, status filter, registry and detail dialog.
- Accident management with severity/status filters, chart and case detail.
- Road hazard management with review queue, verification workflow preview and
  category chart.
- Emergency coordination placeholder with **zero live dispatch integrations**,
  unconfigured service directory and readiness checklist.
- Notification centre and broadcast composer preview. Nothing is delivered.
- Reports workspace with report catalogue, analytics placeholders and scheduled
  reporting plan. No file is exported.

### Shared foundation

- One Material 3 theme.
- Five shared models: user, vehicle, accident, road hazard and notification.
- JSON parsing/serialization and enum API values on every model.
- `ApiService` HTTP client, `AuthService`, `LocationService` abstraction and
  `NotificationService` scaffold.
- Responsive breakpoints and entries: phones/tablets open the driver experience;
  wide web browsers (≥ 1024 px) open the administrator login.
- Reusable common, mobile and admin widgets.
- Centralised sample records in `lib/core/constants/sample_data.dart`.

---

## Intentional limitations

These are deliberate product-safety decisions for this delivery:

1. **No fake GPS.** No coordinates are read, generated or displayed as live.
   `LocationService` is an abstraction with an unavailable implementation.
2. **No emergency dispatch.** SOS opens an explanatory dialog. No phone call,
   message or API request is sent.
3. **No automatic accident detection.** Only a manually completed preview form
   exists.
4. **No live authentication.** Credentials are prefilled for layout review and
   are not verified.
5. **No Firebase and no primary local database.** Data is sample-only until the
   ASP.NET Core API and MySQL schema are implemented.
6. **No map tiles.** The Safe Map is an illustrative custom-painted diagram.
7. **No hidden data collection.** Sample records are clearly labelled in the UI.
8. **No export or delivery.** Admin export and notification actions validate or
   explain the future flow; they do not write files or send messages.

---

## Folder structure

```text
safe_drive/
├── android/                     Android host project
├── ios/                         iOS host project
├── web/                         Flutter Web host (favicon, manifest, index)
├── assets/
│   ├── fonts/README.md          Reserved for future custom fonts
│   ├── icons/README.md          Reserved for future asset icons
│   └── images/README.md         Reserved for future artwork
├── lib/
│   ├── main.dart                Entry point and system overlay styling
│   ├── app/
│   │   ├── app.dart             MaterialApp, theme and route wiring
│   │   ├── app_routes.dart      Route names, factory and not-found screen
│   │   └── app_theme.dart       Shared Material 3 theme
│   ├── core/
│   │   ├── constants/
│   │   │   ├── app_colors.dart
│   │   │   ├── app_constants.dart
│   │   │   ├── api_constants.dart
│   │   │   └── sample_data.dart
│   │   ├── exceptions/
│   │   │   ├── api_exception.dart
│   │   │   └── app_exception.dart
│   │   ├── responsive/
│   │   │   ├── breakpoints.dart
│   │   │   └── responsive.dart
│   │   └── utils/
│   │       ├── date_time_utils.dart
│   │       ├── model_style.dart
│   │       └── validators.dart
│   ├── layouts/
│   │   ├── admin_layout.dart    Sidebar/drawer shell + top bar
│   │   └── mobile_layout.dart   App bar + responsive bottom navigation
│   ├── models/
│   │   ├── accident_model.dart
│   │   ├── notification_model.dart
│   │   ├── road_hazard_model.dart
│   │   ├── user_model.dart
│   │   └── vehicle_model.dart
│   ├── screens/
│   │   ├── entry/app_entry_screen.dart
│   │   ├── mobile/
│   │   │   ├── accident_report/
│   │   │   ├── authentication/
│   │   │   ├── driving_history/
│   │   │   ├── emergency/
│   │   │   ├── home/
│   │   │   ├── profile/
│   │   │   ├── road_hazard/
│   │   │   ├── safe_map/
│   │   │   ├── speed_monitor/
│   │   │   └── splash/
│   │   └── admin/
│   │       ├── accident_management/
│   │       ├── authentication/
│   │       ├── dashboard/
│   │       ├── emergency_management/
│   │       ├── hazard_management/
│   │       ├── notification_management/
│   │       ├── reports/
│   │       ├── user_management/
│   │       └── vehicle_management/
│   ├── services/
│   │   ├── api_service.dart
│   │   ├── auth_service.dart
│   │   ├── location_service.dart
│   │   └── notification_service.dart
│   └── widgets/
│       ├── admin/
│       ├── common/
│       └── mobile/
├── test/widget_test.dart        Routing, entry and model serialization tests
├── pubspec.yaml
└── README.md
```

---

## Routes

### Mobile

| Route | Screen |
| --- | --- |
| `/` | Responsive entry (admin login on wide web, splash otherwise) |
| `/splash` | Splash |
| `/login`, `/register` | Authentication preview |
| `/home` | Driver home |
| `/safe-map` | Schematic hazard map |
| `/speed-monitor` | Speed-awareness placeholder |
| `/emergency` | Emergency preparedness |
| `/accident-report` | Accident report form |
| `/road-hazard` | Hazard feed and report sheet |
| `/driving-history` | Sample trip history |
| `/profile` | Profile and settings |

### Administrator

| Route | Screen |
| --- | --- |
| `/admin/login` | Administrator sign-in |
| `/admin/dashboard` | Operations dashboard |
| `/admin/users` | User management |
| `/admin/vehicles` | Vehicle management |
| `/admin/accidents` | Accident management |
| `/admin/hazards` | Hazard management |
| `/admin/emergency` | Emergency coordination placeholder |
| `/admin/notifications` | Notification centre |
| `/admin/reports` | Reports and analytics |

---

## Getting started

```bash
cd "C:\Users\Si Thu Hein\Desktop\Safe Drive\safe_drive"
flutter pub get
```

### Run the mobile app

Connect an Android device/emulator, then:

```bash
flutter run
```

### Run the web dashboard

```bash
flutter run -d chrome
```

- On a browser at least **1024 px** wide, the app opens the administrator login.
- On a narrower browser window, it opens the driver splash screen.
- You can also navigate directly to `#/admin/login` once running.

The authentication fields are prefilled. Choosing **Sign in** or **Sign in to
dashboard** only demonstrates navigation; no session is created.

### Build

```bash
flutter build apk --debug
flutter build web
```

---

## Commands used to create and verify the project

```text
flutter create --platforms=android,ios,web --org com.safedrive --project-name safe_drive safe_drive
flutter pub add http intl
flutter pub get
flutter analyze
flutter test
```

The analyzer and test results for the final revision are recorded in the
delivery report. No build artefacts are committed.

---

## Future ASP.NET Core + MySQL integration

The app is structured so the preview data can be replaced without redesigning
screens:

1. Implement the ASP.NET Core Web API with endpoints for authentication, users,
   vehicles, accidents, hazards, notifications and reports.
2. Create the MySQL schema, including audit columns and role permissions.
3. Set the API base URL in `lib/core/constants/api_constants.dart` and replace
   sample repositories with `ApiService` calls.
4. Implement a real `LocationService` only after privacy approval, permission
   handling and an approved map provider are in place.
5. Add production authentication with secure token storage and role-based access
   for administrators.
6. Integrate emergency dispatch only after a written agreement with the
   responsible services, verified contact provisioning and audit logging.
7. Add push/SMS/email delivery through an approved notification provider.
8. Replace preview statistics and chart placeholders with reporting endpoints.
9. Add integration, widget and end-to-end tests against the live API.

---

## Data and privacy notes

- All names, phone numbers, plates and incident records in the UI are fictional
  samples. They are defined in `lib/core/constants/sample_data.dart`.
- Location coordinates are nullable in the shared models so a future approved
  GPS workflow can populate them without a schema rewrite.
- The preview never asks for location permission and never stores input.
- The emergency screen contains no real emergency phone numbers.
- Administrator export and broadcast controls are disabled/preview-only.

---

## License and attribution

Prepared as an academic/project preview for Taungoo road-safety planning.
Flutter, Material icons and the bundled `cupertino_icons` font remain under their
respective licenses.
