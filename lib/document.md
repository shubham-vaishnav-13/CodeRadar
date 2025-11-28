# CodeRadar – Full Technical Documentation

This document explains the entire CodeRadar Flutter project: structure, features, flows, platform setup, and how each part works. Links open files and symbols directly in the workspace.

- Project root: [README.md](README.md)
- App entrypoint: [lib/main.dart](lib/main.dart)
- Theme: [lib/theme.dart](lib/theme.dart)
- Screens: [lib/screens/](lib/screens/)
- Services: [lib/services/](lib/services/)
- Platform configs: [android/](android/), [ios/](ios/), [macos/](macos/), [windows/](windows/), [linux/](linux/), [web/](web/)
- Dependencies: [pubspec.yaml](pubspec.yaml)

---

## 1) Tech Stack and Versions

- Flutter: 3.32.5, Dart: 3.8.1 (see [.metadata](.metadata))
- Mobile: Android, iOS
- Desktop: Windows, macOS, Linux
- Web: Flutter Web
- Backend: Firebase (Auth, Firestore, Storage)
- HTTP: `http` client
- UI: `google_fonts`, `fl_chart`
- Links:
  - Dependencies: [pubspec.yaml](pubspec.yaml)
  - Flutter metadata: [.metadata](.metadata)

---

## 2) Project Structure

- App entrypoint: [lib/main.dart](lib/main.dart)
- Theme and colors: [lib/theme.dart](lib/theme.dart)
- Models: [lib/models/user.dart](lib/models/user.dart) (class [`User1`](lib/models/user.dart))
- Firebase integration: [lib/firebase_service.dart](lib/firebase_service.dart)
- Screens:
  - Splash: [lib/screens/splash_screen.dart](lib/screens/splash_screen.dart)
  - Login: [lib/screens/login_screen.dart](lib/screens/login_screen.dart)
  - Register: [lib/screens/register_screen.dart](lib/screens/register_screen.dart)
  - Dashboard: [lib/screens/dashboard_screen.dart](lib/screens/dashboard_screen.dart)
  - Profile: [lib/screens/profile_screen.dart](lib/screens/profile_screen.dart)
  - Contests: [lib/screens/contest_screen.dart](lib/screens/contest_screen.dart)
  - News: [lib/screens/news_screen.dart](lib/screens/news_screen.dart), [lib/screens/news_detail_screen.dart](lib/screens/news_detail_screen.dart)
- Services:
  - Competitive profiles: [lib/services/competitive_api_service.dart](lib/services/competitive_api_service.dart) (classes: [`CompetitiveApiService`](lib/services/competitive_api_service.dart), [`CompetitiveProfile`](lib/services/competitive_api_service.dart))
  - News: [lib/services/news_service.dart](lib/services/news_service.dart) (classes: [`NewsService`](lib/services/news_service.dart), `NewsArticle`)
  - Avatars: [lib/services/avatar_service.dart](lib/services/avatar_service.dart)
  - Usage example: [lib/services/use_of_api.dart](lib/services/use_of_api.dart)
- Docs: [IMPROVEMENTS_COMPLETED.md](IMPROVEMENTS_COMPLETED.md), [CHART_COLOR_IMPROVEMENTS.md](CHART_COLOR_IMPROVEMENTS.md), [PROJECT_NOTES.md](PROJECT_NOTES.md)

---

## 3) Application Startup and Global Theme

- Entrypoint: [`main()`](lib/main.dart) initializes Firebase and runs [`MyApp`](lib/main.dart).
- Global MaterialApp: [`MyApp`](lib/main.dart) sets title and theme and routes to Splash.
- Theme:
  - Colors, styles, branding from [`AppColors`](lib/theme.dart) and [`Branding`](lib/theme.dart).

Flow:
1. Splash → auth routing → dashboard or login based on auth state.
2. Firebase initialized before UI.

Key files:
- [lib/main.dart](lib/main.dart)
- [lib/theme.dart](lib/theme.dart)
- [lib/screens/splash_screen.dart](lib/screens/splash_screen.dart)

---

## 4) Authentication, User Model, and Firebase

- User model: [`User1`](lib/models/user.dart)
- Firebase bridge: [lib/firebase_service.dart](lib/firebase_service.dart)
- Auth UI:
  - Login: [lib/screens/login_screen.dart](lib/screens/login_screen.dart)
  - Register: [lib/screens/register_screen.dart](lib/screens/register_screen.dart)

Splash → Auth:
- Splash uses a timed animation, then navigates:
  - See [`SplashScreen`](lib/screens/splash_screen.dart) using `Navigator.pushReplacement` to the auth wrapper/entry.

