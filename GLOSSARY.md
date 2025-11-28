# CodeRadar – Project Glossary (Terms, Meanings, and Usage)

This glossary lists the key terms, classes, widgets, services, and patterns used across the CodeRadar project, with brief meanings and where they are used.

Tip: File and symbol links jump directly to the source.

---

## Core Flutter Concepts

- Widget
  - Meaning: The basic building block of Flutter UI. Everything is a widget.
  - Use: All screens/components are widgets, e.g. [`LoginScreen`](lib/screens/login_screen.dart), [`DashboardScreen`](lib/screens/dashboard_screen.dart), [`ProfileScreen`](lib/screens/profile_screen.dart), [`ContestsScreen`](lib/screens/contest_screen.dart), [`NewsScreen`](lib/screens/news_screen.dart), [`NewsDetailScreen`](lib/screens/news_detail_screen.dart), [`SplashScreen`](lib/screens/splash_screen.dart).

- StatelessWidget
  - Meaning: A widget with immutable configuration; it doesn’t hold state.
  - Use: [`NewsDetailScreen`](lib/screens/news_detail_screen.dart), top-level [`MyApp`](lib/main.dart) (app wrapper).

- StatefulWidget
  - Meaning: A widget that holds mutable state and can rebuild via `setState`.
  - Use: [`LoginScreen`](lib/screens/login_screen.dart), [`RegisterScreen`](lib/screens/register_screen.dart), [`DashboardScreen`](lib/screens/dashboard_screen.dart), [`ProfileScreen`](lib/screens/profile_screen.dart), [`ContestsScreen`](lib/screens/contest_screen.dart), [`NewsScreen`](lib/screens/news_screen.dart), [`SplashScreen`](lib/screens/splash_screen.dart).

- State<T>
  - Meaning: The mutable state object for a StatefulWidget of type T.
  - Use: `_LoginScreenState` in [`LoginScreen`](lib/screens/login_screen.dart), `_DashboardScreenState` in [`DashboardScreen`](lib/screens/dashboard_screen.dart), etc.

- BuildContext
  - Meaning: Handle to the location of a widget in the widget tree; used for theming, navigation, and building child widgets.
  - Use: `build(BuildContext context)` across all widgets; navigation calls like `Navigator.pushReplacement(context, ...)`.

- build
  - Meaning: Method that describes how to display the widget in terms of other widgets.
  - Use: All widget classes (files under [lib/screens/](lib/screens/)) and root app in [`lib/main.dart`](lib/main.dart).

- setState
  - Meaning: Notifies Flutter that state has changed and the widget should rebuild.
  - Use: Form submission, loading toggles, and UI updates in [`LoginScreen`](lib/screens/login_screen.dart), [`DashboardScreen`](lib/screens/dashboard_screen.dart), [`ProfileScreen`](lib/screens/profile_screen.dart), [`ContestsScreen`](lib/screens/contest_screen.dart), [`NewsScreen`](lib/screens/news_screen.dart).

- initState / dispose
  - Meaning: Lifecycle hooks for initialization and cleanup in `State`.
  - Use: Timers, fetching, controller setup/cleanup in screens like [`SplashScreen`](lib/screens/splash_screen.dart), [`ContestsScreen`](lib/screens/contest_screen.dart), [`DashboardScreen`](lib/screens/dashboard_screen.dart).

- async / await / Future
  - Meaning: Dart’s asynchronous programming primitives.
  - Use: Network calls, Firebase calls, and navigation flows across services and screens; e.g. `_login()` in [`LoginScreen`](lib/screens/login_screen.dart).

- Timer / Duration
  - Meaning: Schedule code to run in the future or periodically.
  - Use: Splash navigation delay in [`SplashScreen`](lib/screens/splash_screen.dart); contest countdown refresh in [`ContestsScreen`](lib/screens/contest_screen.dart).

---

## Navigation and Routing

- Navigator
  - Meaning: Manages a stack of routes for in-app navigation.
  - Use: `Navigator.push`, `Navigator.pushReplacement` in [`LoginScreen`](lib/screens/login_screen.dart), [`ProfileScreen`](lib/screens/profile_screen.dart), [`ContestScreen`](lib/screens/contest_screen.dart), [`NewsScreen`](lib/screens/news_screen.dart), [`DashboardScreen`](lib/screens/dashboard_screen.dart), [`SplashScreen`](lib/screens/splash_screen.dart).

- MaterialPageRoute
  - Meaning: A route that transitions with a Material-style animation.
  - Use: `MaterialPageRoute(builder: (_) => DashboardScreen(...))` etc. in screens like [`LoginScreen`](lib/screens/login_screen.dart).

