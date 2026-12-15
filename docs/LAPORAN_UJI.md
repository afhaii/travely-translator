# Travely Translator | Laporan pengujian MVP
15 Desember 2026 · Nurradit · PRD v1.0 bagian 13, 15 dan 17

## Hasil utama

Backend dan klien API Flutter berhasil berkomunikasi dengan dua mesin database. Demo lokal memakai MariaDB. Pengujian MySQL berjalan pada database baru yang terpisah dengan migrasi dan seeder yang sama. Aplikasi Android dan fitur ML Kit asli masih perlu diuji di perangkat.

| Pengujian | Hasil | Cakupan |
|---|---|---|
| Dart analyze lib test | Bersih | Kode Flutter dan pengujian |
| Flutter test | 15/15 | Unit dan widget termasuk tiga tes penyimpanan sesi dengan plugin simulasi |
| Flutter test test/live_api.dart | Lulus di kedua database | HTTP asli dari ApiAuthService dan ApiFavoriteService, penyimpanan perangkat disimulasikan |
| Tes.mjs | 19/19 per mesin | CodeIgniter 4.7.7, PHP 8.2.12, MariaDB 10.4.32 dan MySQL Community 8.4.6 |
| Postman melalui Newman | 13 request, 25 pemeriksaan lulus per mesin | Validasi kontrak REST, termasuk respons negatif |
| Flutter Web | Build berhasil | Belum memverifikasi ulang login lewat Chrome setelah perubahan sesi |
| Android | Tertunda | Gradle 9.3.1 menolak direktori plugin Flutter sebagai tidak dapat ditulis. ADB tidak menampilkan perangkat |

Jumlah assertion Postman tidak mewakili jumlah skenario PRD. Pengujian berulang atas alur yang sama tidak dijumlahkan sebagai cakupan baru.

## Matriks PRD

| ID | Skenario | Bukti dan tindak lanjut |
|---|---|---|
| TC-01 | Login valid | Lulus. Klien menerima sesi dan profil dari server |
| TC-02 | Password salah | Lulus. API menolak dengan 401 |
| TC-03 | Input kosong | Lulus pada widget. Form menampilkan validasi |
| TC-04 | Logout | Lulus. Widget kembali ke login dan API mencabut token |
| TC-05 | Token tidak valid | Lulus. Token setelah logout ditolak. Klien menghapus sesi saat menerima 401 |
| TC-06 | Deteksi bahasa Inggris | Simulasi. Ulangi dengan Language ID Android |
| TC-07 | Terjemahan Inggris ke Indonesia | Simulasi. Ulangi dengan model ML Kit |
| TC-08 | Input kosong | Lulus pada widget. Pesan validasi tampil |
| TC-09 | Model belum diunduh | Simulasi pengecualian dan unduhan. Uji instalasi baru |
| TC-10 | Bahasa tidak didukung | Simulasi penolakan bahasa. Uji perangkat |
| TC-11 | Kamera membaca teks | Simulasi. Uji izin dan foto sungguhan |
| TC-12 | Gambar dari galeri | Belum diuji |
| TC-13 | Gambar tanpa teks | Belum diuji |
| TC-14 | Edit hasil OCR | Lulus pada widget dengan hasil OCR simulasi |
| TC-15 | Kirim hasil OCR ke penerjemah | Lulus pada widget dengan layanan simulasi |
| TC-16 | Suara teks asli | Belum diuji terpisah |
| TC-17 | Suara hasil terjemahan | Simulasi status pemutaran. Suara belum diverifikasi |
| TC-18 | Hentikan pemutaran | Simulasi. Status kembali siap |
| TC-19 | Voice tidak tersedia | Belum diuji |
| TC-20 | Simpan favorit | Lulus. API 201 dan teks Jepang terbaca kembali |
| TC-21 | Daftar dan detail | Lulus. ID frasa muncul pada akun pembuat |
| TC-22 | Edit favorit | Lulus. Detail mengembalikan kategori baru |
| TC-23 | Hapus favorit | Lulus. ID tidak muncul dan detail memberi 404 |
| TC-24 | Cari favorit | Lulus pada widget lokal. Ulangi dengan data server di Android |
| TC-25 | Akses lintas akun | Lulus. Data tersembunyi dari daftar akun kedua. GET, PUT, DELETE ditolak 404 |

TC-07 sampai TC-10 mengikuti penomoran pada source test Flutter karena rincian baris ini tidak terbaca di teks PRD yang diekstrak.

## Cara mengulang

Jalankan server lokal sesuai [panduan API](REST_API.md). Dari root project jalankan perintah berikut satu per satu.

~~~powershell
flutter pub get
dart analyze lib test
flutter test
node Tes.mjs
flutter test test/live_api.dart
~~~

Untuk server uji lain di komputer yang sama, tambahkan --dart-define=TEST_API_PORT=8087 ke tes live. Port 8087 dan MySQL 3327 hanya dipakai saat pengujian terisolasi. Gunakan 8080 untuk demo. Tes live memakai akun demo nurradit dan menghapus frasa yang dibuatnya.

## Pengujian perangkat yang tersisa

1. Pilih emulator Android di VS Code dan gunakan konfigurasi API lokal. Untuk HP via USB, aktifkan USB debugging, jalankan adb reverse tcp:8080 tcp:8080 dan gunakan API_BASE_URL=http://127.0.0.1:8080.
2. Jalankan flutter run --dart-define=USE_MOCK_API=false --dart-define=API_BASE_URL=http://10.0.2.2:8080 pada emulator. Opsi ini hanya mengganti backend. Periksa binding ML Kit, OCR dan TTS sebelum menguji perangkat.
3. Login, tutup dan buka ulang aplikasi. Periksa pemulihan sesi. Cabut sesi lalu pastikan profil lama tidak membuka halaman utama. Uji dua akun dan periksa favorit setelah aplikasi dibuka ulang.
4. Jalankan TC-06 sampai TC-19 dengan model asli, kamera, galeri, dan mesin suara Android. Catat penolakan izin serta kondisi offline.
5. Catat model HP, versi Android, tanggal, hasil aktual, screenshot dan nama penguji. Perbarui setiap baris setelah ada bukti.
