# Spesifikasi Kebutuhan E-ABSENSI PPNPN

## Tujuan
Pencatatan kehadiran PPNPN Stasiun Meteorologi Kelas I Djalaluddin Gorontalo melalui aplikasi mobile dan dashboard administrator.

## Aktor
- Pegawai: absensi, riwayat, izin/cuti, dan tugas.
- Administrator: data pegawai, jadwal, verifikasi, kebijakan, dan laporan.

## Konfigurasi awal
- Zona waktu: WITA (Asia/Makassar).
- Titik kantor: latitude 0.6390117, longitude 122.8523441.
- Radius geofence: 50 meter.
- Shift Pagi: 07.00–16.00.
- Shift Malam: 19.00–07.00 hari berikutnya.
- Metode absensi: GPS dan selfie.
- QR Code sebagai metode tambahan sesuai kebijakan.
- Jam server menjadi sumber waktu resmi.
- Toleransi keterlambatan belum ditetapkan dan harus disahkan administrator.

## Modul
1. Autentikasi dan profil.
2. Jadwal shift dan kalender kerja.
3. Absensi masuk/pulang dengan GPS, akurasi, jarak, dan selfie.
4. QR Code.
5. Riwayat dan koreksi dengan audit trail.
6. Izin, cuti, sakit, dan dinas luar.
7. Penugasan pegawai.
8. Dashboard statistik dan ekspor laporan.
9. Antrean offline dan sinkronisasi.
10. Pengelolaan pengguna, peran, dan audit.

## Keamanan dan privasi
- Row Level Security untuk semua tabel.
- Foto pada bucket privat.
- Jangan simpan service-role key pada aplikasi mobile/browser.
- Validasi lokasi, jarak, jam, dan shift di sisi server.
- Batasi hak admin dan aktifkan MFA.
- Tentukan retensi foto dan lokasi sesuai kebijakan instansi.
- Audit semua perubahan dan keputusan verifikasi.

## Belum ditetapkan
- Daftar resmi pegawai dan nomor induk.
- Kalender kerja/libur.
- Toleransi keterlambatan.
- Ketentuan dinas luar/tugas lapangan.
- Retensi foto/lokasi dan pejabat pemberi persetujuan.
