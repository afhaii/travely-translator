<?php
namespace App\Filters;

use App\Models\SessionModel;
use CodeIgniter\Filters\FilterInterface;
use CodeIgniter\HTTP\RequestInterface;
use CodeIgniter\HTTP\ResponseInterface;

class AuthFilter implements FilterInterface
{
    // Shared only for the lifetime of this HTTP request.
    private static ?\WeakMap $identities = null;

    public function before(RequestInterface $request, $arguments = null)
    {
        $header = $request->getHeaderLine('Authorization');
        if (preg_match('/^Bearer ([a-f0-9]{64})$/iD', $header, $match)) {
            $hash = hash('sha256', $match[1]);
            $user = model(SessionModel::class)->resolve($hash);
            if ($user !== null) {
                self::$identities ??= new \WeakMap();
                self::$identities[$request] = ['user' => $user, 'hash' => $hash];
                return;
            }
        }
        return service('response')->setStatusCode(401)->setJSON(['message' => 'Unauthorized']);
    }

    public static function identity(RequestInterface $request): array
    {
        return self::$identities[$request] ?? throw new \LogicException('Missing AuthFilter');
    }

    public function after(RequestInterface $request, ResponseInterface $response, $arguments = null)
    {
        unset(self::$identities[$request]);
    }
}
