# Travely Translator · Panduan REST API lokal

Gunakan panduan ini untuk menjalankan backend Nurradit dan menghubungkannya ke Flutter. Dokumen [kontrak awal](API_CONTRACT.md) memuat contoh JSON untuk tim Flutter. [Diagram database](ERD.svg) menunjukkan struktur setelah migrasi.

## Menjalankan server

Dari folder TravelyLocal di PowerShell, jalankan `.\Mulai.cmd` jika server belum aktif. Skrip membutuhkan PHP 8.2 dengan intl, mbstring dan mysqli, dependensi Composer serta MariaDB bawaan XAMPP di C:\xampp. Jika vendor belum tersedia, jalankan `composer install --no-dev --working-dir=backend`. Skrip menyiapkan database travely_local di port 3317, menjalankan migrasi, lalu membuat akun demo yang belum ada. Uji dengan GET / dan pastikan database bernilai true. Hentikan API dengan Ctrl+C, lalu jalankan `.\StopDB.cmd`.

| Klien | Base URL |
|---|---|
| Postman di PC | http://127.0.0.1:8080 |
| Emulator Android | http://10.0.2.2:8080 |
| Flutter Web melalui Web.cmd | http://127.0.0.1:8090 |

Gunakan USE_MOCK_API=false dan API_BASE_URL sesuai klien saat menjalankan Flutter. Server HTTP ini hanya untuk demo lokal. Jangan bagikan file .env, folder writable, token aktif atau sandi pribadi.

## Uji dengan Postman

1. Import kedua file JSON dari [postman](postman/). Pilih environment **Travely Local**.
2. Gunakan akun demo nurradit@travely.app dengan sandi travely123. Akun erge@travely.app dan traveler@travely.app tersedia untuk uji pengguna lain dengan sandi demo yang sama.
3. Klik **Run collection** dan jalankan 01–13 berurutan. Respons 401, 404 dan 422 pada skenario negatif memang diharapkan.
4. Login mengisi token. Request 06 menyimpan favoriteId dari frasa baru. Request 10 menghapus frasa tersebut. Langkah terakhir memeriksa token sesudah logout dan mengosongkan kedua variabel.
5. Untuk pengujian manual, mulai dari 03 lalu 06. Jangan isi favoriteId dengan ID data yang ingin dipertahankan. Jika berhenti di tengah, selesaikan penghapusan data uji dan logout.

Alternatif dari terminal, jalankan `node Tes.mjs` untuk menguji pemisahan data dua akun. Tes ini memakai port 8080.

## Kontrak HTTP

Kirim Accept dan Content-Type application/json. Semua rute di bawah kecuali login dan register memerlukan `Authorization: Bearer <token>`. Token berupa 64 karakter heksadesimal acak dan berlaku 24 jam sejak login atau registrasi. Server hanya menyimpan hash SHA-256. Logout mencabut sesi yang sedang digunakan. Gunakan UTC untuk membaca created_at dan updated_at.

| Metode dan rute | Body | Respons sukses |
|---|---|---|
| POST /api/auth/register | name, email, password | 201 - data.token dan data.user |
| POST /api/auth/login | email, password | 200 · data.token dan data.user |
| GET /api/auth/me | — | 200 · data berisi profil tanpa password |
| POST /api/auth/logout | — | 200 · {"message":"Logged out"} |
| GET /api/favorites | — | 200 · data berupa array, ID terbesar dahulu, bisa kosong |
| GET /api/favorites/{id} | — | 200 · data berisi satu frasa |
| POST /api/favorites | Lima kolom frasa | 201 · data berisi frasa baru |
| PUT /api/favorites/{id} | Lima kolom frasa lengkap | 200 · data berisi perubahan |
| DELETE /api/favorites/{id} | — | 200 · {"message":"Deleted"} |

### Registrasi

Lihat [registrasi](REGISTER.md) untuk payload, respons, dan tes.

### Login

```json
{"email":"nurradit@travely.app","password":"travely123"}
```

Contoh respons dengan token disingkat dan ID ilustratif.

```json
{"data":{"token":"<token>","user":{"id":3,"name":"Nurradit","email":"nurradit@travely.app","created_at":"2026-12-15T13:43:00Z","updated_at":"2026-12-15T13:43:00Z"}}}
```

### Membuat dan mengubah frasa

```json
{
  "source_text": "Where is the hotel?",
  "translated_text": "Di mana hotelnya?",
  "source_language": "English",
  "target_language": "Indonesian",
  "category": "Hotel"
}
```

Kelima nilai wajib berupa string dan tidak boleh kosong setelah spasi tepi dihapus. Batas tiap teks 16.000 karakter dan tiap bahasa 50 karakter. Kategori peka huruf besar dan kecil. Pilih General, Hotel, Restaurant, Transportation, Shopping atau Emergency. Respons menambahkan id, user_id, created_at dan updated_at. Server menentukan pemilik dari token dan mengabaikan user_id dari body. Pencarian kata kunci berjalan di Flutter pada daftar akun aktif.

### Kesalahan

| HTTP | Contoh message | Tindakan |
|---|---|---|
| 401 | Invalid email or password. | Periksa kredensial |
| 401 | Unauthorized | Login ulang jika token hilang, kedaluwarsa atau sudah dicabut |
| 404 | Favorite not found | Periksa ID dan akun. Data akun lain memberi respons yang sama |
| 422 | Kategori tidak valid. | Perbaiki payload, termasuk semua kolom wajib ketika PUT |

Contoh respons gagal berupa `{"message":"Unauthorized"}`. Gunakan ID numerik untuk rute detail. Jika server gagal terhubung, periksa port dan backend/writable/logs sebelum mengulangi operasi tulis.

## Struktur implementasi

Routes.php mendaftarkan tujuh rute privat dalam grup travelyAuth. AuthFilter mengambil profil dari SessionModel untuk request yang sedang berjalan. AuthController memanggil UserModel untuk verifikasi password bcrypt dan SessionModel untuk siklus sesi. FavoriteController memvalidasi input dan membatasi kueri lewat FavoritePhraseModel. Api menyediakan respons JSON, format data dan cek koneksi. Flutter menampilkan hasil dari JSON. Tidak ada halaman HTML yang dibutuhkan pada backend.
