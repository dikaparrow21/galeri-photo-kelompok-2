# Galeri Foto — Kelompok 2 (PBO DTI3019)

Aplikasi galeri foto berbasis Flutter dengan dukungan penyimpanan online (Supabase) dan database lokal (SQLite) untuk proyek kelompok Pertemuan 13–15.

## Anggota Kelompok & Peran

| Peran | Nama               | NIM      | Akun GitHub        | Tanggung Jawab Utama |
| :--- |:-------------------|:---------|:-------------------| :--- |
| Mahasiswa A | Moh. Andhika Radea | 25090053 | `dikaparrow21`     | Repo & Integrasi, model `Photo`, `app_info.dart`, halaman detail, `abstract class PhotoService` |
| Mahasiswa B | Dyki Wijaya        | 25090042 | `dykiwijaya`       | Setup Supabase (`setup.sql` & `env.example.json`), halaman utama galeri, `SqlitePhotoService` |
| Mahasiswa C | Davit Firmansyah   | 25090047 | `davit-firmansyah` | `README.md`, `photo_service.dart`, form tambah/edit foto, penyimpanan file lokal & mode aplikasi |

## Struktur Proyek

- `lib/models/` — model data (`photo.dart`)
- `lib/services/` — kontrak dan implementasi `photo_service.dart`
- `lib/pages/` — halaman aplikasi (home, detail, form)
- `lib/app_info.dart` — konstanta informasi aplikasi
- `supabase/setup.sql` — skrip SQL untuk tabel `photos`, kebijakan RLS, Realtime, dan bucket `photos`

## Cara Setup Supabase

1. Buat proyek baru di https://supabase.com/
2. Buka menu **SQL Editor**, salin isi file `supabase/setup.sql`, lalu jalankan (*Run*).
3. Pastikan tabel `photos`, kebijakan RLS, fitur Realtime, dan storage bucket `photos` sudah aktif.
4. Buka **Project Settings → API**, lalu salin **Project URL** dan **anon key / publishable key** (jangan pernah membagikan atau meng-commit `service_role key`).

## Cara Menjalankan Aplikasi dengan `env.json`

1. Jalankan perintah berikut untuk mengunduh dependensi proyek:
   ```bash
   flutter pub get
   ```
2. Salin file `env.example.json` menjadi `env.json` di root proyek (file `env.json` sudah ditambahkan ke `.gitignore` agar kunci rahasia tidak ikut ter-push ke GitHub).
3. Isi nilai `SUPABASE_URL` dan `SUPABASE_ANON_KEY` di dalam `env.json` menggunakan Project URL dan **anon key / publishable key** dari proyek Supabase kelompok.
4. Jalankan aplikasi dengan perintah:
   ```bash
   flutter run --dart-define-from-file=env.json
   ```