# Registrasi Travely | Kontrak untuk Flutter

Gunakan POST /api/auth/register dengan Content-Type application/json. Rute publik ini tidak memerlukan token. Tidak ada perubahan database. Pastikan tabel users memakai indeks UNIQUE untuk email.

~~~json
{
  "name": "Radit",
  "email": "radit@example.com",
  "password": "contohSandi123"
}
~~~

## Respons

201 Created mengembalikan data.token dan data.user tanpa password. ID dan waktu berikut hanya ilustrasi.

~~~json
{
  "message": "Registrasi berhasil.",
  "data": {
    "token": "<token-sesi-24-jam>",
    "user": {
      "id": 4,
      "name": "Radit",
      "email": "radit@example.com",
      "created_at": "2026-12-16T12:00:00Z",
      "updated_at": "2026-12-16T12:00:00Z"
    }
  }
}
~~~

409 berarti email sudah ada. Tampilkan errors.email dan tawarkan kembali ke Login.

~~~json
{"message":"Email sudah terdaftar.","errors":{"email":"Email sudah terdaftar."}}
~~~

422 berarti ada input yang perlu diperbaiki. Tampilkan errors sesuai nama kolom. Setiap nilai adalah string. Gunakan message untuk notifikasi umum.

~~~json
{"message":"Konfirmasi password harus sama.","errors":{"password_confirmation":"Konfirmasi password harus sama."}}
~~~

## Integrasi Fikri

1. ApiAuthService.register memanggil endpoint publik ini. Gunakan USE_MOCK_API=false untuk pengujian API nyata. Base URL emulator Android http://10.0.2.2:8080 dan Postman http://127.0.0.1:8080.
2. Kirim tiga string. Nama wajib 2 sampai 100 karakter setelah trim. Email valid maksimal 150 karakter, disimpan setelah trim dan diubah menjadi huruf kecil. Password minimal 8 karakter, maksimal 72 byte UTF-8 sesuai batas bcrypt, tidak seluruhnya spasi dan tidak mengandung NUL. Jangan trim password. Flutter memeriksa konfirmasi secara lokal. Jika password_confirmation ikut dikirim, nilainya harus sama persis.
3. Nonaktifkan tombol selama proses. Jika 201, simpan sesi melalui TokenStorage, set currentUser dan buka Home. Jika 409 atau 422, pertahankan form dan tampilkan pesan. Jika koneksi putus sesudah submit, cek login sebelum mencoba lagi.
4. Gunakan hash bcrypt di server. Registrasi belum mencakup OTP, verifikasi email atau reset password. Gunakan HTTPS dan tambahkan pembatasan laju sebelum membuka akses publik.

## Uji lokal

Jalankan Mulai.cmd di TravelyLocal jika server belum aktif. Jalankan node TesRegister.mjs atau import postman/Register.postman_collection.json dan jalankan semua 7 request berurutan via Collection Runner. Gunakan database uji. Masing-masing proses menyisakan satu akun acak dengan domain example.test. Token uji dicabut saat logout.