- RouteAware
  - Meaning: Mixin to observe route changes in a widget.
  - Use: Implemented by `_DashboardScreenState` in [`DashboardScreen`](lib/screens/dashboard_screen.dart).

---

## App Structure and Scaffolding

- MaterialApp
  - Meaning: Top-level app widget that sets themes, routes, and navigation.
  - Use: Configured in [`MyApp`](lib/main.dart).

- Scaffold
  - Meaning: Provides the basic visual layout structure (app bar, body, FAB, etc.).
  - Use: All major screens use a `Scaffold`, e.g. [`LoginScreen`](lib/screens/login_screen.dart), [`DashboardScreen`](lib/screens/dashboard_screen.dart), [`ProfileScreen`](lib/screens/profile_screen.dart), [`ContestsScreen`](lib/screens/contest_screen.dart), [`NewsScreen`](lib/screens/news_screen.dart), [`NewsDetailScreen`](lib/screens/news_detail_screen.dart).

- AppBar
  - Meaning: Top navigation bar in a Scaffold.
  - Use: Screens with titles and toolbar actions like [`NewsScreen`](lib/screens/news_screen.dart), [`ContestsScreen`](lib/screens/contest_screen.dart), [`ProfileScreen`](lib/screens/profile_screen.dart).

- SafeArea
  - Meaning: Inset child content to avoid system UI (notches, status bars).
  - Use: Auth screens like [`LoginScreen`](lib/screens/login_screen.dart), [`RegisterScreen`](lib/screens/register_screen.dart).

- SingleChildScrollView
  - Meaning: Scrolls a single child (useful for forms and long content).
  - Use: Auth screens (`Login`, `Register`) and detail pages; see [`LoginScreen`](lib/screens/login_screen.dart).

---

## Common UI Widgets

- Text / RichText
  - Meaning: Display text on screen.
  - Use: Everywhere, e.g. titles, labels, error messages in all screens.

- Image.asset / Image.network
  - Meaning: Display images from assets or network.
  - Use: Logo via [`Branding.logoAsset`](lib/branding.dart) in auth/splash; article images in [`NewsScreen`](lib/screens/news_screen.dart), [`NewsDetailScreen`](lib/screens/news_detail_screen.dart).

- Hero
  - Meaning: Shared element transition animation between screens.
  - Use: Logo hero `tag: 'coderadar_logo'` in [`SplashScreen`](lib/screens/splash_screen.dart), [`LoginScreen`](lib/screens/login_screen.dart), [`RegisterScreen`](lib/screens/register_screen.dart).

- Icon / Icons
  - Meaning: Material iconography.
  - Use: Buttons, list items, cards; e.g. platform icons in [`DashboardScreen`](lib/screens/dashboard_screen.dart), UI affordances across screens.

- TextField / TextEditingController
  - Meaning: Input field and its controller for accessing text.
  - Use: Email/password inputs in [`LoginScreen`](lib/screens/login_screen.dart), [`RegisterScreen`](lib/screens/register_screen.dart); handle edits in [`ProfileScreen`](lib/screens/profile_screen.dart).

- InputDecoration / OutlineInputBorder
  - Meaning: Style configuration for TextFields.
  - Use: Consistent form styling in auth screens; see [`LoginScreen`](lib/screens/login_screen.dart).

- ElevatedButton / TextButton / IconButton
  - Meaning: Interactive buttons (filled, text-only, icon-only).
  - Use: Primary CTAs and actions across all screens (e.g., submit/login, refresh); see [`LoginScreen`](lib/screens/login_screen.dart), [`NewsScreen`](lib/screens/news_screen.dart).

- GestureDetector / InkWell
  - Meaning: Detects taps and gestures on any widget.
  - Use: Tappable cards and links; see profile edits in [`ProfileScreen`](lib/screens/profile_screen.dart), news tiles in [`NewsScreen`](lib/screens/news_screen.dart).

- Container / SizedBox / Padding / Align / Center
  - Meaning: Layout and spacing primitives.
  - Use: Throughout UI for spacing and layout.

- Row / Column / Expanded / Spacer
  - Meaning: Flex layout widgets for horizontal/vertical arrangement.
  - Use: Card content, headers, bottom nav bars; see [`DashboardScreen`](lib/screens/dashboard_screen.dart), [`ContestsScreen`](lib/screens/contest_screen.dart), [`NewsScreen`](lib/screens/news_screen.dart).

- ClipRRect
  - Meaning: Rounded clipping for child content.
  - Use: Rounded news images in [`NewsScreen`](lib/screens/news_screen.dart).