Register screen:
- Shows logo via [`Branding.logoAsset`](lib/theme.dart)
- Submits to Firebase Auth and stores user in Firestore (via [`FirebaseService`](lib/firebase_service.dart))
- File: [lib/screens/register_screen.dart](lib/screens/register_screen.dart)

---

## 5) Dashboard: Data, UI, Charts, and Profiles

File: [lib/screens/dashboard_screen.dart](lib/screens/dashboard_screen.dart) (class [`DashboardScreen`](lib/screens/dashboard_screen.dart))

- Dependencies:
  - Firebase for user and handles: [`FirebaseService`](lib/firebase_service.dart)
  - Competitive profiles API: [`CompetitiveApiService`](lib/services/competitive_api_service.dart)
  - Charts: `fl_chart`
  - URL launcher: `url_launcher`
  - Avatars: [lib/services/avatar_service.dart](lib/services/avatar_service.dart), plus `avatar_selection_screen.dart`

### 5.1 Handles Normalization and Sanitization

Normalization code:
- Lowercases platform keys and sanitizes handle values (removes domains, slashes, @).
- Source: See the sanitize logic near lines 68 in dashboard:
  - [`DashboardScreen` sanitize logic](lib/screens/dashboard_screen.dart)

What it does:
- Accepts inputs like “https://codeforces.com/profile/tourist” or “@tourist”
- Produces “tourist”
- Normalizes platform keys: “CodeForces”, “codeforce” → “codeforces”
- Platforms supported: Codeforces, LeetCode, GeeksForGeeks, CodeChef

Why:
- Makes API calls consistent and resilient to different user input formats.

### 5.2 Competitive Profiles Aggregation

- Calls [`CompetitiveApiService`](lib/services/competitive_api_service.dart) to fetch:
  - Codeforces, LeetCode, GeeksforGeeks (CodeChef planned)
- Merges results into a list of [`CompetitiveProfile`](lib/services/competitive_api_service.dart)
- Displays cards per platform with:
  - Platform icon/color
  - Username
  - Solved count
  - Rating / Max rating (where available)
  - Profile URL button (opens externally via [`DashboardScreen._launchProfileUrl`](lib/screens/dashboard_screen.dart))

UI snippet for platform card header:
- See usage of `_getPlatformColor` and `_getPlatformIcon` and open-in-new icon
  - Source: [`DashboardScreen` profile card header](lib/screens/dashboard_screen.dart)

Open profile URL:
- Safely launches external URL; shows SnackBar on failure:
  - [`DashboardScreen._launchProfileUrl`](lib/screens/dashboard_screen.dart)

### 5.3 Stats, Activity, and Charts

- Stats cards show totals like problems solved, rating, contests, etc.
  - Section builder: [`DashboardScreen._buildStatsSection`](lib/screens/dashboard_screen.dart)
- Coding Activity bar/line chart:
  - Section builder: [`DashboardScreen._buildCodingActivity`](lib/screens/dashboard_screen.dart)
- Platform Distribution pie chart:
  - Section builder: [`DashboardScreen._buildPlatformDistribution`](lib/screens/dashboard_screen.dart)
- Color consistency and legends as documented in [CHART_COLOR_IMPROVEMENTS.md](CHART_COLOR_IMPROVEMENTS.md)

### 5.4 Profile and Avatar UI on Dashboard

- Avatar:
  - Build avatar widget: [`AvatarService.buildAvatarWidget`](lib/services/avatar_service.dart)
  - Get avatar by ID: [`AvatarService.getAvatarById`](lib/services/avatar_service.dart)
- Edit avatar:
  - Tapping avatar opens selection via `_openAvatarSelection` (in Dashboard file).
- User header UI:
  - Name/email display in [`DashboardScreen._buildUserProfile`](lib/screens/dashboard_screen.dart)

### 5.5 Lifecycle and Cleanup

- HTTP client disposal:
  - [`CompetitiveApiService.dispose`](lib/services/competitive_api_service.dart) invoked in [`DashboardScreen.dispose`](lib/screens/dashboard_screen.dart)

---

## 6) Profile Screen

File: [lib/screens/profile_screen.dart](lib/screens/profile_screen.dart)

- Displays:
  - Avatar, name, email, and handle cards for each platform
- Handle cards:
  - LeetCode, Codeforces, GeeksforGeeks, CodeChef
- Styling via [`AppColors`](lib/theme.dart) and Google Fonts

Key UI elements:
- Name and email typography
- Scrollable layout
- Designed to pair with Dashboard’s normalized handles

