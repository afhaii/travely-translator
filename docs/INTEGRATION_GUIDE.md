# Travely Translator — Team Integration Guide

Panduan pembagian integrasi agar pekerjaan **Ahmad Fikri (Flutter UI, CRUD Favorit, Testing, Dokumentasi)**, **Muhammad Erge (ML Kit & Translator Logic)**, dan **Muhammad Nurradit (CodeIgniter 4 REST API & MySQL)** tidak saling bentrok.

---

## 1. Struktur Folder Flutter

```text
lib/
├── main.dart
└── app/
    ├── bindings/initial_binding.dart      # Dependency injection GetX
    ├── core/
    │   ├── config/app_config.dart         # USE_MOCK_API & API_BASE_URL
    │   ├── theme/                         # Design system tokens & ThemeData
    │   └── widgets/                       # Shared components (buttons, banners, nav, dialogs)
    ├── data/
    │   ├── models/                        # UserModel, LanguageModel, FavoritePhrase
    │   └── services/                      # Kontrak abstrak + implementasi API/Mock
    ├── modules/
    │   ├── splash/
    │   ├── auth/
    │   ├── main_nav/
    │   ├── translator/
    │   ├── ocr/
    │   ├── tts/
    │   ├── favorites/
    │   └── about/
    └── routes/
```

---

## 2. Integrasi Backend (Nurradit)

`ApiAuthService` ([auth_service.dart](file:///c:/Users/hid4v/Downloads/travely-trans/travely/lib/app/data/services/auth_service.dart)) dan `ApiFavoriteService` ([favorite_service.dart](file:///c:/Users/hid4v/Downloads/travely-trans/travely/lib/app/data/services/favorite_service.dart)) sudah siap memanggil REST API CodeIgniter 4 sesuai [API_CONTRACT.md](API_CONTRACT.md).

Saat backend siap diuji:
```bash
flutter run --dart-define=USE_MOCK_API=false --dart-define=API_BASE_URL=http://10.0.2.2:8080
```

---

## 3. Integrasi Google ML Kit & Device TTS (Erge)

Erge cukup membuat implementasi konkret dari 3 kontrak berikut tanpa mengubah UI:
1. `TranslatorService` di [translator_service.dart](file:///c:/Users/hid4v/Downloads/travely-trans/travely/lib/app/data/services/translator_service.dart)
   - `detectLanguage(text)` menggunakan `google_mlkit_language_id`
   - `isModelDownloaded(code)`, `downloadModel(code)`, `translate(...)` menggunakan `google_mlkit_translation`
   - Lempar `ModelNotDownloadedException` jika model belum terunduh agar bottom sheet *One tiny download* muncul otomatis.
   - Lempar `UnsupportedLanguageException` jika bahasa tidak didukung.
2. `OcrService` di [ocr_service.dart](file:///c:/Users/hid4v/Downloads/travely-trans/travely/lib/app/data/services/ocr_service.dart)
   - `scanText(OcrSource source)` menggunakan `image_picker` + `google_mlkit_text_recognition`
3. `TtsService` di [tts_service.dart](file:///c:/Users/hid4v/Downloads/travely-trans/travely/lib/app/data/services/tts_service.dart)
   - Implementasi menggunakan `flutter_tts`

Lalu ganti binding di [initial_binding.dart](file:///c:/Users/hid4v/Downloads/travely-trans/travely/lib/app/bindings/initial_binding.dart).
