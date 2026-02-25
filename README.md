# Rightware Technical Task (Track A)

Flutter app that displays a list of shops from the provided API, with:
- Debounced search (name/description)
- Sort by ETA (asc) or minimum order (asc)
- Filter: Open only / All
- Clear button + "no results" state
- Loading, error, and empty states

## Tech
- Clean Architecture (data / domain / presentation)
- State management: Cubit (`flutter_bloc`)
- Networking: `dio`

## Configuration (do not commit secrets)
The API requires a `secretKey` header. Pass it at runtime using `--dart-define` (recommended).

### Recommended (automatic + not committed)
1) Copy `dart_defines.example.json` to `dart_defines.json`
2) Put the real value in `SECRET_KEY`
3) Run:

`flutter run --dart-define-from-file=dart_defines.json`

Or use the helper script:

`powershell -ExecutionPolicy Bypass -File tool/run.ps1`

### Direct
Run:

`flutter run --dart-define=SECRET_KEY=YOUR_SECRET_KEY_HERE`

Optional overrides:
- `--dart-define=BASE_URL=https://api.orianosy.com`
- `--dart-define=DEVICE_KIND=mobile`

### Android Studio / VS Code
- Android Studio: Run > Edit Configurations > Additional run args:
  `--dart-define-from-file=dart_defines.json`
- VS Code: add it to `args` in `.vscode/launch.json`.

## Notes
- API endpoint used: `GET /shop/test/find/all/shop?deviceKind=...`
- Availability badge shows **Open** when `availability == true`, otherwise **Closed**.