---

## 7) Contests Screen

File: [lib/screens/contest_screen.dart](lib/screens/contest_screen.dart)

- Loads upcoming contests (API service layer referenced in docs)
- Live countdown timers updated via a `Timer`
- Bottom navigation:
  - “Contests” active; “News” navigates to News screen:
    - Triggers `Navigator.pushReplacement` to [`NewsScreen`](lib/screens/news_screen.dart)
- Lifecycle:
  - Cancels `_timer` in `dispose`:
    - See [`_ContestScreenState.dispose`](lib/screens/contest_screen.dart)

---

## 8) News: Listing and Detail

Screens:
- List: [lib/screens/news_screen.dart](lib/screens/news_screen.dart) (class [`NewsScreen`](lib/screens/news_screen.dart))
- Detail: [lib/screens/news_detail_screen.dart](lib/screens/news_detail_screen.dart) (class [`NewsDetailScreen`](lib/screens/news_detail_screen.dart))

Service:
- [`NewsService`](lib/services/news_service.dart) returns `Future<List<NewsArticle>>`
  - Referenced by [`NewsScreen._service`](lib/screens/news_screen.dart)

NewsScreen:
- Fetches on `initState`:
  - `final _service = NewsService();`
  - `_future = _service.fetchTechNews();`

NewsDetailScreen:
- Opens external links safely with `url_launcher`:
  - [`NewsDetailScreen._open`](lib/screens/news_detail_screen.dart)
- Shows:
  - Optional hero image (with fallback)
  - Title, description, metadata
  - Open in browser action

---

## 9) Competitive API Service

File: [lib/services/competitive_api_service.dart](lib/services/competitive_api_service.dart)

Classes:
- Model: [`CompetitiveProfile`](lib/services/competitive_api_service.dart)
- Client: [`CompetitiveApiService`](lib/services/competitive_api_service.dart)

Features:
- HTTP client lifecycle management (`http.Client`)
- Retry logic:
  - `maxRetries = 3`, `retryDelay = 2s`
- Endpoints:
  - Codeforces (official)
  - LeetCode (3rd-party)
  - GeeksforGeeks (3rd-party)
- Returns uniform [`CompetitiveProfile`](lib/services/competitive_api_service.dart) objects

Usage example:
- [lib/services/use_of_api.dart](lib/services/use_of_api.dart)

Data fields:
- `platform`, `username`, `solved`, `rating?`, `maxRating?`, `profileUrl?`, `raw?`

Error handling:
- Friendly errors up to caller
- Retries on transient failures
- Dispose: [`CompetitiveApiService.dispose`](lib/services/competitive_api_service.dart)

---

## 10) Splash Screen

File: [lib/screens/splash_screen.dart](lib/screens/splash_screen.dart)

- Animations:
  - Fade and scale on logo
- Branding:
  - Uses [`Branding.logoAsset`](lib/theme.dart)
- Navigation:
  - After a delay, navigates to auth entry point
- Disposal:
  - Disposes animation controller in `dispose`

---

## 11) Theming and Branding

File: [lib/theme.dart](lib/theme.dart)

- Colors:
  - [`AppColors`](lib/theme.dart):
    - background, surface, textPrimary/Secondary, primaryAccent, destructive
- Branding:
  - [`Branding`](lib/theme.dart) for logo asset path
- Typography:
  - Google Fonts Poppins across screens

Usage:
- All screens import and use `AppColors` and `GoogleFonts`

---

## 12) URL Launching

- External profile links and news links use `url_launcher`
- Examples:
  - Dashboard profile URLs: [`DashboardScreen._launchProfileUrl`](lib/screens/dashboard_screen.dart)
  - News detail: [`NewsDetailScreen._open`](lib/screens/news_detail_screen.dart)

Error feedback:
- Catch errors and show SnackBars

---

## 13) Charts (fl_chart)

- Types used:
  - Bar chart for activity
  - Pie chart for platform distribution
- Styling and color choices:
  - Documented in [CHART_COLOR_IMPROVEMENTS.md](CHART_COLOR_IMPROVEMENTS.md)
- Builders:
  - Activity: [`DashboardScreen._buildCodingActivity`](lib/screens/dashboard_screen.dart)
  - Distribution: [`DashboardScreen._buildPlatformDistribution`](lib/screens/dashboard_screen.dart)

---

## 14) Assets

- Declared in [pubspec.yaml](pubspec.yaml) under `flutter/assets`:
  - `assets/images/`
