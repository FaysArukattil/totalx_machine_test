# Total-X Machine Test

Flutter application with Firebase Google Sign-In and user management, built using **MVC** architecture and **Provider** state management.

## Features

- **Custom Splash & Branded 3D Loader**: Animated Total-X splash screen (single 360° spin on the X badge) and a custom 3D glass `AppLoader` across sign-in, initial load, pull-to-refresh, pagination, add/edit, delete, and sign-out states.
- **Google Sign-In (Firebase Auth)**: Persistent auth session via `AuthGate` with sign-in cancellation handling and logout confirmation dialog.
- **User Management (CRUD)**:
  - Add, edit, and delete users with Name, `+91` Phone Number, Age, and optional profile photo (Camera / Gallery).
  - Double-tap protection on Save and form validation (`Validators`).
- **Lazy Loading Pagination**: Loads users in pages of 10 ordered by `createdAt` descending with scroll-threshold fetching and ID deduplication.
- **Debounced Search**: Case-insensitive search by name or phone number with a 400ms `Debouncer` and instant clear button.
- **Age Category Sorting**: Filter by `All`, `Age: Below 60` (`younger`), or `Age: 60 and above` (`older`), combinable with search.
- **Owner-Scoped Security**: Every user record is stamped with `ownerId` (`uid`), so each signed-in account can only view, create, edit, and delete its own records.
- **Offline Handling**: Connectivity checks with clear "No Internet Connection" alert dialogs across Sign-In, Home, Add/Edit, and Delete flows.

## Architecture

```
lib/
├── main.dart
├── app.dart
├── firebase_options.dart
├── core/
│   ├── constants/   # app_colors, app_strings, app_assets
│   ├── theme/       # app_theme
│   └── utils/       # validators, debouncer, snackbar, network
├── models/          # user_model
├── services/        # auth_service, user_service, storage_service
├── controllers/     # auth_controller, user_list_controller, add_user_controller
└── views/
    ├── splash/      # splash_view
    ├── auth/        # login_view
    ├── home/        # home_view, widgets/ (user_tile, search_bar, sort_sheet)
    ├── add_user/    # add_user_dialog
    └── widgets/     # app_button, app_loader, app_text_field, empty_state
```

## Setup

1. **Install dependencies**:
   ```bash
   flutter pub get
   ```
2. **Firebase configuration**:
   - Configure Firebase for Android using `flutterfire configure` (generates `lib/firebase_options.dart` and `android/app/google-services.json`).
   - Add your debug/release SHA-1 & SHA-256 keys in Firebase Console for Google Sign-In.
   - Enable **Google** sign-in provider in Firebase Authentication.
3. **Firestore Security Rules**:
   ```
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /users/{userId} {
         allow read, update, delete: if request.auth != null
           && resource.data.ownerId == request.auth.uid;
         allow create: if request.auth != null
           && request.resource.data.ownerId == request.auth.uid;
       }
     }
   }
   ```
4. **Run the app**:
   ```bash
   flutter run
   ```

## Tests & Build

```bash
flutter analyze
flutter test
flutter build apk --release
```

The release APK is generated at `build/app/outputs/flutter-apk/app-release.apk`.

## Assumptions & Notes

- **Local image storage**: Picked photos are saved locally in the app's documents directory (`user_images/`) and only the file name is stored in Firestore. Photos persist across app restarts on the same device, but will not appear on another device or after an uninstall.
- **Age threshold**: Age **60 and above** counts as `older`, and **below 60** counts as `younger` (following the PDF requirement rather than the Figma sample's 25).
- **Phone format**: Accepts 10-digit numbers with a persistent `+91` prefix.
