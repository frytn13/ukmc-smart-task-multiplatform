# Deployment

## Infrastruktur

| Komponen | Konfigurasi |
| --- | --- |
| Hosting | Wasmer Edge |
| Plan | Hobby |
| PHP | 8.3 |
| Database | MySQL 8.4 |
| Region | fr-roub1 |
| Branch | main |
| Protocol | HTTPS |

## Backend

Repository dihubungkan dengan Wasmer melalui GitHub.

Provider PHP menggunakan public sebagai document root.
Source backend berada di luar direktori publik.

Wasmer menyediakan environment variable:

- DB_HOST
- DB_PORT
- DB_NAME
- DB_USERNAME
- DB_PASSWORD

Database schema diimpor melalui Wasmer DB Explorer.

## Android Release

Jalankan dari direktori Flutter:

    flutter build apk --release --dart-define=API_BASE_URL=https://ukmc-smart-task-multiplatform.wasmer.app

Output:

    build/app/outputs/flutter-apk/app-release.apk

## Flutter Web Release

    flutter build web --release --base-href / --dart-define=API_BASE_URL=https://ukmc-smart-task-multiplatform.wasmer.app

Output build/web disalin ke direktori public.

Metadata .last_build_id tidak disertakan.

File PHP index.php, health.php, dan tasks.php
dipertahankan.

## Production Endpoints

- Website: /
- REST API: /tasks.php
- Health Check: /health.php

## Continuous Deployment

Push pada branch main memicu deployment otomatis
melalui integrasi GitHub dan Wasmer.

## APK Distribution

APK didistribusikan melalui GitHub Releases.

SHA256SUMS.txt digunakan untuk memeriksa
integritas APK.

## Batasan

Koneksi MySQL Wasmer menggunakan TLS, tetapi
verifikasi sertifikat server database dinonaktifkan
pada konfigurasi demonstrasi.

Konfigurasi ini tidak ditujukan untuk data sensitif.
