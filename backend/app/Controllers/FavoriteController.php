<?php
namespace App\Controllers;

use App\Filters\AuthFilter;
use App\Models\FavoritePhraseModel;

class FavoriteController extends Api
{
    private function userId(): int
    {
        return AuthFilter::identity($this->request)['user']['id'];
    }

    private function owned(): FavoritePhraseModel
    {
        return model(FavoritePhraseModel::class)->ownedBy($this->userId());
    }

    public function index()
    {
        $rows = $this->owned()->orderBy('id', 'DESC')->findAll();
        return $this->reply(['data' => array_map([$this, 'formatRow'], $rows)]);
    }

    public function show(string $id)
    {
        return $this->detail($id, 200);
    }

    private function detail(string $id, int $status)
    {
        $row = $this->owned()->find($id);
        return $row ? $this->reply(['data' => $this->formatRow($row)], $status)
                    : $this->error('Favorite not found', 404);
    }

    public function create()
    {
        return $this->savePhrase(null);
    }

    public function update(string $id)
    {
        return $this->savePhrase($id);
    }

    private function savePhrase(?string $id)
    {
        if ($id !== null && !$this->owned()->find($id)) {
            return $this->error('Favorite not found', 404);
        }
        $body = $this->input();
        $data = [];
        foreach (['source_text'=>16000,'translated_text'=>16000,'source_language'=>50,
                  'target_language'=>50,'category'=>100] as $key=>$limit) {
            $value = $body[$key] ?? null;
            if (!is_string($value) || trim($value)==='' || mb_strlen($value)>$limit) {
                return $this->error("Kolom $key wajib diisi, maksimal $limit karakter.");
            }
            $data[$key] = trim($value);
        }
        if (!in_array($data['category'],['General','Hotel','Restaurant','Transportation','Shopping','Emergency'],true)) {
            return $this->error('Kategori tidak valid.');
        }
        if ($id === null) {
            $id = model(FavoritePhraseModel::class)->insert($data + ['user_id' => $this->userId()]);
            return $this->detail($id, 201);
        }
        $this->owned()->update($id, $data);
        return $this->detail($id, 200);
    }

    public function delete(string $id)
    {
        if (!$this->owned()->find($id)) {
            return $this->error('Favorite not found', 404);
        }
        $this->owned()->delete($id);
        return $this->reply(['message' => 'Deleted']);
    }
}
