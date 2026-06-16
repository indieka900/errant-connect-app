# ErrandConnect Mobile

Flutter mobile client for the ErrandConnect trusted local task & verification marketplace.

## Stack

- Flutter 3.41+ / Dart 3.11+
- Riverpod (state management)
- GoRouter (navigation + auth guards)
- Dio (HTTP + token refresh interceptor)
- Flutter Secure Storage (tokens)
- Freezed + Json Serializable (models)
- Socket.IO client, image/file pickers, connectivity, maps (flutter_map)

## Setup

```bash
cd errantconnect_mobile
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

### API base URL

Default: `http://10.0.2.2:3000` (Android emulator → host machine).

Override at build/run time:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:3000
```

Or use the local `.env` file:

```bash
flutter run --dart-define-from-file=.env
```

For a physical Android device, set `API_BASE_URL` in `.env` to your machine's LAN IP, for example `http://192.168.1.170:3000`.

Start the existing NestJS backend from `Backend/` on port 3000.

## Project structure

See `lib/` — clean architecture per feature (`data` / `domain` / `presentation`).

- `FEATURE_INVENTORY.md` — full web+backend feature map
- `API_ENDPOINTS.md` — endpoints used by mobile

## Implemented screens

| Area | Screens |
|------|---------|
| Auth | Splash, Onboarding, Login, Register, Forgot/Reset password, Complete profile |
| Requester | Dashboard (live analytics), My tasks, Create task (scaffold), Payments, Wallet, Reviews |
| Helper | Dashboard (live analytics), Browse tasks, Applications, Assigned, Wallet, Subscription, Profile |
| Admin | Dashboard (live stats), Users, Helpers, Tasks, Payments, Withdrawals, Subscriptions, Verifications, Disputes, Reports, Templates, Badges, Locations, Audit logs, Risk flags |
| Shared | Notifications (live), Chat list + room, Task detail, Dispute, Profile, Settings, Help, Pricing |

## Remaining TODOs

See `FEATURE_INVENTORY.md` for the full checklist. Still open: landing/marketing page, task postpone picker on mobile, favorite requesters, badge self-evaluation, admin skills/categories CRUD forms, algorithm settings, milestones/invites UI, in-app subscription checkout, Socket.IO real-time, and dispute evidence upload on mobile task detail.

## Commands

```bash
flutter analyze
flutter test
flutter run
```
