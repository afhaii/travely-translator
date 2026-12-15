<?php
namespace App\Models;

use CodeIgniter\Model;

class FavoritePhraseModel extends Model
{
    protected $table = 'favorite_phrases';
    protected $allowedFields = [
        'user_id', 'source_text', 'translated_text', 'source_language', 'target_language', 'category',
    ];

    public function ownedBy(int $userId): self
    {
        return $this->where('user_id', $userId);
    }
}
