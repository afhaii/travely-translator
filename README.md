# Travely Translator

**Translate Anywhere, Understand Everywhere.**

Travely Translator adalah aplikasi mobile berbasis **Flutter & GetX** untuk membantu wisatawan menerjemahkan teks dengan deteksi bahasa otomatis, ekstraksi teks dari gambar (**OCR**), pelafalan suara (**Text-to-Speech**), serta pengelolaan **Favorite Phrases** yang tersinkron dengan akun pengguna melalui **CodeIgniter 4 REST API & MySQL**.

---

## Fitur MVP

- **Splash & Auth Session Check**: Memeriksa token tersimpan sebelum masuk ke Login atau Home.
- **Login (Email & Password)**: Validasi input, toggle visibilitas password, serta penanganan sesi token.
- **Translator & Auto Language Detection**: Input hingga 500 karakter, pemilihan bahasa sumber/tujuan, tombol tukar bahasa (*swap*), state loading, model download prompt, unsupported language, failure retry, salin hasil, dan simpan ke favorit.
- **OCR (Scan & Translate)**: Ambil teks dari kamera atau galeri, edit teks hasil ekstraksi, lalu teruskan langsung ke Translator.
- **Text-to-Speech (TTS)**: Putar teks asli maupun hasil terjemahan dengan kontrol kecepatan (`0.75×`, `1×`, `1.25×`) dan tombol hentikan.
- **Favorites CRUD**: Tambah, lihat, edit, hapus (dengan dialog konfirmasi), pencarian kata kunci, dan filter kategori (`General`, `Hotel`, `Restaurant`, `Transportation`, `Shopping`, `Emergency`).
- **About & Logout**: Informasi aplikasi, teknologi, anggota tim, dan tombol keluar akun.

---

## Tim Pengembang

| Anggota | Tanggung Jawab |
|---|---|
| **Muhammad Erge Fakhreza Nasution** | Integrasi Google ML Kit & Logika Translator |
| **Muhammad Nurradit Fatahillah** | Backend CodeIgniter 4 REST API & Database MySQL |
| **Ahmad Fikri Hidayat Al Islami** | Flutter UI, Favorites CRUD, Testing & Dokumentasi |

---

## Menjalankan Aplikasi

Mode demo/lokal (default, menggunakan mock ML Kit + penyimpanan lokal per user):
```bash
flutter pub get
flutter run
```
Kredensial demo lokal: `traveler@travely.app` / `travely123`.

Mode terhubung ke Backend CodeIgniter 4:
```bash
flutter run --dart-define=USE_MOCK_API=false --dart-define=API_BASE_URL=http://10.0.2.2:8080
```

## Pengujian

```bash
flutter analyze
flutter test
```

Dokumentasi lanjutan tersedia di [docs/API_CONTRACT.md](docs/API_CONTRACT.md) dan [docs/INTEGRATION_GUIDE.md](docs/INTEGRATION_GUIDE.md).
