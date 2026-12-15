# Hasil Pengujian

Tanggal pengembangan: 15 Desember 2026.

## Automated Testing

| Pengujian | Hasil |
| --- | --- |
| Backend assertions | 78/78 PASS |
| Flutter unit tests | 55/55 PASS |
| Flutter widget tests | 9/9 PASS |
| Total Flutter tests | 64/64 PASS |
| Flutter analyze | No issues found |

Pengujian otomatis dilakukan pada environment
development sebelum deployment production.

## Responsive Testing

| Pemeriksaan | Hasil |
| --- | --- |
| NavigationBar pada layar compact | PASS |
| NavigationRail mulai 800 px | PASS |
| Tasks satu kolom | PASS |
| Tasks dua kolom pada desktop | PASS |
| Dashboard responsive | PASS |

## Release Verification

| Pemeriksaan | Hasil |
| --- | --- |
| Android release build | PASS |
| APK checksum | PASS |
| Android APK installation | PASS |
| Android cold launch | PASS |
| Flutter Web release build | PASS |
| Wasmer deployment | PASS |
| MySQL schema import | PASS |
| REST API production GET | HTTP 200 |
| Production Web rendering | PASS |
| Task yang sama tampil pada Android dan Web | PASS |

## Integration Testing

Pengguna mengonfirmasi pengujian CRUD dan sinkronisasi
pada environment development berhasil.

Script acceptance integration tidak diselesaikan.
Hasil integrasi development dicatat sebagai
USER VERIFIED, bukan automated test PASS.

Screenshot production menunjukkan task yang sama
pada Android release dan Flutter Web.

Perubahan status dua arah pada production belum
terdokumentasi melalui screenshot.

Verifikasi lengkap seluruh operasi CRUD production
tidak dilakukan secara otomatis.

## Release Artifact

- Version: 1.0.0+1
- Package: com.ukmc.smarttask
- Emulator: Android API 36
- APK size: 51.2 MB
- Cold launch: 2356 ms

SHA-256:

    c40072e60ce88b47edbbeef9415cb1a40a5486f3f9ed11466236783e7f13dca7

## Dokumentasi Screenshot

[Unduh arsip 36 screenshot](Dokumentasi-Screenshot-UKMC-Smart-Task.zip)
