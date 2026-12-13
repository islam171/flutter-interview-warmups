# [App name] — a Flutter REST client

[One sentence: what it is and who it is for.]

| ![list](docs/list.png) | ![offline](docs/offline.png) |
|------------------------|------------------------------|

## Run it

```
flutter pub get
flutter run --dart-define=USE_FAKES=true        # no network needed
flutter run --dart-define-from-file=env/prod.json
```

Release APK (arm64): see **Releases** → v1.0.1 — install on any Android phone.

## Architecture (five lines)

- `features/<name>/` — screen, ChangeNotifier, repository, per feature
- `core/api/` — ApiClient: Uri.https, 10 s timeout, sealed ApiException
- repositories behind interfaces; fakes for tests and demo mode
- storage: shared_preferences (settings), secure storage (token), file cache
- `flutter test`: [N] tests — models, error mapping, one widget test

Release APK (arm64): see **Releases** → v1.0.1 — install on any Android phone.

## Team
| Area | Owner | Reviewer |
|---|---|---|
| `core/api` & `features/catalogue` | Islam | Partner |
| `core/storage`, `features/auth` & `features/collection` | Partner | Islam |
| `features/settings` & `core/widgets` | Islam | Partner |
| `test/` & Release (`android/`, `env/`) | Partner | Islam |
