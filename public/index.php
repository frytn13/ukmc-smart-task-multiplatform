<?php

declare(strict_types=1);

ini_set('display_errors', '0');

$indexFile = __DIR__ . '/index.html';

if (!is_file($indexFile)) {
    http_response_code(503);

    header(
        'Content-Type: text/plain; charset=utf-8'
    );

    header('Cache-Control: no-store');

    echo 'UKMC Smart Task Web is unavailable.';

    exit;
}

header('Content-Type: text/html; charset=utf-8');
header('Cache-Control: no-cache, must-revalidate');
header('X-Content-Type-Options: nosniff');

readfile($indexFile);
