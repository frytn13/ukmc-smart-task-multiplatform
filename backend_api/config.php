<?php

declare(strict_types=1);

function sendJson(int $statusCode, array $payload): never
{
    http_response_code($statusCode);

    echo json_encode(
        $payload,
        JSON_UNESCAPED_UNICODE
        | JSON_UNESCAPED_SLASHES
        | JSON_INVALID_UTF8_SUBSTITUTE
        | JSON_THROW_ON_ERROR
    );

    exit;
}

function sendError(int $statusCode, string $message): never
{
    sendJson($statusCode, [
        'success' => false,
        'message' => $message,
    ]);
}

function configureHttp(): void
{
    header('Content-Type: application/json; charset=utf-8');
    header('Cache-Control: no-store');
    header('X-Content-Type-Options: nosniff');

    $allowedOrigin = getenv('SMARTTASK_CORS_ORIGIN');

    if ($allowedOrigin === false || $allowedOrigin === '') {
        $allowedOrigin = '*';
    }

    $requestOrigin = $_SERVER['HTTP_ORIGIN'] ?? '';

    if ($allowedOrigin === '*') {
        header('Access-Control-Allow-Origin: *');
    } else {
        header('Vary: Origin');

        if ($requestOrigin === $allowedOrigin) {
            header(
                'Access-Control-Allow-Origin: '
                . $allowedOrigin
            );
        }
    }

    header(
        'Access-Control-Allow-Methods: '
        . 'GET, POST, PATCH, DELETE, OPTIONS'
    );

    header(
        'Access-Control-Allow-Headers: Content-Type'
    );

    header('Access-Control-Max-Age: 600');

    if (($_SERVER['REQUEST_METHOD'] ?? '') === 'OPTIONS') {
        http_response_code(204);
        exit;
    }
}

function requireEnvironment(string $name): string
{
    $value = getenv($name);

    if ($value === false || $value === '') {
        throw new RuntimeException(
            'Database configuration is incomplete.'
        );
    }

    return $value;
}

function environmentOrDefault(
    string $name,
    string $default
): string {
    $value = getenv($name);

    return $value === false || $value === ''
        ? $default
        : $value;
}

function getDatabase(): PDO
{
    $localDatabase = getenv('SMARTTASK_DB_NAME');

    $isLocal = $localDatabase !== false
        && $localDatabase !== '';

    if ($isLocal) {
        $host = environmentOrDefault(
            'SMARTTASK_DB_HOST',
            'localhost'
        );

        $port = environmentOrDefault(
            'SMARTTASK_DB_PORT',
            '3306'
        );

        $database = requireEnvironment(
            'SMARTTASK_DB_NAME'
        );

        $username = requireEnvironment(
            'SMARTTASK_DB_USER'
        );

        $password = requireEnvironment(
            'SMARTTASK_DB_PASSWORD'
        );
    } else {
        $host = requireEnvironment('DB_HOST');

        $port = requireEnvironment('DB_PORT');

        $database = requireEnvironment('DB_NAME');

        $username = requireEnvironment('DB_USERNAME');

        $password = requireEnvironment('DB_PASSWORD');
    }

    $validatedPort = filter_var(
        $port,
        FILTER_VALIDATE_INT,
        [
            'options' => [
                'min_range' => 1,
                'max_range' => 65535,
            ],
        ]
    );

    if ($validatedPort === false) {
        throw new RuntimeException(
            'Invalid database port.'
        );
    }

    if (
        !class_exists(PDO::class)
        || !in_array(
            'mysql',
            PDO::getAvailableDrivers(),
            true
        )
    ) {
        throw new RuntimeException(
            'PDO MySQL driver is unavailable.'
        );
    }

    $dsn = sprintf(
        'mysql:host=%s;port=%d;dbname=%s;charset=utf8mb4',
        $host,
        $validatedPort,
        $database
    );

    $options = [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,

        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,

        PDO::ATTR_EMULATE_PREPARES => false,

        PDO::ATTR_STRINGIFY_FETCHES => false,
    ];

    if (!$isLocal) {
        if (
            !defined('PDO::MYSQL_ATTR_SSL_CIPHER')
            || !defined(
                'PDO::MYSQL_ATTR_SSL_VERIFY_SERVER_CERT'
            )
        ) {
            throw new RuntimeException(
                'MySQL TLS configuration is unavailable.'
            );
        }

        $options[
            PDO::MYSQL_ATTR_SSL_CIPHER
        ] = 'DEFAULT';

        /*
         * Wasmer managed databases use a private CA.
         * TLS encryption remains enabled.
         */

        $options[
            PDO::MYSQL_ATTR_SSL_VERIFY_SERVER_CERT
        ] = false;
    }

    $pdo = new PDO(
        $dsn,
        $username,
        $password,
        $options
    );

    if (!$isLocal) {
        $tls = $pdo->query(
            "SHOW SESSION STATUS LIKE 'Ssl_cipher'"
        )->fetch(PDO::FETCH_NUM);

        if (
            $tls === false
            || !isset($tls[1])
            || $tls[1] === ''
        ) {
            throw new RuntimeException(
                'Database TLS connection is required.'
            );
        }
    }

    return $pdo;
}