- Android splash placeholder: [android/app/src/main/res/drawable/splash_logo.xml](android/app/src/main/res/drawable/splash_logo.xml)

---

## 15) Platform-Specific Configuration

### 15.1 Android

- Gradle (top-level): [android/build.gradle.kts](android/build.gradle.kts)
- Firebase config: [android/app/google-services.json](android/app/google-services.json)
- Permissions (profile build): [android/app/src/profile/AndroidManifest.xml](android/app/src/profile/AndroidManifest.xml)
- Build output path customization for subprojects (build dir moved under project root `build/`)

Run:
- `flutter run -d android`

Bundle ID:
- Default package: `com.example.coderadar` (from Firebase json, and iOS configs)
  
### 15.2 iOS

- Project: [ios/Runner.xcodeproj](ios/Runner.xcodeproj)
- Workspace: [ios/Runner.xcworkspace](ios/Runner.xcworkspace)
- Info.plist: [ios/Runner/Info.plist](ios/Runner/Info.plist)
- Assets:
  - Launch images: [ios/Runner/Assets.xcassets/LaunchImage.imageset](ios/Runner/Assets.xcassets/LaunchImage.imageset)
- Build settings show `PRODUCT_BUNDLE_IDENTIFIER = com.example.coderadar`
- App lifecycle (Swift): [`AppDelegate.swift`](ios/Runner.xcodeproj/project.pbxproj) reference and [ios/Runner/Base.lproj/Main.storyboard](ios/Runner/Base.lproj/Main.storyboard)

Run:
- `flutter run -d ios`

### 15.3 macOS

- Project: [macos/Runner.xcodeproj](macos/Runner.xcodeproj)
- App Info:
  - [macos/Runner/Configs/AppInfo.xcconfig](macos/Runner/Configs/AppInfo.xcconfig)
    - `PRODUCT_NAME = coderadar`
    - `PRODUCT_BUNDLE_IDENTIFIER = com.example.coderadar`
    - `PRODUCT_COPYRIGHT = Copyright © 2025 com.example. All rights reserved.`
- Window UI: [macos/Runner/Base.lproj/MainMenu.xib](macos/Runner/Base.lproj/MainMenu.xib)
- Swift sources:
  - `AppDelegate.swift`, `MainFlutterWindow.swift` (see references in project file)
- Build settings include signing, Swift version, optimization flags

Run:
- `flutter run -d macos`

### 15.4 Windows

- CMake: [windows/CMakeLists.txt](windows/CMakeLists.txt)
  - `BINARY_NAME "coderadar"`
- Runner metadata: [windows/runner/Runner.rc](windows/runner/Runner.rc)
  - CompanyName, ProductName, Version, Copyright
- Main entry: [windows/runner/main.cpp](windows/runner/main.cpp)
  - Window title "coderadar"
- Flutter Windows integration: [windows/flutter/CMakeLists.txt](windows/flutter/CMakeLists.txt)

Run:
- `flutter run -d windows`

### 15.5 Linux

- CMake: [linux/CMakeLists.txt](linux/CMakeLists.txt)
  - `BINARY_NAME "coderadar"`, `APPLICATION_ID "com.example.coderadar"`
- GTK runner:
  - [linux/runner/my_application.cc](linux/runner/my_application.cc)
  - [linux/runner/my_application.h](linux/runner/my_application.h)
  - Window title "coderadar"
- Flutter Linux integration:
  - [linux/flutter/CMakeLists.txt](linux/flutter/CMakeLists.txt)

Run:
- `flutter run -d linux`

### 15.6 Web

- Index: [web/index.html](web/index.html)
- Manifest: [web/manifest.json](web/manifest.json)
- Title: “coderadar”, icons, theme color set

Run:
- `flutter run -d chrome`

---

## 16) Navigation and Bottom Navigation

- Dashboard, Contests, News, Profile form the main areas.
- Bottom navigation examples:
  - Contests screen shows active “Contests” and link to “News”:
    - See bottom bar builder in [lib/screens/contest_screen.dart](lib/screens/contest_screen.dart)

---

## 17) Error Handling and UX Feedback

- SnackBars on failure:
  - Dashboard external URL open failures: [`DashboardScreen._launchProfileUrl`](lib/screens/dashboard_screen.dart)
  - News detail link open failures: [`NewsDetailScreen._open`](lib/screens/news_detail_screen.dart)
- Loading states:
  - NewsScreen uses `Future<List<NewsArticle>>` and shows progress while loading.

---

## 18) How Data Flows (End-to-End)

- Authentication:
  - User signs in/up → [`FirebaseService`](lib/firebase_service.dart) updates Firestore.