- BoxDecoration / BorderRadius / BoxShadow
  - Meaning: Container styling for card-like UI.
  - Use: Cards and chips; e.g. platform cards in [`DashboardScreen`](lib/screens/dashboard_screen.dart).

- CircularProgressIndicator
  - Meaning: Loading spinner.
  - Use: Loading states for auth and data fetching; see [`LoginScreen`](lib/screens/login_screen.dart), [`NewsScreen`](lib/screens/news_screen.dart).

- SnackBar / ScaffoldMessenger
  - Meaning: Temporary messages displayed at the bottom of the screen.
  - Use: Error feedback for URL launches and operations; see [`NewsDetailScreen`](lib/screens/news_detail_screen.dart), [`DashboardScreen`](lib/screens/dashboard_screen.dart).

---

## Theming and Branding

- ThemeData
  - Meaning: App-wide theme configuration.
  - Use: Defined in [`MyApp`](lib/main.dart).

- GoogleFonts
  - Meaning: Use Google Fonts in Flutter widgets.
  - Use: Typography across UI; see any screen like [`LoginScreen`](lib/screens/login_screen.dart).

- [`AppColors`](lib/theme.dart)
  - Meaning: Centralized color palette (background, surface, text, accent).
  - Use: Styling across all screens.

- [`Branding`](lib/branding.dart)
  - Meaning: Centralized branding info (logo path).
  - Use: Splash/Auth screens for logo.

---

## Firebase and Data

- Firebase.initializeApp
  - Meaning: Initializes Firebase SDK; required before using Firebase services.
  - Use: In [`main()`](lib/main.dart).

- [`FirebaseService`](lib/firebase_service.dart)
  - Meaning: Project service wrapper for Firebase Auth/Firestore/Storage.
  - Use: Login, register, user data, handles; used in [`LoginScreen`](lib/screens/login_screen.dart), [`ProfileScreen`](lib/screens/profile_screen.dart), [`DashboardScreen`](lib/screens/dashboard_screen.dart), [`AuthWrapper`](lib/auth_wrapper.dart).

- [`User1`](lib/models/user.dart)
  - Meaning: App’s user model (id, name, email, avatar, etc.).
  - Use: Passed across screens like [`DashboardScreen`](lib/screens/dashboard_screen.dart), [`ProfileScreen`](lib/screens/profile_screen.dart), [`ContestsScreen`](lib/screens/contest_screen.dart), [`NewsScreen`](lib/screens/news_screen.dart).

- AuthWrapper
  - Meaning: Decides the initial screen based on auth state.
  - Use: [`AuthWrapper`](lib/auth_wrapper.dart) navigates to dashboard or login after splash.

---

## Services and APIs

- [`CompetitiveApiService`](lib/services/competitive_api_service.dart)
  - Meaning: Fetches profiles/stats from Codeforces/LeetCode/GeeksforGeeks (and more).
  - Use: Aggregation in [`DashboardScreen`](lib/screens/dashboard_screen.dart).

- [`CompetitiveProfile`](lib/services/competitive_api_service.dart)
  - Meaning: Data model for a competitive programming profile.
  - Use: Rendering platform cards in [`DashboardScreen`](lib/screens/dashboard_screen.dart).

- [`ContestService`](lib/services/contest_service.dart)
  - Meaning: Fetches upcoming programming contests.
  - Use: Data in [`ContestsScreen`](lib/screens/contest_screen.dart).

- [`NewsService`](lib/services/news_service.dart)
  - Meaning: Fetches tech news articles (title, description, link, image).
  - Use: Data in [`NewsScreen`](lib/screens/news_screen.dart) and detail in [`NewsDetailScreen`](lib/screens/news_detail_screen.dart).

- [`AvatarService`](lib/services/avatar_service.dart)
  - Meaning: Provides avatar catalog and builders.
  - Use: Avatar selection and rendering in [`DashboardScreen`](lib/screens/dashboard_screen.dart), [`ProfileScreen`](lib/screens/profile_screen.dart).

- [`use_of_api.dart`](lib/services/use_of_api.dart)
  - Meaning: Example usage of competitive API service.
  - Use: Demo calls for Codeforces, LeetCode, GfG.

---

## URL Launching

- url_launcher / canLaunchUrl / launchUrl
  - Meaning: Open external URLs in browser or external apps.
  - Use: Open profiles and articles; see [`DashboardScreen._launchProfileUrl`](lib/screens/dashboard_screen.dart), [`NewsDetailScreen._open`](lib/screens/news_detail_screen.dart), [`ContestsScreen`](lib/screens/contest_screen.dart).

---

## Charts and Visualization

