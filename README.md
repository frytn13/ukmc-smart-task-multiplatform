# UKMC Smart Task Multi-Platform

Aplikasi pengelolaan tugas berbasis Flutter untuk Android
dan Web dengan PHP REST API dan MySQL.

## Identitas Mahasiswa

| Keterangan | Informasi |
| --- | --- |
| Nama | Marselinus Dewadaru |
| NIM | 2313012 |
| Program Studi | Informatika |
| Universitas | Universitas Katolik Musi Charitas |
| Mata Kuliah | Pemrograman Berbasis Mobile |
| Praktikum | Pertemuan 15 |
| Versi | 1.0.0 |

## Akses Aplikasi

- [Website UKMC Smart Task](https://ukmc-smart-task-multiplatform.wasmer.app/)
- [Unduh Android APK](https://github.com/frytn13/ukmc-smart-task-multiplatform/releases/tag/v1.0.0)
- [REST API](https://ukmc-smart-task-multiplatform.wasmer.app/tasks.php)
- [Health Check](https://ukmc-smart-task-multiplatform.wasmer.app/health.php)

## Deskripsi

UKMC Smart Task merupakan aplikasi pengelolaan tugas
yang dapat digunakan pada Android dan Web.

Kedua platform menggunakan REST API dan database
yang sama. Perubahan data dapat ditampilkan pada
platform lain setelah pengguna melakukan refresh.

## Fitur

- Dashboard statistik tugas.
- Tambah, lihat, edit, dan hapus tugas.
- Priority Low, Medium, dan High.
- Deadline tugas.
- Status selesai dan belum selesai.
- Filter Semua, Belum, dan Selesai.
- Progres penyelesaian tugas.
- Responsive layout.
- Adaptive navigation.
- Sinkronisasi Android dan Web.

## Teknologi

| Komponen | Teknologi |
| --- | --- |
| Frontend | Flutter dan Dart |
| UI | Material 3 |
| Backend | PHP Native |
| Komunikasi | REST API dan JSON |
| Database lokal | MariaDB |
| Database online | MySQL 8.4 |
| Hosting | Wasmer Edge |
| Version Control | Git dan GitHub |
| Distribusi APK | GitHub Releases |

## Arsitektur

    Android APK       Flutter Web
         |                 |
         +--------+--------+
                  |
              HTTPS API
                  |
              PHP Native
                  |
                MySQL

## Struktur Repository

    ukmc-smart-task-multiplatform/
    ├── ukmc_smart_task_multiplatform/
    ├── backend_api/
    ├── public/
    ├── docs/
    ├── app.yaml
    ├── wasmer.toml
    ├── CHANGELOG.md
    └── README.md

## Dokumentasi

- [Dokumentasi Screenshot (ZIP)](docs/Dokumentasi-Screenshot-UKMC-Smart-Task.zip)
- [Arsitektur Sistem](docs/ARCHITECTURE.md)
- [REST API](docs/API_DOCUMENTATION.md)
- [Instalasi dan Penggunaan](docs/INSTALLATION.md)
- [Deployment](docs/DEPLOYMENT.md)
- [Hasil Pengujian](docs/TESTING.md)
- [Pertanyaan Pemahaman](docs/PERTANYAAN_PEMAHAMAN.md)
- [Changelog](CHANGELOG.md)

Arsip dokumentasi berisi 36 screenshot Android,
Web, responsive UI, deployment Wasmer, dan production.

## Hasil Pengembangan

| Pengujian | Hasil |
| --- | --- |
| Backend assertions | 78/78 PASS |
| Flutter unit tests | 55/55 PASS |
| Flutter widget tests | 9/9 PASS |
| Flutter analyze | No issues found |
| Android release build | PASS |
| Flutter Web release build | PASS |
| Deployment Wasmer | PASS |
| Konektivitas Android dan Web | PASS |

## Batasan

Aplikasi ditujukan untuk demonstrasi akademik.
API belum memiliki autentikasi dan seluruh pengguna
mengakses database demonstrasi bersama.

Sinkronisasi dilakukan melalui refresh, bukan WebSocket.

APK menggunakan debug signing untuk distribusi praktikum,
bukan publikasi Google Play.

Jangan memasukkan data pribadi atau informasi sensitif.

## Video Demonstrasi

Belum dilampirkan.
