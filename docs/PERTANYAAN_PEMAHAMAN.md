# Pertanyaan Pemahaman Pertemuan 15

Nama: Marselinus Dewadaru

NIM: 2313012

## 1. Apa perbedaan responsive design dan adaptive design?

Responsive design menyesuaikan ukuran, posisi,
dan susunan komponen berdasarkan ruang layar.

Adaptive design memilih bentuk antarmuka berdasarkan
karakteristik perangkat atau ukuran layar. Contohnya,
NavigationBar pada layar kecil dan NavigationRail
pada layar besar.

## 2. Mengapa NavigationRail lebih sesuai untuk layar besar dibanding NavigationBar?

NavigationRail menggunakan area di sisi layar
sehingga ruang horizontal pada desktop dan tablet
dapat dimanfaatkan lebih baik.

NavigationBar berada di bagian bawah sehingga
lebih mudah dijangkau pada perangkat mobile.

## 3. Apa fungsi LayoutBuilder?

LayoutBuilder memberikan informasi constraints
dari parent widget. Informasi tersebut digunakan
untuk menentukan layout sesuai ruang yang tersedia,
misalnya mengubah daftar tugas dari satu kolom
menjadi dua kolom.

## 4. Apa fungsi kIsWeb?

kIsWeb merupakan konstanta boolean Flutter
untuk mengetahui apakah aplikasi berjalan pada Web.

Pada UKMC Smart Task, konstanta ini digunakan
untuk menampilkan informasi platform aplikasi.

## 5. Mengapa Android dan Web sebaiknya mengakses REST API yang sama?

REST API yang sama memungkinkan kedua platform
menggunakan aturan pengelolaan data dan database
yang sama.

Perubahan pada satu platform dapat ditampilkan
pada platform lain setelah mengambil data terbaru.

## 6. Mengapa Flutter Web dapat mengalami CORS error tetapi APK Android tidak mengalami aturan browser yang sama?

Flutter Web berjalan pada browser yang menerapkan
same-origin policy dan aturan CORS.

APK Android menggunakan HTTP client native yang
tidak terikat aturan CORS browser. Android tetap
memiliki kebijakan keamanan jaringan tersendiri.

## 7. Apa fungsi --dart-define pada praktikum ini?

--dart-define memberikan nilai konfigurasi ketika
aplikasi dijalankan atau dibangun.

Parameter API_BASE_URL digunakan untuk menentukan
alamat REST API tanpa mengubah source code pada
setiap environment.

## 8. Apa perbedaan output flutter build apk dan flutter build web?

flutter build apk menghasilkan file APK yang
dapat dipasang pada perangkat Android.

flutter build web menghasilkan kumpulan file
statis untuk dipublikasikan melalui web hosting.

## 9. Apa isi utama folder build/web?

Folder build/web berisi index.html, JavaScript
hasil kompilasi Dart, flutter_bootstrap.js,
manifest, aset, font, ikon, dan komponen renderer
seperti CanvasKit.

Browser menggunakan file tersebut untuk
menjalankan Flutter Web.

## 10. Bagaimana membuktikan bahwa Android dan Web menggunakan database yang sama?

Buat tugas melalui Android, kemudian refresh Web
dan periksa apakah tugas yang sama muncul.

Ubah status tugas melalui Web, lalu refresh Android.

Apabila perubahan tampil pada kedua platform,
sinkronisasi melalui API dapat dibuktikan.

Pemeriksaan tambahan dapat dilakukan melalui
REST API dan database untuk memastikan kedua
platform mengakses record yang sama.

## 11. Mengapa fitur hardware tidak selalu identik pada Android dan Web walaupun menggunakan Flutter?

Setiap platform memiliki API sistem operasi,
perizinan, dan dukungan hardware yang berbeda.

Fitur hardware pada Web bergantung pada browser
dan izin pengguna. Android dapat menggunakan API
native melalui plugin yang sesuai.

Developer perlu memeriksa platform dan capability
sebelum menggunakan fitur hardware tertentu.

## 12. Mengapa HTTPS penting untuk deployment Web dan API?

HTTPS mengenkripsi komunikasi antara client dan
server sehingga data tidak dikirim dalam bentuk
plaintext selama transmisi.

HTTPS juga melindungi integritas komunikasi,
mendukung verifikasi identitas server, dan
menghindari mixed-content pada aplikasi Web.

## Referensi

Modul Pertemuan 15: Flutter Multi-Platform Android
dan Web Deployment, Pemrograman Basis Mobile,
Informatika UKMC, bagian 31 halaman 24.
