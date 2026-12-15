-- Travely Translator | CodeIgniter 4 | MySQL 8 / MariaDB
-- Impor dari tab SQL atau Import di tingkat server phpMyAdmin.
-- Gunakan database baru. Tidak ada DROP, sesi aktif, atau data favorit pribadi.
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

-- Akun demo dengan hash bcrypt baru, sesuai Demo.php.
INSERT INTO users (name, email, password) VALUES
    ('Ahmad Fikri', 'traveler@travely.app', '$2y$10$zOHgNg.2bnOvuORjrvMsm.yhxz0pYfFioHY1z8wIQE55Oi5bbCM72'),
    ('Erge', 'erge@travely.app', '$2y$10$ejuqHsRzx.8waShxB6aVl.D2Qyev.Tv1uphamByiv4.99VSjyScKe'),
    ('Nurradit', 'nurradit@travely.app', '$2y$10$H4QtcKC0l0e3wkD42rSyvuh4imNau.HZ1aLD1/Bkiw0BS6kHfOq1m');
COMMIT;
