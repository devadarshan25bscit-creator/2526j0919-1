# Formly

A clean, modular Flutter application configured for Android (and Web) with Material 3 theming, reusable widgets, strict linting, and a scalable feature-first architecture.

## Folder Structure

```text
lib/
├── main.dart                     # Application entry point
├── app/
│   ├── formly_app.dart           # Root MaterialApp, theming, and route wiring
│   ├── app_scope.dart            # InheritedWidget exposing app controllers
│   └── router/
│       └── app_router.dart       # Centralized named route definitions
├── core/
│   ├── constants/                # App metadata, breakpoints, spacing, radius & icon tokens
│   ├── storage/                  # FormlyLocalStore (SharedPreferences + InMemory fallback)
│   ├── theme/                    # Accessible blue/white/indigo Material 3 themes,
│   │                             # FormlyPalette extension, AppShadows & typography scale
│   └── utils/                    # Reusable validators and helpers
├── shared/
│   └── widgets/                  # Reusable UI components (AppButton, AppCard, AppIconBadge,
│                                 # AppScaffold, AppSectionHeader, AppTextField, EmptyStateView,
│                                 # FormlyLogoMark/Wordmark, StatusBadge)
└── features/
    ├── splash/
    │   └── presentation/screens/ # Branded animated SplashScreen
    ├── onboarding/
    │   ├── domain/               # OnboardingPageData & 3 curated intro slides
    │   └── presentation/
    │       ├── screens/          # OnboardingScreen (Skip, Back, Next / Get Started)
    │       └── widgets/          # OnboardingIllustrations & animated page indicator
    ├── auth/
    │   ├── data/                 # AuthRepository contract & InMemoryAuthRepository
    │   ├── domain/               # AuthUser model & AuthException
    │   └── presentation/
    │       ├── controllers/      # AuthController (signIn, register, guest, signOut)
    │       ├── screens/          # AuthScreen (Login / Register) & GuestAccessScreen
    │       └── widgets/          # AuthHeader, AuthErrorBanner, PasswordField
    ├── dashboard/
    │   ├── data/                 # GuidesRepository & curated seed guides
    │   ├── domain/               # GuideCategory & FormGuide models
    │   └── presentation/
    │       ├── controllers/      # Dashboard, GuideProgress & DocumentChecklist controllers
    │       ├── screens/          # DashboardScreen, GuideDetailScreen & GuideWalkthroughScreen
    │       └── widgets/          # GreetingBanner, QuickActions, CategoryChip, GuideDetailSections
    ├── navigation/
    │   └── presentation/
    │       ├── controllers/      # NavigationController (5 bottom tabs)
    │       └── screens/          # MainShellScreen (IndexedStack + NavigationBar)
    ├── explore/
    │   ├── domain/               # ExploreFeedFilter & GuideSortOption
    │   └── presentation/
    │       ├── screens/          # ExploreGuidesScreen (popular, latest, recommended, sort)
    │       └── widgets/          # CategoryBrowseCard, ExploreGuideCard, ExploreSortSheet
    ├── saved/
    │   └── presentation/screens/ # SavedGuidesScreen (Bookmarks, Checklists, Recent tabs)
    ├── search/
    │   └── presentation/
    │       ├── controllers/      # FormlySearchController (instant search, suggestions, recents)
    │       └── screens/          # FormlySearchScreen (multi-field search & empty states)
    ├── assistant/
    │   ├── domain/               # AssistantMessage, AssistantIntent & suggestion models
    │   ├── data/                 # FormlyAssistantEngine (offline, verified-guide Q&A)
    │   └── presentation/         # AssistantController & conversational AssistantScreen
    ├── quiz/
    │   ├── domain/               # QuizTopic (4 topics) & 16 multiple-choice questions
    │   └── presentation/         # QuizController, QuizScreen & animated QuizResultsView
    ├── profile/
    │   ├── domain/               # AppLanguage & ProfileDetails models
    │   └── presentation/
    │       ├── controllers/      # ProfileController (persisted details & language)
    │       ├── screens/          # ProfileScreen (My Dashboard) & ProfileSettingsScreen
    │       └── widgets/          # LearningProgressCard, GuidesSection, QuizScores & SavedForms sections
    ├── achievements/
    │   ├── domain/               # AchievementBadge, LearningMilestone, CompletionReward & DayActivity
    │   └── presentation/         # LearningRewardsController & calm LearningStreaksBadgesSection
    ├── reminders/
    │   ├── domain/               # ReminderItem, ReminderType & NotificationPreferences
    │   └── presentation/         # RemindersController, RemindersScreen & AddReminderSheet
    ├── forms/
    │   ├── data/                 # Repository interface, in-memory impl, seed data
    │   ├── domain/               # Immutable FormItem model and FormStatus enum
    │   └── presentation/
    │       ├── controllers/      # FormsController (ChangeNotifier)
    │       ├── screens/          # FormsHomeScreen, FormEditorScreen
    │       └── widgets/          # FormItemCard, SummaryStatTile
    └── settings/
        └── presentation/
            ├── controllers/      # ThemeController (ChangeNotifier)
            └── screens/          # SettingsScreen
```

## Common Commands

Run from `Common-Template/Source-Code/`:

```powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

Note: If `flutter` is not on your `PATH`, invoke `D:\flutter\bin\flutter.bat` or add `D:\flutter\bin` to your user `PATH`.

## Android Compatibility & Release

- Package / Application ID: `com.formly.formly`
- Display label: `Formly`
- Version: `1.0.0` (`versionCode: 1`), synced from `pubspec.yaml`
- App icons: adaptive launcher icon (`mipmap-anydpi-v26/ic_launcher.xml`) plus legacy density mipmaps (`mdpi`–`xxxhdpi`)
- Permissions: least-privilege offline manifest (`allowBackup="false"`, `usesCleartextTraffic="false"`, no unnecessary runtime permissions)
- Gradle Kotlin DSL configured with Java 17 / Kotlin JVM 17, R8 code shrinking, resource shrinking, and `android/app/proguard-rules.pro`.
- Release signing: copy `android/key.properties.example` to `android/key.properties` (gitignored) and provide your upload keystore to sign production builds; falls back to debug signing when `key.properties` is absent.
