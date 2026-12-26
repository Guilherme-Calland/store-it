# Store it (mobile)

Flutter app for the household catalog. Auth data layer calls the [Render API](../api/) (`/api/v1/auth/login` and `/register`).

## Configuration

Copy `dart_defines.example.json` to `dart_defines.json` and set `API_BASE_URL` to your deployed API (no trailing slash).

## Tests

Unit tests (no network):

```bash
flutter test test/features
```

Live API auth flow (data layer, no UI):

```bash
flutter test test/integration --dart-define-from-file=dart_defines.json
```

Requires `dart_defines.json` with `API_BASE_URL` (copy from `dart_defines.example.json`).

## Next steps

1. **Login and register UI** — Wire sign-in and sign-up screens to `SignIn`, `SignUp`, `GetCurrentUser`, and `SignOut` with `ApiAuthRemoteDataSource` and `ApiConfig.baseUrl`.
2. **Widget tests** — After the screens exist, add `testWidgets` for auth UI (mocked use cases/repository; not part of the integration command above).