- fl_chart
  - Meaning: Charting library for Flutter (bar/pie/line).
  - Use: Activity and distribution charts in [`DashboardScreen`](lib/screens/dashboard_screen.dart).
  - Design notes: [CHART_COLOR_IMPROVEMENTS.md](CHART_COLOR_IMPROVEMENTS.md).

---

## Screen-Specific Terms

- [`SplashScreen`](lib/screens/splash_screen.dart)
  - Meaning: Entry screen with logo animation and delayed navigation to auth wrapper.
  - Use: App launch flow.

- [`LoginScreen`](lib/screens/login_screen.dart)
  - Meaning: Email/password login UI with validation and loading state.
  - Use: Auth entry.

- [`RegisterScreen`](lib/screens/register_screen.dart)
  - Meaning: New account creation UI.
  - Use: Auth onboarding.

- [`DashboardScreen`](lib/screens/dashboard_screen.dart)
  - Meaning: Main overview: user header, stats, competitive profiles, charts, bottom nav.
  - Use: Post-login home.

- [`ProfileScreen`](lib/screens/profile_screen.dart)
  - Meaning: Edit/view user profile (avatar and handles).
  - Use: Account management.

- [`ContestsScreen`](lib/screens/contest_screen.dart)
  - Meaning: Upcoming contests list with countdown and external links.
  - Use: Contest discovery.

- [`NewsScreen`](lib/screens/news_screen.dart) and [`NewsDetailScreen`](lib/screens/news_detail_screen.dart)
  - Meaning: Tech news feed and article details.
  - Use: Content consumption.

---

## Layout, Styling, and Utilities

- EdgeInsets
  - Meaning: Padding/margins definition.
  - Use: Everywhere for spacing.

- Border / BorderSide
  - Meaning: Borders around containers/cards.
  - Use: Cards and sections; e.g., platform cards in [`DashboardScreen`](lib/screens/dashboard_screen.dart).

- Color / Colors
  - Meaning: Color constants for UI.
  - Use: Alongside [`AppColors`](lib/theme.dart) across UI.

- BoxFit
  - Meaning: How images are inscribed into space.
  - Use: `BoxFit.contain` for logo, `BoxFit.cover` for news images.

- errorBuilder (Image)
  - Meaning: Custom fallback on image load error.
  - Use: Logo/news images in [`LoginScreen`](lib/screens/login_screen.dart), [`RegisterScreen`](lib/screens/register_screen.dart), [`NewsScreen`](lib/screens/news_screen.dart), [`NewsDetailScreen`](lib/screens/news_detail_screen.dart).

---

## Error Handling and Feedback

- try/catch
  - Meaning: Exception handling in Dart.
  - Use: URL launching and network calls, e.g. [`NewsDetailScreen._open`](lib/screens/news_detail_screen.dart), [`DashboardScreen._launchProfileUrl`](lib/screens/dashboard_screen.dart), services.

- SnackBar messages
  - Meaning: Instant feedback to user on transient operations.
  - Use: Link open failures, etc.

---

## Platform and Build

- AndroidManifest.xml
  - Meaning: Android app metadata and permissions.
  - Use: [android/app/src/main/AndroidManifest.xml](android/app/src/main/AndroidManifest.xml) (launch intent, embedding, queries).

- Info.plist / Xcode project
  - Meaning: iOS/macOS app metadata and build configuration.
  - Use: [ios/Runner/Info.plist](ios/Runner/Info.plist), [ios/Runner.xcodeproj](ios/Runner.xcodeproj/project.pbxproj), [macos/Runner.xcodeproj](macos/Runner.xcodeproj/project.pbxproj), [macos/Runner/Base.lproj/MainMenu.xib](macos/Runner/Base.lproj/MainMenu.xib).

- CMake / Runner (desktop)
  - Meaning: Build setup for Linux/Windows/macOS runners.
  - Use: [linux/CMakeLists.txt](linux/CMakeLists.txt), [linux/runner/my_application.cc](linux/runner/my_application.cc), [linux/runner/my_application.h](linux/runner/my_application.h), [windows/flutter/CMakeLists.txt](windows/flutter/CMakeLists.txt).

- Web manifest / index
  - Meaning: PWA metadata and entry HTML.
  - Use: [web/manifest.json](web/manifest.json), [web/index.html](web/index.html).

- pubspec.yaml
  - Meaning: Package metadata, dependencies, assets.
  - Use: [pubspec.yaml](pubspec.yaml) defines versions and libraries used across the app.

---

## Project-Specific Domain Terms

