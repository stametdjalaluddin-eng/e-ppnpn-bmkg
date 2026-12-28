# E-ABSENSI PPNPN BMKG Djalaluddin Gorontalo

Sistem absensi pegawai berbasis mobile (Flutter) dan dashboard administrator (Next.js), dengan backend Supabase/PostgreSQL.

## Konfigurasi awal
- Lokasi kantor: Stasiun Meteorologi Kelas I Djalaluddin Gorontalo
- Titik referensi: latitude 0.6390117, longitude 122.8523441
- Radius geofence: 50 meter
- Shift pagi: 07.00–16.00 WITA
- Shift malam: 19.00–07.00 WITA (hari berikutnya)
- Metode: GPS dan selfie; QR, jadwal, izin/cuti, tugas, laporan, dan dukungan offline direncanakan.

## Struktur
- `mobile/`: aplikasi Flutter Android/iOS
- `dashboard/`: dashboard Next.js
- `supabase/migrations/`: skema dan kebijakan PostgreSQL
- `documentation/`: spesifikasi dan panduan

## Status
Tahap 1 — fondasi proyek dan rancangan database. Belum siap untuk absensi operasional/produksi.

## Keamanan
- Jangan commit file `.env`, password, API secret, atau Supabase service-role key.
- Foto selfie dan data lokasi merupakan data pribadi; bucket harus privat dan akses dibatasi.
- Validasi geofence dan waktu harus dilakukan di sisi server, bukan hanya mengandalkan aplikasi klien.
- Aktifkan MFA untuk administrator dan tinjau kebijakan akses sebelum uji coba.

## Menjalankan proyek
Panduan setup akan ditambahkan pada dokumentasi masing-masing komponen setelah implementasi awal.
