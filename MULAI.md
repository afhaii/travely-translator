# Travely dengan XAMPP

1. Klik Start MySQL di XAMPP Control Panel. Aktifkan Apache untuk membuka phpMyAdmin.
2. Jalankan .\Mulai.cmd di terminal VS Code. Periksa http://127.0.0.1:8080/ dan pastikan database bernilai true.
3. Jalankan .\Web.cmd di terminal lain. Buka http://127.0.0.1:8090/ dan daftar akun.
4. Di http://localhost/phpmyadmin/ pilih travely > users > Browse. Muat ulang dan urutkan id dari terbesar. Favorit ada di favorite_phrases.
5. Hentikan kedua terminal dengan Ctrl+C. Stop MySQL dan Apache dari panel jika sudah tidak dipakai aplikasi lain.

## Komputer baru

Di backend jalankan composer install --no-dev. Impor database/travely.sql sekali ke server yang belum punya database travely. Jangan impor ulang pada database berisi data.
Siapkan akun database lokal dengan hak SELECT, INSERT, UPDATE, DELETE untuk users, sessions_api, favorite_phrases. Isi backend/.env berikut dengan kredensial lokal. Jangan unggah .env ke Git.

    CI_ENVIRONMENT = production
    app.baseURL = 'http://127.0.0.1:8080/'
    database.default.hostname = 127.0.0.1
    database.default.port = 3306
    database.default.database = travely
    database.default.username = travely_app
    database.default.password = GANTI_DENGAN_SANDI_LOKAL
    database.default.DBDriver = MySQLi

Untuk demo lokal saja. Mulai.cmd menjalankan API tanpa migrasi dan tanpa mengisi ulang data. Jika berpindah database, login kembali. Gunakan hanya satu folder proyek untuk menjalankan server.