- Handle (Competitive Handle)
  - Meaning: Username/identifier on platforms like Codeforces/LeetCode/GfG.
  - Use: Stored via [`FirebaseService`](lib/firebase_service.dart), edited in [`ProfileScreen`](lib/screens/profile_screen.dart), sanitized/used in [`DashboardScreen`](lib/screens/dashboard_screen.dart).

- Avatar
  - Meaning: Visual identifier for user profile.
  - Use: Provided by [`AvatarService`](lib/services/avatar_service.dart); selected in `avatar_selection_screen.dart` (referenced by dashboard/profile).

- Profile Card (Platform Card)
  - Meaning: UI card summarizing competitive stats per platform.
  - Use: Built in [`DashboardScreen`](lib/screens/dashboard_screen.dart) using [`CompetitiveProfile`](lib/services/competitive_api_service.dart).

- Stats / Charts
  - Meaning: Aggregated metrics and visuals (Solved, Rating, Distribution).
  - Use: Sections `_buildStatsSection`, `_buildCodingActivity`, `_buildPlatformDistribution` in [`DashboardScreen`](lib/screens/dashboard_screen.dart).

- Contest
  - Meaning: Upcoming programming competition with start time and link.
  - Use: Data from [`ContestService`](lib/services/contest_service.dart), displayed by [`ContestsScreen`](lib/screens/contest_screen.dart).

- News Article
  - Meaning: Tech news item with title, description, source, publishedAt, url, image.
  - Use: Data from [`NewsService`](lib/services/news_service.dart), displayed in [`NewsScreen`](lib/screens/news_screen.dart), opened in [`NewsDetailScreen`](lib/screens/news_detail_screen.dart).

---

## Notable Methods and Patterns (by usage)

- `_validate()` (forms)
  - Meaning: Local validation for inputs before submission.
  - Use: [`LoginScreen._validate`](lib/screens/login_screen.dart).

- `_login()` (auth)
  - Meaning: Perform Firebase login and navigate on success.
  - Use: [`LoginScreen._login`](lib/screens/login_screen.dart).

- `_openAvatarSelection()` (profile/dashboard)
  - Meaning: Navigate to avatar selection and update chosen avatar.
  - Use: In [`DashboardScreen`](lib/screens/dashboard_screen.dart), [`ProfileScreen`](lib/screens/profile_screen.dart).

- `_launchProfileUrl(String url)` / `_open(String url, BuildContext)`
  - Meaning: Open external URLs (profiles, articles).
  - Use: [`DashboardScreen`](lib/screens/dashboard_screen.dart), [`NewsDetailScreen`](lib/screens/news_detail_screen.dart).

- `_buildStatCard(...)`, `_buildPlatformCard(...)`
  - Meaning: UI builders for consistent cards.
  - Use: [`DashboardScreen`](lib/screens/dashboard_screen.dart).

- `_buildHandleCard(...)`
  - Meaning: UI builder for a single platform handle row.
  - Use: [`ProfileScreen`](lib/screens/profile_screen.dart).

- `AuthWrapper` flow
  - Meaning: Resolve initial route based on auth presence.
  - Use: [`AuthWrapper`](lib/auth_wrapper.dart) after [`SplashScreen`](lib/screens/splash_screen.dart).

---

## Constants and Configuration

- `AppColors.background`, `surface`, `textPrimary`, `textSecondary`, `primaryAccent`, `destructiveAccent`
  - Meaning: Centralized color scheme for coherent dark theme.
  - Use: Across all widgets; defined in [`AppColors`](lib/theme.dart).

- `Branding.logoAsset`
  - Meaning: Asset path for app logo.
  - Use: Splash/Auth hero image; defined in [`Branding`](lib/branding.dart).

- `version: 1.0.0+1`
  - Meaning: App semantic version and build number.
  - Use: In [pubspec.yaml](pubspec.yaml); referenced by platform targets.

- `APPLICATION_ID` / bundle identifiers
  - Meaning: Platform-specific app identifiers.
  - Use: Linux app id in [linux/CMakeLists.txt](linux/CMakeLists.txt), iOS/macOS in Xcode configs, Android package in manifests/Gradle.

---

## Development and Tooling Terms

- Hot Reload / Hot Restart
  - Meaning: Quickly apply code changes during development.
  - Use: Run via VS Code/Android Studio, reflected live in UI.

- Lints
  - Meaning: Static analysis rules for code style and safety.
  - Use: Enabled via [analysis_options.yaml](analysis_options.yaml) with `flutter_lints`.

- .dart_tool / build
  - Meaning: Tooling and build output directories.
  - Use: Generated by Flutter; ignored via [.gitignore](.gitignore).

---

If you want this glossary extended with new project-specific terms (e.g., newly added services or components), keep adding entries here and link them to their source files.