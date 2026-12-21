# ARUNIBAKAB Holistic Healthcare Foundation — Clinic App (Phase 1)

Adaptive Flutter application (Web PWA + future Android APK & Windows Desktop) with:
- Constant-Admin Email OTP authentication
- Automatic isolated per-company Google Drive database sync
- Cloudflare Worker Security Shield (Layer 7)
- Multi-company setup (Tile 1) & Admin-only Role Management (Tile 2)
- Adaptive Dashboard layout matching desktop & mobile screens

## Adding the Foundation Brand Logo Later (3 Quick Steps)
Currently, no logo is rendered beside "ARUNIBAKAB Holistic Healthcare Foundation". Whenever you are ready to add one:
1. Upload your logo file into the repository at `assets/brand_logo.png`.
2. In `pubspec.yaml`, uncomment the `assets:` lines (`- assets/brand_logo.png`).
3. In `lib/theme/app_theme.dart`, change `showBrandLogo` from `false` to `true` and set `brandLogoAssetPath = 'assets/brand_logo.png'`.

## Deployment
Push to `main` to trigger `.github/workflows/deploy-web.yml`, which compiles Flutter Web (`--dart-define=BACKEND_API_URL`) and publishes automatically to Cloudflare Pages.
