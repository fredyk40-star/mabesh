# GMPC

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

## Supabase migrations

Apply database migrations in numeric order. After migration `007`, run
[`008_random_member_codes.sql`](../supabase/migrations/008_random_member_codes.sql)
in the Supabase SQL Editor to assign new members unique random eight-digit
codes (for example, `GMPC-12345678`). Existing member codes are not changed.

## App icon and display name

The square launcher icon is derived from `assets/images/logo.png` and saved as
`assets/images/app_icon.png`. Regenerate the Android, iOS, web, Windows, and
macOS icons after changing it with:

```powershell
dart run flutter_launcher_icons
```

The Linux desktop window also uses the bundled square icon. Platform display
names are set in each platform's native project files; internal package and
application identifiers remain `gmpc_treasurer`.

## Getting Started

See the [Flutter documentation](https://docs.flutter.dev/) for general
development guidance.
