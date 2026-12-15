# Arsitektur UKMC Smart Task

## Arsitektur Sistem

    Android / Flutter Web
              |
       Presentation Layer
              |
        Task Controller
              |
        Task API Service
              |
         HTTPS REST API
              |
          PHP Native
              |
        MySQL / MariaDB

Android dan Web menggunakan model, controller,
dan API service dari satu codebase Flutter.

## Lapisan Aplikasi

| Lapisan | Tanggung Jawab |
| --- | --- |
| Presentation | Dashboard, Tasks, About, dan form |
| Controller | State, filter, refresh, dan operasi tugas |
| Model | Representasi dan konversi data |
| Service | HTTP request dan response handling |
| Configuration | Endpoint API dan breakpoint |
| Backend | Validasi dan pengelolaan data |
| Database | Penyimpanan tugas |

## Struktur Flutter

    lib/
    ├── config/
    ├── controllers/
    ├── models/
    ├── screens/
    ├── services/
    ├── widgets/
    └── main.dart

## Responsive dan Adaptive UI

NavigationBar digunakan pada layar dengan lebar
di bawah 800 px.

NavigationRail digunakan mulai lebar 800 px.

Statistik dashboard ditampilkan secara horizontal
mulai lebar layar 1000 px.

Daftar tugas menggunakan dua kolom ketika area
konten mencapai lebar 1000 px.

## Sinkronisasi Data

1. Pengguna melakukan perubahan melalui UI.
2. Controller memanggil API service.
3. API service mengirim HTTP request.
4. PHP memvalidasi dan menyimpan perubahan.
5. Aplikasi mengambil data terbaru.
6. Platform lain menampilkan perubahan setelah refresh.

## Database

| Kolom | Fungsi |
| --- | --- |
| id | Primary key |
| title | Judul tugas |
| note | Catatan |
| priority | Prioritas tugas |
| deadline | Tenggat waktu |
| done | Status penyelesaian |
| created_at | Waktu pembuatan |
| updated_at | Waktu perubahan |
