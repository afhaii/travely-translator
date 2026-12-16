<?php
$routes->get('/', 'Api::index');
$routes->post('api/auth/register', 'AuthController::register');
$routes->post('api/auth/login', 'AuthController::login');

$routes->group('api', ['filter' => 'travelyAuth'], static function ($routes) {
    $routes->get('auth/me', 'AuthController::me');
    $routes->post('auth/logout', 'AuthController::logout');
    $routes->get('favorites', 'FavoriteController::index');
    $routes->get('favorites/(:num)', 'FavoriteController::show/$1');
    $routes->post('favorites', 'FavoriteController::create');
    $routes->put('favorites/(:num)', 'FavoriteController::update/$1');
    $routes->delete('favorites/(:num)', 'FavoriteController::delete/$1');
});
