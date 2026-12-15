<?php

declare(strict_types=1);

ini_set('display_errors', '0');

header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store');
header('X-Content-Type-Options: nosniff');

$pdoMysqlAvailable = class_exists(PDO::class)
    && in_array(
        'mysql',
        PDO::getAvailableDrivers(),
        true
    );

$mbstringAvailable = function_exists('mb_strlen');

echo json_encode(
    [
        'success' => true,
        'application' => 'UKMC Smart Task',
        'version' => '1.0.0',
        'service' => 'REST API',
        'status' => 'running',
        'runtime' => [
            'php' => PHP_MAJOR_VERSION
                . '.'
                . PHP_MINOR_VERSION,

            'pdo_mysql' => $pdoMysqlAvailable,

            'mbstring' => $mbstringAvailable,
        ],
        'endpoint' => '/tasks.php',
    ],
    JSON_UNESCAPED_UNICODE
    | JSON_UNESCAPED_SLASHES
    | JSON_THROW_ON_ERROR
);
