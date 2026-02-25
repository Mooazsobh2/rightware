$ErrorActionPreference = 'Stop'

$defines = Join-Path (Get-Location) 'dart_defines.json'

if (-not (Test-Path $defines)) {
  Write-Host "Missing dart_defines.json"
  Write-Host "Create it by copying dart_defines.example.json -> dart_defines.json and set SECRET_KEY."
  exit 1
}

flutter run --dart-define-from-file="$defines"

