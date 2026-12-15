# Instalasi dan Penggunaan

## Android

1. Buka halaman GitHub Releases v1.0.0.
2. Unduh UKMC-Smart-Task-v1.0.0.apk.
3. Izinkan instalasi dari sumber tersebut jika diminta.
4. Pasang APK.
5. Buka aplikasi UKMC Smart Task.

Minimum Android SDK: 24.

Aplikasi membutuhkan internet untuk mengakses REST API.

## Web

Buka:

https://ukmc-smart-task-multiplatform.wasmer.app/

Tidak diperlukan instalasi tambahan.

## Penggunaan

1. Buka halaman Tasks.
2. Tekan Tambah tugas.
3. Isi judul, catatan, priority, dan deadline.
4. Simpan tugas.
5. Gunakan checkbox untuk mengubah status.
6. Gunakan menu opsi untuk edit atau hapus.
7. Tekan refresh untuk mengambil data terbaru.

## Development

Clone repository:

    git clone https://github.com/frytn13/ukmc-smart-task-multiplatform.git
    cd ukmc-smart-task-multiplatform
    cd ukmc_smart_task_multiplatform
    flutter pub get

Jalankan Flutter Web:

    flutter run -d chrome --dart-define=API_BASE_URL=https://ukmc-smart-task-multiplatform.wasmer.app

Jalankan Android Emulator:

    flutter run -d emulator-5554 --dart-define=API_BASE_URL=https://ukmc-smart-task-multiplatform.wasmer.app

## Backend Lokal

Siapkan PHP dengan PDO MySQL dan mbstring,
MariaDB, database, dan akun database.

Import backend_api/schema.sql ke database lokal.

Tetapkan environment variable:

- SMARTTASK_DB_HOST
- SMARTTASK_DB_PORT
- SMARTTASK_DB_NAME
- SMARTTASK_DB_USER
- SMARTTASK_DB_PASSWORD

Jalankan PHP server dari root repository:

    php -S 127.0.0.1:8085 -t backend_api

Endpoint Android Emulator:

    http://10.0.2.2:8085

Endpoint browser lokal:

    http://127.0.0.1:8085

Gunakan --dart-define=API_BASE_URL dengan endpoint
lokal tersebut untuk build debug.

Build release membutuhkan endpoint HTTPS.

Jangan menyimpan password database pada repository.
