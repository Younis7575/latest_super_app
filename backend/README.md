# Super App backend

The API for the Flutter app in `../younis_super`, and its admin panel. Laravel 13, Filament 5, MySQL.

## Start it

```bash
./serve.sh
```

- Admin panel: http://localhost:8000/admin. The account is `ADMIN_EMAIL` / `ADMIN_PASSWORD` in `.env`.
- API: http://localhost:8000/api
- Demo customer, vendor and driver accounts: see the comment at the top of `database/seeders/DemoSeeder.php`.

## First time on another computer

Needs PHP 8.3 or newer, Composer and MySQL.

```bash
composer install
cp .env.example .env      # then fill in the database, ADMIN_EMAIL and ADMIN_PASSWORD
php artisan key:generate
php artisan migrate --seed
php artisan storage:link
```

Demo shops and accounts are added when `APP_ENV=local`, or on a live server with `SEED_DEMO=true` and a `DEMO_PASSWORD`.

## Live site

https://superapp.creativeitpark.org, admin panel at `/admin`. Every push to `main` that changes `backend/` runs the tests on
GitHub and, when they pass, puts the new version live (`.github/workflows/deploy.yml`). If anything fails, the old version stays.

The live settings are the GitHub secret `LIVE_ENV`. `deploy/setup-secrets.sh` makes all secrets once; run it again to change them.
The hosting shows its own short browser check before the admin panel; the API used by the app is not affected.

On the server: `releases/` (last three versions), `storage/` (uploads), `private/` (settings), `public_html/` (what visitors see).

## Connect the app

The address is `Api.host` in `younis_super/lib/constants/api.dart`; that is what the app uses by default.
To use the backend on this computer, give its address when you run or build:

```bash
flutter run --dart-define=API_HOST=http://localhost:8000   # iOS simulator
flutter run --dart-define=API_HOST=http://10.0.2.2:8000    # Android emulator
```


## Mini apps

Turn each one on or off, rename or sort it under Admin, Mini apps.

Banking, betting, bike, car rental (Carlink and Bike Rental), doctor, lawyer, fitness, fundraising, interior design and E-School each have
`routes/apps/<name>.php`, a controller in `app/Http/Controllers/Api/Apps`, a seeder in `database/seeders/Apps`
and a test in `tests/Feature/Apps`. Files in `routes/apps` and `database/seeders/Apps` load by themselves.

E-School (Admin, School) has one school. Make a student out of any account under Students, or mark a class "open for new
students": whoever opens the app for the first time is put there. Exam keys and results of online exams stay on the server
until they are due. Files up to 10 MB can be handed in, so the server needs `upload_max_filesize` 10M and `post_max_size` 110M; `serve.sh` sets them from `php.d/uploads.ini`, a live server needs them in its own php.ini.

Twitter, Instagram and Reddit share one feed (Admin, Twitter, Instagram, Reddit). Reddit itself refuses apps without an
account of their own, so its topics are written in the admin panel. Songs and the rows of the Music screen are under Admin,
Songs and Music home sections. The chatbot needs `GEMINI_API_KEY` in `.env`; until then it says that it is not set up.

News, weather, live TV, YouTube, podcasts, astrology and search are not served from here: the app talks to those companies
directly.

## Web pages for the app

`/register#driver` and `/register#vendor` (sign-up), `/preview/share/...` (shared links), `/stripe` (tells the customer
that card payment is not switched on), and the policy, terms, contact and support pages from Admin, Pages.

`APP_TIMEZONE` must be your own time zone: the app shows times exactly as the server sends them.

## Tests

They use their own database, `superapp_test`, and never touch the real one.

```bash
php artisan test
```

## Optional keys

| What | Where | Without it |
|---|---|---|
| Firebase service account | `storage/app/private/firebase.json` (never commit it) | No push messages. Everything else works. |
| Google Maps key | Admin, Settings | Address search uses OpenStreetMap, which is only for light use |
| Zoom account | `ZOOM_*` in `.env`, then restart `serve.sh` | The Zoom mini app says it is not set up yet |
| SMS sender (Twilio) | Admin, Settings > Keys, three `twilio_*` keys | Codes are only written to `storage/logs` on a local computer |

Before going live: `APP_ENV=production`, `APP_DEBUG=false`, your real `APP_URL`, and a new admin password.

## Firebase

Project `superapp-4f02e`, used for push messages (FCM) only. Accounts, login, orders, driver positions, driver offers and chat are all in this application's own database; the app asks for live data at `live/*` and `chat/messages` every 4 seconds.

- "Sign in with Google" uses Google's own token, checked here in `app/Services/Firebase.php`; the account is one of ours.
- Own messages: admin panel > Marketing > Push notifications.
- iPhones receive push only after an APNs key (Apple Developer account) is uploaded in Project settings > Cloud Messaging.
- Phone codes come from this server (`otp_gateway` = `sms` in Settings), not from Firebase.
- A release build needs the SHA-1 and SHA-256 of its own signing key in Project settings, then a new `google-services.json`.
