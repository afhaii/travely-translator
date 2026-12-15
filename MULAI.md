# Travely lokal | Nurradit

Buka folder TravelyLocal di VS Code. Jalankan perintah dari terminal PowerShell di folder ini.

1. Ketik `.\Mulai.cmd` sekali. Tunggu sampai PHP Development Server aktif. Biarkan terminal terbuka.
2. Buka http://127.0.0.1:8080/ untuk cek database. Respons yang benar memuat "database":true.
3. Di terminal kedua jalankan `node Tes.mjs`. Tes memakai akun demo dan menghapus favorit yang dibuatnya.
4. Untuk UI, jalankan `flutter pub get`, pilih emulator Android di VS Code, lalu tekan F5 dengan konfigurasi Travely API lokal. Gunakan ekstensi Flutter dan Dart. HTTP diizinkan khusus build debug.
5. Login dengan nurradit@travely.app dan password travely123. Simpan satu favorit, edit, keluar, lalu login lagi untuk memeriksa penyimpanan.
6. Hentikan API dengan Ctrl+C di terminal pertama. Jalankan `.\StopDB.cmd` untuk mematikan database. Data tetap tersimpan.

## Catatan
- Khusus komputer ini dengan PHP, Composer, Node.js dan XAMPP di C:\xampp. MariaDB lokal memakai 127.0.0.1 port 3317. Apache dan MySQL di panel XAMPP tidak perlu dinyalakan.
- Kode ada di backend/app/Controllers/Api.php, Config/Routes.php dan Database. Kontrak tersedia di docs/API_CONTRACT.md. Token berlaku 24 jam. Akun demo lain traveler@travely.app dan erge@travely.app memakai sandi yang sama.
- Gunakan hanya untuk demo lokal. Jangan bagikan backend/.env, backend/writable/ atau backend/vendor/. Dependensi dapat dipasang ulang dengan composer install --no-dev dari backend.
- Jika server tidak aktif, cek port 8080 dan 3317 serta backend/writable/local-db/console.log.