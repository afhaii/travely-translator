<?php
namespace App\Database\Migrations;

use CodeIgniter\Database\Migration;

class Travely extends Migration
{
    public function up()
    {
        $this->db->query("CREATE TABLE users (
            id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(100) NOT NULL,
            email VARCHAR(150) NOT NULL UNIQUE, password VARCHAR(255) NOT NULL,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");
        $this->db->query("CREATE TABLE sessions_api (
            token_hash CHAR(64) PRIMARY KEY, user_id INT NOT NULL, expires_at DATETIME NOT NULL,
            FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
        ) ENGINE=InnoDB");
        $this->db->query("CREATE TABLE favorite_phrases (
            id INT AUTO_INCREMENT PRIMARY KEY, user_id INT NOT NULL,
            source_text TEXT NOT NULL, translated_text TEXT NOT NULL,
            source_language VARCHAR(50) NOT NULL, target_language VARCHAR(50) NOT NULL,
            category VARCHAR(100) NOT NULL,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");
    }

    public function down()
    {
        foreach (['favorite_phrases','sessions_api','users'] as $table) {
            $this->forge->dropTable($table);
        }
    }
}