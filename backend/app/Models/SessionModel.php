<?php
namespace App\Models;

use CodeIgniter\Model;

class SessionModel extends Model
{
    protected $table = 'sessions_api';
    protected $primaryKey = 'token_hash';
    protected $useAutoIncrement = false;
    protected $allowedFields = ['token_hash', 'user_id', 'expires_at'];

    public function issue(int $userId): string
    {
        $token = bin2hex(random_bytes(32));
        $this->where('expires_at <=', gmdate('Y-m-d H:i:s'))->delete();
        $this->insert([
            'token_hash' => hash('sha256', $token),
            'user_id' => $userId,
            'expires_at' => gmdate('Y-m-d H:i:s', time() + 86400),
        ], false);
        return $token;
    }

    public function resolve(string $hash): ?array
    {
        return $this->select('users.id, users.name, users.email, users.created_at, users.updated_at')
            ->join('users', 'users.id = sessions_api.user_id')
            ->where('token_hash', $hash)
            ->where('expires_at >', gmdate('Y-m-d H:i:s'))->first();
    }
}
