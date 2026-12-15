<?php
namespace App\Controllers;

class Api extends BaseController
{
    protected function reply($body, $code = 200)
    {
        return $this->response->setStatusCode($code)->setJSON($body);
    }

    protected function error($message, $code = 422)
    {
        return $this->reply(['message'=>$message], $code);
    }

    public function index()
    {
        return $this->reply(['message'=>'Travely API aktif', 'database'=>db_connect()->query('SELECT 1')->getNumRows() === 1]);
    }

    protected function input(): array
    {
        $body = json_decode($this->request->getBody(), true);
        return is_array($body) ? $body : [];
    }

    protected function formatRow(array $row): array
    {
        unset($row['password']);
        foreach (['id','user_id'] as $field) {
            if (isset($row[$field])) $row[$field] = (int)$row[$field];
        }
        foreach (['created_at','updated_at'] as $field) {
            $row[$field] = str_replace(' ', 'T', $row[$field]).'Z';
        }
        return $row;
    }

}
