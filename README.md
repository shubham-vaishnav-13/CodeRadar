# 📊 CodeRadar

A Flutter application designed to track and analyze competitive programming progress across multiple platforms including Codeforces, LeetCode, GeeksforGeeks, and more.

![Flutter](https://img.shields.io/badge/Flutter-3.32.5-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.8.1-0175C2?logo=dart)
![Firebase](https://img.shields.io/badge/Firebase-Enabled-FFCA28?logo=firebase)

## 🚀 Features

- **Multi-Platform Integration**: Track your progress across Codeforces, LeetCode, and GeeksforGeeks
- **Real-time Statistics**: View your problem-solving stats, ratings, and achievements
- **Firebase Authentication**: Secure user authentication and profile management
- **Contest Tracking**: Stay updated with upcoming competitive programming contests
- **News Feed**: Access tech and programming news powered by News API
- **Dark Theme UI**: Modern, eye-friendly interface with cyan accents
- **Profile Management**: Manage your competitive programming handles in one place

## 📱 Supported Platforms

| Platform | Status | Features |
|----------|--------|----------|
| Codeforces | ✅ Integrated | User stats, ratings, solved problems |
| LeetCode | ✅ Integrated | Problem count, user profile |
| GeeksforGeeks | ✅ Integrated | Practice stats, profile data |
| CodeChef | 🚧 Planned | Coming soon |

## 🛠️ Tech Stack

### Core
- **Framework**: Flutter 3.32.5
- **Language**: Dart 3.8.1
- **State Management**: Built-in Flutter state management

### Backend & Services
- **Authentication**: Firebase Auth 6.0.1
- **Database**: Cloud Firestore 6.0.0
- **Storage**: Firebase Storage 13.0.0
- **APIs**: HTTP 1.0.0 for platform integrations

### UI & Visualization
- **Fonts**: Google Fonts 6.3.0
- **Charts**: FL Chart 0.68.0
- **Icons**: Cupertino Icons 1.0.8

### Utilities
- **HTML Parsing**: HTML 0.15.6
- **URL Launcher**: URL Launcher 6.3.0

## 📋 Prerequisites

Before you begin, ensure you have the following installed:

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.32.5 or higher)
- [Dart SDK](https://dart.dev/get-dart) (3.8.1 or higher)
- [Android Studio](https://developer.android.com/studio) or [Xcode](https://developer.apple.com/xcode/) (for iOS)
- [Firebase account](https://firebase.google.com/) with a configured project

## 🚀 Getting Started

### 1. Clone the Repository

```bash
git clone <your-repository-url>
cd coderadar
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Firebase Setup

1. Create a new Firebase project at [Firebase Console](https://console.firebase.google.com/)
2. Add Android/iOS apps to your Firebase project
3. Download `google-services.json` (Android) and place it in `android/app/`
4. Download `GoogleService-Info.plist` (iOS) and place it in `ios/Runner/`
5. Enable Firebase Authentication and Firestore in your Firebase console

### 4. Run the App

```bash
# Run on connected device
flutter run

# Run on specific device
flutter devices
flutter run -d <device-id>

# Build for release
flutter build apk      # Android
flutter build ios      # iOS
```

## 📁 Project Structure

```
lib/
├── main.dart                          # App entry point
├── auth_wrapper.dart                  # Authentication routing
├── firebase_service.dart              # Firebase operations
├── theme.dart                         # App theming
├── models/
│   └── user.dart                      # User model
├── screens/
│   ├── splash_screen.dart             # Splash screen
│   ├── login_screen.dart              # User login
│   ├── register_screen.dart           # User registration
│   ├── dashboard_screen.dart          # Main dashboard
│   ├── profile_screen.dart            # User profile
│   ├── contest_screen.dart            # Contest tracking
│   ├── news_screen.dart               # News feed
│   ├── news_detail_screen.dart        # News article view
│   └── avatar_selection_screen.dart   # Avatar picker
└── services/
    ├── competitive_api_service.dart   # API integrations
    ├── contest_service.dart           # Contest management
    └── use_of_api.dart                # API utilities
```

## 🎨 Theme

CodeRadar uses a sleek dark theme with the following color scheme:

- **Background**: `#0D1117` (GitHub-inspired dark)
- **Surface**: `#161B22`
- **Primary**: `#5BC0BE` (Teal/Cyan accent)
- **Error**: `#FF6B6B` (Red)
- **Text**: `#E6EDF3` (Primary white)
- **Secondary Text**: `#7D8590` (Gray)

## 🔥 Firebase Configuration

### Firestore Structure

```
users/
  └── {userId}/
      ├── email: string
      ├── username: string
      ├── codeforcesHandle: string
      ├── leetcodeHandle: string
      ├── gfgHandle: string
      └── createdAt: timestamp
```

### Security Rules

Ensure you configure appropriate Firestore security rules in your Firebase console.

## 📊 API Integration

### Codeforces
- **API**: Official Codeforces API
- **Endpoints**: `user.info`, `user.status`
- **Rate Limit**: Respect API limits
- **Used In**: Dashboard Screen (`dashboard_screen.dart`), Profile Screen (`profile_screen.dart`) via `competitive_api_service.dart`

### LeetCode
- **API**: Third-party REST API (leetcode-api-pied.vercel.app)
- **Data**: User profile, solved problems
- **Used In**: Dashboard Screen (`dashboard_screen.dart`), Profile Screen (`profile_screen.dart`) via `competitive_api_service.dart`

### GeeksforGeeks
- **API**: Third-party REST API (geeks-for-geeks-api.vercel.app)
- **Data**: Practice statistics, profile info
- **Used In**: Dashboard Screen (`dashboard_screen.dart`), Profile Screen (`profile_screen.dart`) via `competitive_api_service.dart`

### News API
- **API**: News API (newsapi.org)
- **Endpoint**: `https://newsapi.org/v2/everything`
- **API Key**: Configured for tech and programming news
- **Features**: Latest articles, filtered by topics, sorted by publish date
- **Used In**: News Screen (`news_screen.dart`) and News Detail Screen (`news_detail_screen.dart`)

## 🔑 API Configuration

### News API Setup

1. The app uses News API for fetching tech and programming news
2. API Key is included in the service configuration
3. Default query parameters:
   - **Query**: Customizable (e.g., "tesla", "programming", "coding")
   - **From Date**: Last 30 days
   - **Sort By**: publishedAt (most recent first)

**Example API Call:**
```
https://newsapi.org/v2/everything?q=tesla&from=2025-10-17&sortBy=publishedAt&apiKey=f7f526b8b35141e18cb0414158b09170
```

**Note**: For production use, consider securing the API key using environment variables or Firebase Remote Config.

## 🧪 Testing

```bash
# Run tests
flutter test

# Run tests with coverage
flutter test --coverage
```

## 🏗️ Building for Production

### Android

```bash
# Build APK
flutter build apk --release

# Build App Bundle (recommended for Play Store)
flutter build appbundle --release
```

### iOS

```bash
flutter build ios --release
```

## 🐛 Troubleshooting

### Common Issues

**Firebase initialization error:**
- Ensure `google-services.json` is in the correct location
- Verify Firebase project configuration
- Run `flutter clean` and rebuild

**API timeout errors:**
- Check internet connection
- Verify API endpoints are accessible
- Increase timeout duration in service files

**Build errors:**
- Run `flutter clean`
- Delete `pubspec.lock` and run `flutter pub get`
- Update Flutter: `flutter upgrade`

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📝 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 📧 Contact

For questions or support, please open an issue in the repository.

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Firebase for backend services
- Competitive programming platforms for their APIs
- Open-source community for various packages

---

**Happy Coding! 🚀**
