<?php
namespace App\Controllers;

use App\Filters\AuthFilter;
use App\Models\SessionModel;
use App\Models\UserModel;

class AuthController extends Api
{
    public function login()
    {
        $body = $this->input();
        $email = $body['email'] ?? null;
        $password = $body['password'] ?? null;
        if (!is_string($email) || !filter_var(trim($email), FILTER_VALIDATE_EMAIL)
            || !is_string($password) || $password === '') {
            return $this->error('Email dan password wajib diisi dengan benar.');
        }
        $user = model(UserModel::class)->verify($email, $password);
        if (!$user) {
            return $this->error('Invalid email or password.', 401);
        }
        $token = model(SessionModel::class)->issue($user['id']);
        return $this->reply(['data' => ['token' => $token, 'user' => $this->formatRow($user)]]);
    }

    public function me()
    {
        $user = AuthFilter::identity($this->request)['user'];
        return $this->reply(['data' => $this->formatRow($user)]);
    }

    public function logout()
    {
        model(SessionModel::class)->delete(AuthFilter::identity($this->request)['hash']);
        return $this->reply(['message' => 'Logged out']);
    }
}
