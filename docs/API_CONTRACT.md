# Travely Translator — REST API & Database Contract

Kontrak ini menjadi acuan integrasi antara aplikasi **Flutter (UI & Favorites CRUD)** dan backend **CodeIgniter 4 + MySQL** (Nurradit).

Base URL lokal (Android Emulator): `http://10.0.2.2:8080`

Untuk mengaktifkan mode API asli di Flutter:
```bash
flutter run --dart-define=USE_MOCK_API=false --dart-define=API_BASE_URL=http://10.0.2.2:8080
```

---

## 1. Database Schema (MySQL)

### `users`
| Column | Type | Constraints |
|---|---|---|
| `id` | `INT` | `PRIMARY KEY AUTO_INCREMENT` |
| `name` | `VARCHAR(100)` | `NOT NULL` |
| `email` | `VARCHAR(150)` | `NOT NULL UNIQUE` |
| `password` | `VARCHAR(255)` | `NOT NULL` (bcrypt / Argon2 hash) |
| `created_at` | `DATETIME` | |
| `updated_at` | `DATETIME` | |

### `favorite_phrases`
| Column | Type | Constraints |
|---|---|---|
| `id` | `INT` | `PRIMARY KEY AUTO_INCREMENT` |
| `user_id` | `INT` | `NOT NULL`, `FOREIGN KEY REFERENCES users(id) ON DELETE CASCADE` |
| `source_text` | `TEXT` | `NOT NULL` |
| `translated_text` | `TEXT` | `NOT NULL` |
| `source_language` | `VARCHAR(50)` | `NOT NULL` |
| `target_language` | `VARCHAR(50)` | `NOT NULL` |
| `category` | `VARCHAR(100)` | `NOT NULL` (`General`, `Hotel`, `Restaurant`, `Transportation`, `Shopping`, `Emergency`) |
| `created_at` | `DATETIME` | |
| `updated_at` | `DATETIME` | |

---

## 2. Authentication Endpoints

### `POST /api/auth/register`
Membuat akun baru dan langsung memulai sesi 24 jam. Lihat [panduan registrasi](REGISTER.md). Backend harus memvalidasi email unik dan menyimpan kata sandi
dengan password hashing yang aman (jangan menyimpan kata sandi mentah).

Request:
```json
{
  "name": "Traveler Name",
  "email": "traveler@example.com",
  "password": "minimum-8-characters"
}
```

Response `201 Created` menggunakan bentuk session yang sama dengan login:
```json
{
  "data": {
    "token": "<jwt-or-bearer-token>",
    "user": {
      "id": 2,
      "name": "Traveler Name",
      "email": "traveler@example.com",
      "created_at": "2026-12-16T00:00:00Z"
    }
  }
}
```

Email yang sudah digunakan sebaiknya mengembalikan `409 Conflict` (atau `422`
untuk validasi) dengan body `{ "message": "Email is already registered." }`.

### `POST /api/auth/login`
Request:
```json
{
  "email": "traveler@travely.app",
  "password": "your-password"
}
```
Response `200 OK`:
```json
{
  "data": {
    "token": "<jwt-or-bearer-token>",
    "user": {
      "id": 1,
      "name": "Ahmad Fikri",
      "email": "traveler@travely.app",
      "created_at": "2026-12-15T00:00:00Z",
      "updated_at": "2026-12-15T00:00:00Z"
    }
  }
}
```
Error `401 Unauthorized`:
```json
{
  "message": "Invalid email or password."
}
```

### `POST /api/auth/logout`
Headers: `Authorization: Bearer <token>`  
Response `200 OK`: `{ "message": "Logged out" }`

### `GET /api/auth/me`
Headers: `Authorization: Bearer <token>`  
Response `200 OK`:
```json
{
  "data": {
    "id": 1,
    "name": "Ahmad Fikri",
    "email": "traveler@travely.app"
  }
}
```

---

## 3. Favorite Phrases Endpoints (Authenticated)

Semua endpoint `/api/favorites*` wajib memverifikasi header `Authorization: Bearer <token>` dan menentukan kepemilikan dari `user_id` pada token (bukan dari payload client).

### `GET /api/favorites`
Response `200 OK`:
```json
{
  "data": [
    {
      "id": 1,
      "user_id": 1,
      "source_text": "Where is the nearest hotel?",
      "translated_text": "Di mana hotel terdekat?",
      "source_language": "English",
      "target_language": "Indonesian",
      "category": "Hotel",
      "created_at": "2026-12-15T03:00:00Z",
      "updated_at": "2026-12-15T03:00:00Z"
    }
  ]
}
```

### `GET /api/favorites/{id}`
Response `200 OK` (atau `403`/`404` jika bukan milik user).

### `POST /api/favorites`
Request:
```json
{
  "source_text": "Where is the nearest hotel?",
  "translated_text": "Di mana hotel terdekat?",
  "source_language": "English",
  "target_language": "Indonesian",
  "category": "Hotel"
}
```
Response `201 Created`: objek `FavoritePhrase` di dalam key `"data"`.

### `PUT /api/favorites/{id}`
Request sama dengan `POST /api/favorites`.  
Response `200 OK`: objek `FavoritePhrase` terbaru di dalam key `"data"`.

### `DELETE /api/favorites/{id}`
Response `200 OK` / `204 No Content`.
