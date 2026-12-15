<?php

declare(strict_types=1);

ini_set('display_errors', '0');

$paths = [
    __DIR__ . '/../../backend_api/tasks.php',
    '/backend/tasks.php',
];

foreach ($paths as $path) {
    if (is_file($path)) {
        require $path;
        exit;
    }
}

http_response_code(500);

header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store');

echo json_encode([
    'success' => false,
    'message' => 'Backend entry point unavailable.',
], JSON_THROW_ON_ERROR);
