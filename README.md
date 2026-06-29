# ImageSqueeze — Flutter Web Frontend

Beautiful, responsive Flutter Web UI for the ImageSqueeze platform.

---

## Screens

| Screen | Route | Description |
|--------|-------|-------------|
| Auth | `/` (unauthenticated) | Login + register tabs |
| Dashboard | `/` (authenticated) | Stats + upload widget |
| History | `/history` | Compression history |

---

## Design

- **Palette:** Deep navy bg · Electric violet primary · Cyan accent
- **Fonts:** Space Grotesk (display) · Inter (body)
- **Signature:** Circular savings arc meter on compression result
- **Responsive:** Sidebar nav on desktop → bottom nav on mobile (<768px)

---

## Setup

### 1. Add fonts to pubspec.yaml

Download and add Space Grotesk + Inter to `assets/fonts/` OR use the Google Fonts package:

```bash
flutter pub add google_fonts
```

Then in `theme.dart`, replace `fontFamily: 'SpaceGrotesk'` with `GoogleFonts.spaceGrotesk()`.

### 2. Set your API URL

Create a `.env` or set via `--dart-define` at build time:

```bash
flutter build web --dart-define=API_BASE_URL=https://your-app.koyeb.app/api/v1
```

### 3. Run locally

```bash
flutter pub get
flutter run -d chrome
```

### 4. Build for production

```bash
flutter build web --dart-define=API_BASE_URL=https://your-app.koyeb.app/api/v1
```

### 5. Deploy to Firebase Hosting

```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login
firebase login

# Init (select Hosting, use build/web as public dir)
firebase init hosting

# Deploy
firebase deploy --only hosting
```

---

## Project structure

```
lib/
├── main.dart                    # Entry point + router
├── core/
│   └── theme.dart               # Colors, typography, ThemeData
├── providers/
│   ├── auth_provider.dart       # Login, register, JWT state
│   └── compression_provider.dart# Upload, compress, history state
├── services/
│   └── api_service.dart         # Dio HTTP client
├── screens/
│   ├── auth_screen.dart         # Login/register UI
│   ├── home_screen.dart         # Responsive nav shell
│   ├── dashboard_screen.dart    # Stats + compress
│   └── history_screen.dart      # History list
└── widgets/
    └── upload_widget.dart       # Drop zone + controls + result card
```
