# GMPC Welfare Treasurer

## Supabase configuration

Set the Supabase project URL and anon/publishable key in `.env`:

```dotenv
SUPABASE_URL=https://your-project-ref.supabase.co
SUPABASE_ANON_KEY=your-anon-or-publishable-key
```

Run Flutter commands from this directory and load the values with
`--dart-define-from-file`:

```powershell
flutter run --dart-define-from-file=.env
```

For a build, use the same flag, for example:

```powershell
flutter build apk --dart-define-from-file=.env
```

`.env` is ignored by Git so your local configuration is not committed.
Use only the Supabase anon/publishable key here; never use the `service_role`
key in the app.

## Getting Started

See the [Flutter documentation](https://docs.flutter.dev/) for general
development guidance.
