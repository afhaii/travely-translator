<?php
namespace App\Models;

use CodeIgniter\Model;

class UserModel extends Model
{
    protected $table = 'users';
    protected $allowedFields = ['name', 'email', 'password'];

    public function createAccount(string $name, string $email, string $password): ?array
    {
        // The UNIQUE email index also handles concurrent registrations.
        try {
            $id = $this->insert([
                'name' => $name,
                'email' => $email,
                'password' => password_hash($password, PASSWORD_BCRYPT),
            ]);
        } catch (\CodeIgniter\Database\Exceptions\DatabaseException $e) {
            if ((int) $e->getCode() === 1062) {
                return null;
            }
            throw $e;
        }
        if ($id === false) {
            if ((int) $this->db->error()['code'] === 1062) {
                return null;
            }
            throw new \RuntimeException('Cannot create account.');
        }
        return $this->select('id, name, email, created_at, updated_at')->find($id);
    }

    public function verify(string $email, string $password): ?array
    {
        $user = $this->where('email', trim($email))->first();
        if (!$user || !password_verify($password, $user['password'])) {
            return null;
        }
        unset($user['password']);
        return $user;
    }
}
