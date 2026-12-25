# Super App

One app with 75 mini apps, for iOS and Android. Its server is in `../backend`.

```bash
cp lib/constants/keys.example.dart lib/constants/keys.dart   # once; put your own keys in it
flutter pub get
flutter run
```

The server's address is `host` in `lib/constants/api.dart`; `--dart-define=API_HOST=http://localhost:8000` uses another one.

Optional Google Maps keys (the maps themselves are OpenStreetMap): `maps.key=...` in `android/local.properties`, and
`MAPS_KEY=...` in `ios/Flutter/Keys.xcconfig`. None of these files is in git.
