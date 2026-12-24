# Store it (mobile)

Flutter app for the household catalog. Auth domain and data layers call Supabase directly.

## Immediate next step: login and register

After the [API](../api/) is deployed and checked in Postman (see [repo README](../README.md)), implement the **presentation** flow here:

- Sign-in and sign-up screens
- Wire to `SignIn`, `SignUp`, `GetCurrentUser`, and `SignOut` use cases
- Initialize Supabase in `main` via `SupabaseBootstrap` and `dart_defines.json` (see `dart_defines.example.json`)

Integration tests: `flutter test test/integration --dart-define-from-file=dart_defines.json`
