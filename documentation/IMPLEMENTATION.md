# Panduan Implementasi

## Prasyarat
Akun Supabase, Node.js LTS, Flutter SDK, Git.

## Database
1. Buat proyek Supabase.
2. Tinjau dan jalankan migration pada `supabase/migrations/`.
3. Buat akun administrator melalui Supabase Auth.
4. Tambahkan profil admin secara terkontrol dengan role admin.
5. Jangan pernah menaruh service-role key di klien.

## Environment
Dashboard menggunakan variabel lokal seperti `NEXT_PUBLIC_SUPABASE_URL` dan `NEXT_PUBLIC_SUPABASE_ANON_KEY`. Jangan commit file .env. Service-role key hanya di secret manager/server.

## Tahapan
1. Fondasi repository dan database.
2. Autentikasi dan profil.
3. Edge Function absensi masuk/pulang.
4. Dashboard administrator.
5. Aplikasi Flutter.
6. QR, izin/cuti, tugas, ekspor, sinkronisasi offline.
7. Pengujian keamanan, UAT, deployment.

Migration awal belum membuat sistem siap produksi. Uji RLS dengan akun pegawai dan admin terpisah sebelum memasukkan data nyata.
