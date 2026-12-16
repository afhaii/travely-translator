-- Travely Translator | CodeIgniter 4 | MySQL 8 / MariaDB
-- Impor dari tab SQL atau Import di tingkat server phpMyAdmin.
-- Gunakan database baru. Tidak ada DROP, sesi aktif, atau sandi pengguna asli.
CREATE DATABASE IF NOT EXISTS travely CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE travely;
SET NAMES utf8mb4;
SET time_zone = '+00:00';

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE, password VARCHAR(255) NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE sessions_api (
    token_hash CHAR(64) PRIMARY KEY, user_id INT NOT NULL, expires_at DATETIME NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE favorite_phrases (
    id INT AUTO_INCREMENT PRIMARY KEY, user_id INT NOT NULL,
    source_text TEXT NOT NULL, translated_text TEXT NOT NULL,
    source_language VARCHAR(50) NOT NULL, target_language VARCHAR(50) NOT NULL,
    category VARCHAR(100) NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Riwayat migrasi agar php spark migrate mengenali skema ini.
CREATE TABLE migrations (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    version VARCHAR(255) NOT NULL,
    class VARCHAR(255) NOT NULL,
    `group` VARCHAR(255) NOT NULL,
    namespace VARCHAR(255) NOT NULL,
    time INT NOT NULL,
    batch INT UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

START TRANSACTION;
INSERT INTO migrations (version, class, `group`, namespace, time, batch)
VALUES ('2026-12-15-000001', CONCAT('App',CHAR(92),'Database',CHAR(92),'Migrations',CHAR(92),'Travely'), 'default', 'App', UNIX_TIMESTAMP(), 1);

-- Data demo lokal. Login Upin memakai upin@travely.app dan travely123.
-- Email non-demo disamarkan. Akun uji Postman memakai postman@example.test.
INSERT INTO users (id,name,email,password,created_at,updated_at) VALUES
    ('1', 'Ahmad Fikri', 'traveler@travely.app', '$2y$10$.PSIMqD9ps/7/RjKBxuLEOWzageaKqoeleDARwQvKomM0.dSBtxlu', '2026-12-15 15:29:41', '2026-12-15 15:29:41'),
    ('2', 'Erge', 'erge@travely.app', '$2y$10$bkvpQF9BgrSrgzv8w2e2ruRVt4vMwNAOcOuclDO700LKcECbjS7RS', '2026-12-15 15:29:41', '2026-12-15 15:29:41'),
    ('3', 'Nurradit', 'nurradit@travely.app', '$2y$10$GM.KBC92tmtJaeL8NZn.UuFiirYnrAuFNjAzIsW2LguBMGldVt.NG', '2026-12-15 15:29:41', '2026-12-15 15:29:41'),
    ('5', 'Upin', 'upin@travely.app', '$2y$10$nxZVpJ07KyjIBSfJ89p8DuHo7YkXg1ihX//C58.8tUtarLZMFEMXW', '2026-12-16 21:54:40', '2026-12-16 21:54:40'),
    ('6', 'Postman', 'postman@example.test', '$2y$10$xxYqNN0BTytl5N.RdTeeL.LU0E5JyXPSuAAVIsXA3Mu09N0zvggQi', '2026-12-16 21:58:45', '2026-12-16 21:58:45');

INSERT INTO favorite_phrases (id,user_id,source_text,translated_text,source_language,target_language,category,created_at,updated_at) VALUES
    ('1', '5', 'one two', '[ID] one two', 'English', 'Indonesian', 'General', '2026-12-16 21:55:03', '2026-12-16 21:55:03'),
    ('2', '5', 'Where is the hotel?', 'Di mana hotelnya?', 'English', 'Indonesian', 'Hotel', '2026-12-16 22:09:19', '2026-12-16 22:09:19'),
    ('3', '5', 'Where is the hotel?', 'Di mana hotelnya?', 'English', 'Indonesian', 'Hotel', '2026-12-16 22:09:53', '2026-12-16 22:09:53'),
    ('4', '5', 'Where is the hotel?', 'Di mana hotelnya?', 'English', 'Indonesian', 'Hotel', '2026-12-16 22:10:00', '2026-12-16 22:10:00'),
    ('5', '5', 'Good morning', 'Selamat pagi', 'English', 'Indonesian', 'General', '2026-12-16 22:10:58', '2026-12-16 22:13:26');

COMMIT;
