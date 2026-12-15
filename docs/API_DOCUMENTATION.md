# REST API Documentation

## Base URL

https://ukmc-smart-task-multiplatform.wasmer.app

## Endpoint

| Method | Endpoint | Fungsi |
| --- | --- | --- |
| GET | /tasks.php | Mengambil daftar tugas |
| POST | /tasks.php | Membuat tugas |
| PATCH | /tasks.php?id=ID | Memperbarui tugas |
| DELETE | /tasks.php?id=ID | Menghapus tugas |
| OPTIONS | /tasks.php | CORS preflight |

Request dengan body menggunakan Content-Type
application/json.

## GET Task

    curl https://ukmc-smart-task-multiplatform.wasmer.app/tasks.php

Contoh respons database kosong:

    {
      "success": true,
      "data": []
    }

## POST Task

Contoh request body:

    {
      "title": "Belajar Flutter",
      "note": "Mempelajari responsive UI",
      "priority": "High",
      "deadline": "2026-12-20"
    }

## PATCH Task

Contoh perubahan status:

    {
      "done": true
    }

PATCH juga mendukung perubahan judul, catatan,
priority, dan deadline.

## HTTP Status

| Status | Keterangan |
| --- | --- |
| 200 | Request berhasil |
| 201 | Data berhasil dibuat |
| 204 | Respons tanpa body |
| 400 | Request tidak valid |
| 404 | Data tidak ditemukan |
| 405 | Method tidak didukung |
| 415 | Content type tidak didukung |
| 422 | Validasi gagal |
| 500 | Internal server error |

## Keamanan

Backend menggunakan PDO prepared statements
dan validasi request.

API belum memiliki autentikasi pengguna.
Gunakan hanya data demonstrasi.
