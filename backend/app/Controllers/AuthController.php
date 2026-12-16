<?php
namespace App\Controllers;

use App\Filters\AuthFilter;
use App\Models\SessionModel;
use App\Models\UserModel;

class AuthController extends Api
{
    public function register()
    {
        $body = $this->input();
        $name = is_string($body['name'] ?? null) ? trim($body['name']) : '';
        $email = is_string($body['email'] ?? null) ? strtolower(trim($body['email'])) : '';
        $password = $body['password'] ?? null;
        $errors = [];

        if (mb_strlen($name) < 2 || mb_strlen($name) > 100 || preg_match('/[\x00-\x1F\x7F]/', $name)) {
            $errors['name'] = 'Nama harus terdiri dari 2 sampai 100 karakter.';
        }
        if (strlen($email) > 150 || !filter_var($email, FILTER_VALIDATE_EMAIL)) {
            $errors['email'] = 'Email tidak valid atau melebihi 150 karakter.';
        }
        if (!is_string($password) || trim($password) === '' || str_contains($password, "\0")
            || mb_strlen($password) < 8 || strlen($password) > 72) {
            $errors['password'] = 'Password minimal 8 karakter dan maksimal 72 byte.';
        }
        if (array_key_exists('password_confirmation', $body)
            && $body['password_confirmation'] !== $password) {
            $errors['password_confirmation'] = 'Konfirmasi password harus sama.';
        }
        if ($errors) {
            return $this->reply(['message' => reset($errors), 'errors' => $errors], 422);
        }

        // Keep account creation and the initial session atomic.
        $db = db_connect();
        $db->transBegin();
        try {
            $user = model(UserModel::class)->createAccount($name, $email, $password);
            if ($user === null) {
                $db->transRollback();
                $message = 'Email sudah terdaftar.';
                return $this->reply(['message' => $message, 'errors' => ['email' => $message]], 409);
            }
            $token = model(SessionModel::class)->issue($user['id']);
            if (!$db->transStatus()) {
                throw new \RuntimeException('Failed to create session');
            }
            $db->transCommit();
        } catch (\Throwable $e) {
            $db->transRollback();
            return $this->error('Pendaftaran gagal. Silakan coba lagi.', 500);
        }
        return $this->reply([
            'message' => 'Registrasi berhasil.',
            'data' => ['token' => $token, 'user' => $this->formatRow($user)],
        ], 201);
    }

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
