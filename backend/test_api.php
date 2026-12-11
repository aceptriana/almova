<?php

require __DIR__ . '/vendor/autoload.php';

$app = require_once __DIR__ . '/bootstrap/app.php';
$kernel = $app->make(Illuminate\Contracts\Http\Kernel::class);

echo "--- 1. Testing GET /api/services ---\n";
$req1 = Illuminate\Http\Request::create('/api/services', 'GET');
$res1 = $kernel->handle($req1);
echo "Status: " . $res1->getStatusCode() . "\n";
echo "Response: " . $res1->getContent() . "\n\n";

echo "--- 2. Testing POST /api/login ---\n";
$req2 = Illuminate\Http\Request::create('/api/login', 'POST', [
    'email' => 'customer@almova.id',
    'password' => 'password123',
]);
$res2 = $kernel->handle($req2);
echo "Status: " . $res2->getStatusCode() . "\n";
echo "Response: " . $res2->getContent() . "\n\n";

$loginData = json_decode($res2->getContent(), true);
$token = $loginData['data']['token'] ?? null;

if ($token) {
    echo "--- 3. Testing GET /api/trips (Authenticated) ---\n";
    $req3 = Illuminate\Http\Request::create('/api/trips', 'GET');
    $req3->headers->set('Authorization', 'Bearer ' . $token);
    $res3 = $kernel->handle($req3);
    echo "Status: " . $res3->getStatusCode() . "\n";
    echo "Response: " . $res3->getContent() . "\n\n";

    echo "--- 4. Testing GET /api/wallet (Authenticated) ---\n";
    $req4 = Illuminate\Http\Request::create('/api/wallet', 'GET');
    $req4->headers->set('Authorization', 'Bearer ' . $token);
    $res4 = $kernel->handle($req4);
    echo "Status: " . $res4->getStatusCode() . "\n";
    echo "Response: " . $res4->getContent() . "\n\n";
}

