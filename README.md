<div align="center">
  <img src="assets/images/Travely%20Translator%20Icon.svg" alt="Travely Translator Logo" width="84" />
  <h1>Travely Translator</h1>
  <p><strong>Translate Anywhere, Understand Everywhere.</strong></p>
  <p>Aplikasi penerjemah wisata berbasis <strong>Flutter &amp; GetX</strong> dengan deteksi bahasa otomatis, <strong>OCR (Optical Character Recognition)</strong>, <strong>Text-to-Speech (TTS)</strong>, serta manajemen <strong>Favorite Phrases</strong> terautentikasi menggunakan <strong>CodeIgniter 4 REST API</strong> &amp; <strong>MySQL</strong>.</p>
</div>

---

## Daftar Isi

- [1. Ringkasan Proyek & Pembagian Tim](#1-ringkasan-proyek--pembagian-tim)
- [2. Fitur Utama & Tambahan Implementasi](#2-fitur-utama--tambahan-implementasi)
- [3. Arsitektur Sistem & Tech Stack](#3-arsitektur-sistem--tech-stack)
- [4. Demonstrasi Aplikasi (Screenshots)](#4-demonstrasi-aplikasi-screenshots)
- [5. Dokumentasi Database (MySQL)](#5-dokumentasi-database-mysql)
- [6. Dokumentasi REST API (CodeIgniter 4)](#6-dokumentasi-rest-api-codeigniter-4)
- [7. Struktur Proyek Flutter & Integrasi ML Kit](#7-struktur-proyek-flutter--integrasi-ml-kit)
- [8. Panduan Menjalankan Aplikasi & Backend](#8-panduan-menjalankan-aplikasi--backend)
- [9. Pengujian & Verifikasi](#9-pengujian--verifikasi)

---

## 1. Ringkasan Proyek & Pembagian Tim

**Travely Translator** dikembangkan sebagai *Integrated Mobile Project* (UAS Pemrograman Mobile) untuk membantu wisatawan domestik maupun internasional menerjemahkan kalimat, papan petunjuk, dan menu makanan secara praktis, mendengarkan pelafalannya, serta menyimpan frasa penting per kategori ke akun masing-masing.

| Anggota Kelompok | Fokus & Tanggung Jawab | Modul Utama |
|---|---|---|
| **Muhammad Erge Fakhreza Nasution** | Google ML Kit, Logika Translator, OCR, TTS, & Register UI | `GoogleMlKitTranslatorService`, `GoogleMlKitOcrService`, `FlutterTtsService`, `RegisterView` |
| **Muhammad Nurradit Fatahillah** | Backend CodeIgniter 4 REST API, Database MySQL, Keamanan Sesi & Postman | `backend/`, `database/travely.sql`, `docs/REST_API.md`, `docs/postman/` |
| **Ahmad Fikri Hidayat Al Islami** | Flutter UI & Design System, Arsitektur GetX, Favorites CRUD, Testing & Dokumentasi | `lib/app/core/`, `lib/app/modules/`, `test/`, `README.md`, `docs/API_CONTRACT.md` |

---

## 2. Fitur Utama & Tambahan Implementasi

### Fitur Sesuai PRD v1.0
- **Splash & Cek Sesi Otomatis**: Memeriksa token tersimpan via `GET /api/auth/me` sebelum masuk ke halaman utama atau Login.
- **Login & Logout (`FR-01`, `FR-13`)**: Validasi email & password, toggle visibilitas password, serta pencabutan sesi di server saat logout.
- **Translator & Auto Language Detection (`FR-02` – `FR-04`)**:
  - Deteksi bahasa sumber otomatis menggunakan **Google ML Kit Language Identification**.
  - Penerjemahan *on-device* menggunakan **Google ML Kit On-Device Translation**.
  - Pemilihan bahasa sumber/tujuan dengan pencarian, tombol *swap* arah bahasa, dan prompt unduh model offline (*One tiny download*).
  - Penanganan state lengkap: input kosong, loading, unsupported language, failure retry, salin ke clipboard (`FR-07`), dan quick phrases.
- **OCR — Scan & Translate (`FR-05`)**: Ekstraksi teks dari **Kamera** atau **Galeri** via **Google ML Kit Text Recognition**, teks hasil dapat diedit sebelum diteruskan ke Translator.
- **Text-to-Speech (`FR-06`)**: Pemutaran suara teks asli maupun hasil terjemahan disesuaikan dengan bahasa terkait.
- **Favorite Phrases CRUD & Categories (`FR-08` – `FR-11`)**: Tambah, lihat, edit, dan hapus (dengan dialog konfirmasi) frasa favorit per akun, lengkap dengan pencarian kata kunci serta filter kategori PRD (`General`, `Hotel`, `Restaurant`, `Transportation`, `Shopping`, `Emergency`).
- **About Page (`FR-12`)**: Informasi produk, versi MVP, anggota tim, stack teknologi, profil akun aktif, dan logout.

### Pengembangan Tambahan di Atas PRD Awal
- **Registrasi Akun Baru (`POST /api/auth/register`)**: Dilengkapi validasi input, transaksi database atomik, dan auto-login langsung ke aplikasi.
- **Keamanan Token Berbasis `sessions_api` & `FlutterSecureStorage`**: Token 64-hex disimpan sebagai hash **SHA-256** di database dengan masa berlaku 24 jam, dan disimpan aman di perangkat lewat `flutter_secure_storage`.
- **OCR Multi-Script**: Mendukung pengenalan huruf **Latin, Jepang (Kanji/Kana), dan Korea (Hangul)** dengan skor deteksi otomatis.
- **Kontrol Kecepatan TTS & Mode Teks**: Pengaturan kecepatan `0.75×`, `1×`, `1.25×` serta tombol switch **Translated / Original**.
- **Tema Gelap & Terang (`ThemeController`)**: Dapat diganti langsung dari halaman About.

---

## 3. Arsitektur Sistem & Tech Stack

Aplikasi menerapkan pola **Hybrid On-Device ML + Client-Server REST API**:
- **Deteksi Bahasa, Terjemahan, OCR, dan TTS** diproses langsung di perangkat Android (*on-device*) agar cepat dan hemat kuota.
- **Autentikasi, Sesi, dan Favorites CRUD** dikelola oleh **CodeIgniter 4 REST API** yang terhubung ke **MySQL**.

```mermaid
flowchart LR
    subgraph Mobile["Flutter App (GetX)"]
        UI["Views & Design System"]
        CTRL["GetX Controllers"]
        SVC["Abstract Services + TokenStorage"]
        ML["On-Device ML Kit & FlutterTts"]
    end

    subgraph Backend["CodeIgniter 4 REST API"]
        FILTER["AuthFilter (Bearer SHA-256)"]
        AUTH["AuthController"]
        FAV["FavoriteController"]
    end

    DB[("MySQL Database\nusers · sessions_api · favorite_phrases")]

    UI <--> CTRL
    CTRL <--> SVC
    SVC <--> ML
    SVC -- "HTTP JSON + Bearer Token" --> FILTER
    FILTER --> AUTH
    FILTER --> FAV
    AUTH <--> DB
    FAV <--> DB
```

| Komponen | Teknologi | Keterangan |
|---|---|---|
| Mobile Framework | Flutter & Dart (`^3.13.2`) | UI Android berbasis Material 3 |
| State Management & Routing | GetX (`get: ^4.7.3`) | `.obs` / `Obx`, `Bindings`, `GetPage` |
| ML Kit | `google_mlkit_language_id`, `google_mlkit_translation`, `google_mlkit_text_recognition` (`^1.0.3`) | Deteksi bahasa, terjemahan offline, OCR multi-script |
| Media & Audio | `image_picker: ^1.2.4`, `flutter_tts: ^4.2.5` | Kamera/Galeri & Text-to-Speech |
| Storage & HTTP | `http: ^1.7.0`, `flutter_secure_storage: 11.2.0`, `shared_preferences: ^2.5.6` | Klien REST API & penyimpanan sesi aman |
| Backend & Database | CodeIgniter 4 + MySQL / MariaDB | REST API & relasi data terautentikasi |
| API Testing | Postman Collection, Node.js (`Tes.mjs`, `TesRegister.mjs`) | Pengujian otomatis endpoint |

---

## 4. Demonstrasi Aplikasi (Screenshots)

### A. Autentikasi & Halaman Utama Translator

| Register Akun | Home Translator (Light) | Hasil Terjemahan | Home Translator (Dark) |
|---|---|---|---|
| <img src="assets/readme/Register.jpg" alt="Register" width="210" /> | <img src="assets/readme/Home.jpg" alt="Home" width="210" /> | <img src="assets/readme/Translated.jpg" alt="Translated" width="210" /> | <img src="assets/readme/Main%20Menu%20Black%20Theme.jpg" alt="Home Dark Theme" width="210" /> |

### B. OCR (Scan Gambar) & Text-to-Speech (TTS)

| OCR Siap Scan | Teks Berhasil Diekstrak | TTS — Hasil Terjemahan | TTS — Teks Asli |
|---|---|---|---|
| <img src="assets/readme/Translate%20with%20Pic%20OCR.jpg" alt="OCR Ready" width="210" /> | <img src="assets/readme/Text%20Found.jpg" alt="OCR Text Found" width="210" /> | <img src="assets/readme/Hear%20The%20Translation.jpg" alt="TTS Translated" width="210" /> | <img src="assets/readme/Hear%20The%20Translation%20Original.jpg" alt="TTS Original" width="210" /> |

### C. Manajemen Favorite Phrases (CRUD & Filter Kategori)

| Favorites (Empty State) | Form Tambah / Edit Favorit | Daftar Frasa Tersimpan | Favorites (Dark Theme) |
|---|---|---|---|
| <img src="assets/readme/Favorites.jpg" alt="Favorites Empty" width="210" /> | <img src="assets/readme/Add%20Favorite.jpg" alt="Add Favorite" width="210" /> | <img src="assets/readme/Favorited%20Phrases.jpg" alt="Favorited Phrases" width="210" /> | <img src="assets/readme/Favorites%20Black%20Theme.jpg" alt="Favorites Dark Theme" width="210" /> |

### D. Halaman About, Tema, & Akun

| About & Pengaturan Tema | Informasi Tim & Akun Aktif | About (Dark Theme) | Design System |
|---|---|---|---|
| <img src="assets/readme/About.jpg" alt="About" width="210" /> | <img src="assets/readme/About%202.jpg" alt="About Team & Account" width="210" /> | <img src="assets/readme/About%20Black%20Theme.jpg" alt="About Dark Theme" width="210" /> | <img src="assets/images/Design%20System.png" alt="Design System" width="210" /> |

---

## 5. Dokumentasi Database (MySQL)

Skema database didefinisikan di [`database/travely.sql`](database/travely.sql) dan migrasi CodeIgniter 4 [`backend/app/Database/Migrations/2026-12-15-000001_Travely.php`](backend/app/Database/Migrations/2026-12-15-000001_Travely.php) menggunakan engine **InnoDB** (`utf8mb4`).

<p align="center">
  <img src="docs/ERD.svg" alt="ERD Travely Translator" width="760" />
</p>

### Tabel & Relasi

1. **`users`** — Menyimpan data akun pengguna (`One-to-Many` ke `sessions_api` dan `favorite_phrases`).
   | Kolom | Tipe | Keterangan |
   |---|---|---|
   | `id` | `INT AUTO_INCREMENT` | Primary Key |
   | `name` | `VARCHAR(100)` | Nama lengkap (2–100 karakter) |
   | `email` | `VARCHAR(150)` | **UNIQUE**, lowercase |
   | `password` | `VARCHAR(255)` | Hash **`PASSWORD_BCRYPT`** (maks. 72 byte input) |
   | `created_at` | `DATETIME` | Default `CURRENT_TIMESTAMP` |
   | `updated_at` | `DATETIME` | `ON UPDATE CURRENT_TIMESTAMP` |

2. **`sessions_api`** — Menyimpan token sesi aktif yang diterbitkan saat Login/Register.
   | Kolom | Tipe | Keterangan |
   |---|---|---|
   | `token_hash` | `CHAR(64)` | Primary Key, hash **SHA-256** dari token 64-hex |
   | `user_id` | `INT` | Foreign Key -> `users(id)` (`ON DELETE CASCADE`) |
   | `expires_at` | `DATETIME` | Kedaluwarsa **24 jam** (UTC) |

3. **`favorite_phrases`** — Menyimpan koleksi frasa favorit per akun.
   | Kolom | Tipe | Keterangan |
   |---|---|---|
   | `id` | `INT AUTO_INCREMENT` | Primary Key |
   | `user_id` | `INT` | Foreign Key -> `users(id)` (`ON DELETE CASCADE`) |
   | `source_text` | `TEXT` | Teks asli (maks. 16.000 karakter) |
   | `translated_text` | `TEXT` | Hasil terjemahan (maks. 16.000 karakter) |
   | `source_language` | `VARCHAR(50)` | Bahasa sumber |
   | `target_language` | `VARCHAR(50)` | Bahasa tujuan |
   | `category` | `VARCHAR(100)` | `General`, `Hotel`, `Restaurant`, `Transportation`, `Shopping`, `Emergency` |
   | `created_at` | `DATETIME` | Waktu pembuatan |
   | `updated_at` | `DATETIME` | Waktu pembaruan terakhir |

4. **Akun Demo Lokal (`database/travely.sql`)**
   - `traveler@travely.app` / `travely123` (Ahmad Fikri)
   - `erge@travely.app` / `travely123` (Erge)
   - `nurradit@travely.app` / `travely123` (Nurradit)
   - `upin@travely.app` / `travely123` (Upin)

---

## 6. Dokumentasi REST API (CodeIgniter 4)

Seluruh rute API didefinisikan pada [`backend/app/Config/Routes.php`](backend/app/Config/Routes.php). Format pertukaran data menggunakan `Content-Type: application/json`.

### Daftar Endpoint

| Method | Endpoint | Auth | Fungsi | Kode Status |
|---|---|---|---|---|
| `GET` | `/` | Publik | Cek status API & koneksi database | `200` |
| `POST` | `/api/auth/register` | Publik | Registrasi akun baru + buat sesi awal (atomik) | `201`, `409`, `422`, `500` |
| `POST` | `/api/auth/login` | Publik | Autentikasi email & password, terbitkan token 24 jam | `200`, `401`, `422` |
| `GET` | `/api/auth/me` | Bearer Token | Mengambil profil pengguna yang sedang login | `200`, `401` |
| `POST` | `/api/auth/logout` | Bearer Token | Mencabut token sesi aktif di `sessions_api` | `200`, `401` |
| `GET` | `/api/favorites` | Bearer Token | Mengambil seluruh favorit milik user (`ORDER BY id DESC`) | `200`, `401` |
| `GET` | `/api/favorites/{id}` | Bearer Token | Mengambil detail 1 favorit milik user | `200`, `401`, `404` |
| `POST` | `/api/favorites` | Bearer Token | Menambahkan frasa favorit baru | `201`, `401`, `422` |
| `PUT` | `/api/favorites/{id}` | Bearer Token | Memperbarui 5 kolom frasa favorit milik user | `200`, `401`, `404`, `422` |
| `DELETE` | `/api/favorites/{id}` | Bearer Token | Menghapus frasa favorit milik user | `200`, `401`, `404` |

### Header Autentikasi & Keamanan Endpoint
- Endpoint privat menggunakan filter `travelyAuth` ([`AuthFilter.php`](backend/app/Filters/AuthFilter.php)) yang mewajibkan header:
  ```http
  Authorization: Bearer <token-64-karakter-hex>
  ```
- **Otorisasi Kepemilikan (`user_id`)**: Server selalu membaca pemilik dari hasil verifikasi token (`AuthFilter::identity($this->request)`), bukan dari body JSON client. Mengakses ID milik akun lain mengembalikan `404 Favorite not found`.

### Contoh Payload & Respons

<details>
<summary><strong>1. Register & Login (<code>POST /api/auth/register</code>, <code>POST /api/auth/login</code>)</strong></summary>

Request Login:
```json
{
  "email": "nurradit@travely.app",
  "password": "travely123"
}
```

Request Register:
```json
{
  "name": "Hida",
  "email": "hida@gmail.com",
  "password": "password123"
}
```

Response Sukses (`200 OK` / `201 Created`):
```json
{
  "data": {
    "token": "<64-char-hex-token>",
    "user": {
      "id": 3,
      "name": "Nurradit",
      "email": "nurradit@travely.app",
      "created_at": "2026-12-15T15:29:41Z",
      "updated_at": "2026-12-15T15:29:41Z"
    }
  }
}
```
</details>

<details>
<summary><strong>2. Tambah & Edit Favorit (<code>POST /api/favorites</code>, <code>PUT /api/favorites/{id}</code>)</strong></summary>

Request Body:
```json
{
  "source_text": "Keren",
  "translated_text": "Cool",
  "source_language": "Indonesian",
  "target_language": "English",
  "category": "General"
}
```

Response Sukses (`201 Created` / `200 OK`):
```json
{
  "data": {
    "id": 1,
    "user_id": 3,
    "source_text": "Keren",
    "translated_text": "Cool",
    "source_language": "Indonesian",
    "target_language": "English",
    "category": "General",
    "created_at": "2026-12-16T21:24:00Z",
    "updated_at": "2026-12-16T21:24:00Z"
  }
}
```
</details>

Dokumentasi API lengkap beserta koleksi Postman tersedia di:
- [`docs/REST_API.md`](docs/REST_API.md)
- [`docs/REGISTER.md`](docs/REGISTER.md)
- [`docs/API_CONTRACT.md`](docs/API_CONTRACT.md)
- [`docs/postman/Travely.postman_collection.json`](docs/postman/Travely.postman_collection.json) & [`docs/postman/Register.postman_collection.json`](docs/postman/Register.postman_collection.json)

---

## 7. Struktur Proyek Flutter & Integrasi ML Kit

```text
lib/
├── main.dart
└── app/
    ├── bindings/initial_binding.dart          # DI GetX (USE_MOCK_API & USE_MOCK_ML + platform guard)
    ├── core/
    │   ├── config/app_config.dart             # Konfigurasi environment via --dart-define
    │   ├── theme/                             # AppColors, AppSpacing, AppTheme, ThemeController
    │   └── widgets/                           # Reusable buttons, banners, bottom nav, dialogs
    ├── data/
    │   ├── models/                            # UserModel, LanguageModel, FavoritePhrase
    │   └── services/                          # Auth, Favorite, ML Kit Translator/OCR, TTS, TokenStorage
    ├── modules/
    │   ├── splash/                            # Splash & session check
    │   ├── auth/                              # Login & Register
    │   ├── main_nav/                          # Bottom navigation (IndexedStack 3 tab)
    │   ├── translator/                        # Translator & Language Selection
    │   ├── ocr/                               # Camera / Gallery OCR
    │   ├── tts/                               # Pronunciation player & speed control
    │   ├── favorites/                         # List, search/filter, add/edit form
    │   └── about/                             # Theme toggle, team info, tech stack, logout
    └── routes/                                # Routes & AppPages
```

### Pengaturan `--dart-define` ([`app_config.dart`](lib/app/core/config/app_config.dart))
- `USE_MOCK_API` (default `true`): ubah ke `false` untuk menghubungkan aplikasi ke CodeIgniter 4 + MySQL.
- `API_BASE_URL` (default `http://10.0.2.2:8080`): sesuaikan ke `http://127.0.0.1:8080` untuk HP Android USB (dengan `adb reverse`) atau `http://127.0.0.1:8090` untuk Flutter Web proxy.
- `USE_MOCK_ML` (default `false`): aktif menggunakan Google ML Kit di Android/iOS, dan otomatis fallback ke mock jika dijalankan di Web/Desktop/Test.

---

## 8. Panduan Menjalankan Aplikasi & Backend

### Langkah 1 — Persiapan Database & Backend Lokal
1. Buka **XAMPP Control Panel** dan klik **Start** pada **MySQL** (dan **Apache** untuk phpMyAdmin).
2. Impor [`database/travely.sql`](database/travely.sql) melalui phpMyAdmin (`http://localhost/phpmyadmin/`).
3. Pasang dependensi Composer (sekali saja):
   ```powershell
   composer install --no-dev --working-dir=backend
   ```
4. Buat file `backend/.env` sesuai [`MULAI.md`](MULAI.md), lalu jalankan server API:
   ```powershell
   .\Mulai.cmd
   ```
   Pastikan `http://127.0.0.1:8080/` mengembalikan `{"message":"Travely API aktif","database":true}`.

### Langkah 2 — Menjalankan Aplikasi Flutter

- **HP Android Fisik via Kabel USB (ML Kit Asli + API Lokal)**
  ```powershell
  & "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" reverse tcp:8080 tcp:8080
  flutter run --dart-define=USE_MOCK_API=false --dart-define=USE_MOCK_ML=false --dart-define=API_BASE_URL=http://127.0.0.1:8080
  ```
- **Emulator Android (ML Kit Asli + API Lokal)**
  ```powershell
  flutter run --dart-define=USE_MOCK_API=false --dart-define=USE_MOCK_ML=false --dart-define=API_BASE_URL=http://10.0.2.2:8080
  ```
- **VS Code Preset (`.vscode/launch.json`)**: Pilih *Travely • ML Kit + API Lokal (HP USB)* atau *Travely • ML Kit + API Lokal (Emulator)* lalu tekan **F5**.
- **Google Chrome (membutuhkan Node.js untuk proxy CORS)**:
  ```powershell
  .\Web.cmd
  ```
  Lalu buka `http://127.0.0.1:8090` di Chrome.

---

## 9. Pengujian & Verifikasi

```powershell
# Analisis statis kode Dart & test
flutter analyze

# Unit & Widget tests (Auth, Translator, OCR, TTS, Favorites CRUD, TokenStorage)
flutter test

# Pengujian API langsung terhadap server lokal yang aktif (port 8080)
flutter test test/live_api.dart
node Tes.mjs
node TesRegister.mjs
```

Laporan lengkap hasil pengujian PRD (`TC-01` s.d. `TC-25`) terdokumentasi di [`docs/LAPORAN_UJI.md`](docs/LAPORAN_UJI.md) dan [`docs/INTEGRATION_GUIDE.md`](docs/INTEGRATION_GUIDE.md).