- Handles:
  - Stored on user document in Firestore → loaded by Dashboard → normalized by sanitize logic.
- Profiles:
  - Dashboard calls [`CompetitiveApiService`](lib/services/competitive_api_service.dart) with normalized handles
  - Service fetches data (with retry) and returns [`CompetitiveProfile`](lib/services/competitive_api_service.dart)
  - Dashboard renders profile cards and aggregates numbers for charts/stats.
- Contests:
  - Contests fetched (service referenced in docs) and displayed with timers.
- News:
  - [`NewsService`](lib/services/news_service.dart) fetches articles → listed in [`NewsScreen`](lib/screens/news_screen.dart) → opened in [`NewsDetailScreen`](lib/screens/news_detail_screen.dart).

---

## 19) Commands: Build & Run

- Get packages:
  - `flutter pub get`
- Run debug:
  - Android: `flutter run -d android`
  - iOS: `flutter run -d ios`
  - macOS: `flutter run -d macos`
  - Windows: `flutter run -d windows`
  - Linux: `flutter run -d linux`
  - Web: `flutter run -d chrome`
- VS Code:
  - Use Run and Debug panel or integrated terminal.

---

## 20) Notable Code References (Quick Links)

- App entrypoint: [`main()`](lib/main.dart), [`MyApp`](lib/main.dart)
- Splash: [`SplashScreen`](lib/screens/splash_screen.dart)
- Dashboard:
  - [`DashboardScreen`](lib/screens/dashboard_screen.dart)
  - Normalization/sanitize logic (handles input cleaning): [lib/screens/dashboard_screen.dart](lib/screens/dashboard_screen.dart)
  - Launch URLs: [`DashboardScreen._launchProfileUrl`](lib/screens/dashboard_screen.dart)
  - Stats/Charts builders: [`DashboardScreen._buildStatsSection`](lib/screens/dashboard_screen.dart), [`DashboardScreen._buildCodingActivity`](lib/screens/dashboard_screen.dart), [`DashboardScreen._buildPlatformDistribution`](lib/screens/dashboard_screen.dart)
  - Dispose (cleanup): [`DashboardScreen.dispose`](lib/screens/dashboard_screen.dart)
- Profile: [lib/screens/profile_screen.dart](lib/screens/profile_screen.dart)
- Contests: [lib/screens/contest_screen.dart](lib/screens/contest_screen.dart)
- News: [`NewsScreen`](lib/screens/news_screen.dart), [`NewsDetailScreen`](lib/screens/news_detail_screen.dart)
- Services:
  - Competitive: [`CompetitiveApiService`](lib/services/competitive_api_service.dart), [`CompetitiveProfile`](lib/services/competitive_api_service.dart)
  - News: [`NewsService`](lib/services/news_service.dart)
  - Avatars: [`AvatarService`](lib/services/avatar_service.dart)
- Theme: [`AppColors`](lib/theme.dart), [`Branding`](lib/theme.dart)
- API usage example: [lib/services/use_of_api.dart](lib/services/use_of_api.dart)

---

## 21) Release and Branding

- Version: `1.0.0+1` ([pubspec.yaml](pubspec.yaml))
- Product name:
  - macOS: [macos/Runner/Configs/AppInfo.xcconfig](macos/Runner/Configs/AppInfo.xcconfig) → `PRODUCT_NAME = coderadar`
  - Windows: resource metadata in [windows/runner/Runner.rc](windows/runner/Runner.rc)
  - Linux: [linux/CMakeLists.txt](linux/CMakeLists.txt) → `BINARY_NAME "coderadar"`
  - Web: [web/index.html](web/index.html) and [web/manifest.json](web/manifest.json)
- Bundle/Application IDs:
  - iOS/macOS: `com.example.coderadar` (see Xcode project files and [macos/Runner/Configs/AppInfo.xcconfig](macos/Runner/Configs/AppInfo.xcconfig))
  - Linux app ID: `com.example.coderadar` ([linux/CMakeLists.txt](linux/CMakeLists.txt))

---

## 22) Notes and Future Work

- Consider advanced state management (Provider/Riverpod/Bloc).
- Add offline caching and more robust error screens.
- Unit/integration tests.
- Push notifications for contests.

Reference docs:
- [PROJECT_NOTES.md](PROJECT_NOTES.md)
- [IMPROVEMENTS_COMPLETED.md](IMPROVEMENTS_COMPLETED.md)
- [CHART_COLOR_IMPROVEMENTS.md](CHART_COLOR_IMPROVEMENTS.md)