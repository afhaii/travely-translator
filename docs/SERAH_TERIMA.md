# Serah terima | Travely Local

Arsip berisi perubahan Nurradit untuk digabungkan ke project Flutter kelompok. Ekstrak ke folder kosong untuk membandingkan isi sebelum menyalin. Arsip ini memerlukan source Flutter kelompok yang sudah ada.

## Backend
- Salin backend dan docs. Dari backend jalankan composer install --no-dev. Gunakan PHP 8.2, intl, mysqli dan mbstring.
- Untuk demo Windows dengan XAMPP, salin juga Mulai.cmd, StopDB.cmd, local.ps1, Tes.mjs dan MULAI.md. Jalankan Mulai.cmd dari root. Jangan menyiapkan .env manual jika memilih opsi ini.
- Untuk MySQL asli, buat database baru travely dan akun terbatas untuk database tersebut. Gunakan zona waktu UTC. Salin backend/env menjadi backend/.env. Isi database.default.hostname, database.default.database, database.default.username, database.default.password, database.default.port dan database.default.DBDriver = MySQLi. Jalankan php spark migrate lalu php spark db:seed Demo dan php spark serve --host 127.0.0.1 --port 8080 dari backend. Gunakan akun demo hanya untuk lokal.
- Baca docs/REST_API.md dan docs/LAPORAN_UJI.md. Akun demo dan sandi demo bukan kredensial produksi.

## Perubahan bersama Fikri dan Erge
- Bandingkan pubspec.yaml dan pubspec.lock agar dependensi ML Kit milik Erge tetap ada. Tambahkan flutter_secure_storage 11.2.0 lalu jalankan flutter pub get. Pertahankan perubahan android:allowBackup pada manifest utama dan pengaturan HTTP lokal khusus debug. Periksa minSdk Android minimal 24 untuk plugin ini.
- Gabungkan token_storage.dart, auth_service.dart dan tes terkait. Sesi lama di SharedPreferences dihapus ketika storage pertama kali diakses. Login ulang sekali. Profil cache tidak membuka sesi ketika server tidak dapat memverifikasi token. Jika server sementara gagal, token tetap ada untuk percobaan berikutnya. Jika respons 401, sesi dihapus.
- Untuk demo web, bandingkan web/index.html, Web.cmd dan Web.mjs. Jalankan Web.cmd setelah backend aktif. Jika kode Flutter berubah, bangun ulang dengan flutter build web --no-web-resources-cdn --dart-define=USE_MOCK_API=false --dart-define=API_BASE_URL=http://127.0.0.1:8090.
- Flutter Web tetap untuk demo lokal. Pengujian keamanan penyimpanan di Android memerlukan perangkat. Implementasi ML Kit, OCR dan TTS asli masih menjadi pekerjaan kelompok.

## Sebelum mengunggah
Periksa perbedaan pada branch pribadi. Jangan sertakan .env, data database, log, vendor, build, local.properties, token, file kunci atau cache. Jalankan tes lalu minta review anggota kelompok. Tidak ada operasi Git yang diperlukan untuk menjalankan demo lokal.
