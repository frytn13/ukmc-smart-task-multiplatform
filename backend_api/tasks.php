<?php

declare(strict_types=1);

require_once __DIR__ . '/config.php';

ini_set('display_errors', '0');

configureHttp();

function readJsonBody(): array
{
    $contentType = strtolower(
        trim(
            explode(
                ';',
                $_SERVER['CONTENT_TYPE'] ?? ''
            )[0]
        )
    );

    if ($contentType !== 'application/json') {
        sendError(
            415,
            'Content-Type harus application/json.'
        );
    }

    $raw = file_get_contents('php://input');

    if ($raw === false || trim($raw) === '') {
        sendError(400, 'Request body tidak boleh kosong.');
    }

    try {
        $decoded = json_decode(
            $raw,
            false,
            512,
            JSON_THROW_ON_ERROR
        );
    } catch (JsonException) {
        sendError(400, 'Format JSON tidak valid.');
    }

    if (!$decoded instanceof stdClass) {
        sendError(400, 'Request body harus berupa object JSON.');
    }

    return get_object_vars($decoded);
}

function getTaskId(): int
{
    $id = filter_var(
        $_GET['id'] ?? null,
        FILTER_VALIDATE_INT,
        [
            'options' => [
                'min_range' => 1,
                'max_range' => 4294967295,
            ],
        ]
    );

    if ($id === false) {
        sendError(422, 'ID task tidak valid.');
    }

    return $id;
}

function validateTitle(mixed $value): string
{
    if (!is_string($value)) {
        sendError(422, 'Judul harus berupa teks.');
    }

    $title = trim($value);

    if ($title === '') {
        sendError(422, 'Judul wajib diisi.');
    }

    if (mb_strlen($title, 'UTF-8') > 255) {
        sendError(
            422,
            'Judul maksimal 255 karakter.'
        );
    }

    return $title;
}

function validateNote(mixed $value): string
{
    if ($value === null) {
        return '';
    }

    if (!is_string($value)) {
        sendError(422, 'Catatan harus berupa teks.');
    }

    $note = trim($value);

    if (mb_strlen($note, 'UTF-8') > 10000) {
        sendError(
            422,
            'Catatan maksimal 10000 karakter.'
        );
    }

    return $note;
}

function validatePriority(mixed $value): string
{
    if (
        !is_string($value)
        || !in_array(
            $value,
            ['Low', 'Medium', 'High'],
            true
        )
    ) {
        sendError(
            422,
            'Priority harus Low, Medium, atau High.'
        );
    }

    return $value;
}

function validateDeadline(mixed $value): ?string
{
    if ($value === null || $value === '') {
        return null;
    }

    if (
        !is_string($value)
        || preg_match(
            '/^\d{4}-\d{2}-\d{2}$/D',
            $value
        ) !== 1
    ) {
        sendError(
            422,
            'Deadline harus menggunakan format YYYY-MM-DD.'
        );
    }

    $parts = explode('-', $value);

    $year = (int) $parts[0];
    $month = (int) $parts[1];
    $day = (int) $parts[2];

    if (
        $year < 1000
        || !checkdate($month, $day, $year)
    ) {
        sendError(422, 'Tanggal deadline tidak valid.');
    }

    return $value;
}

function validateDone(mixed $value): int
{
    if ($value === true || $value === 1) {
        return 1;
    }

    if ($value === false || $value === 0) {
        return 0;
    }

    sendError(
        422,
        'Status done harus berupa boolean atau 0/1.'
    );
}

function validateFields(
    array $data,
    array $allowedFields
): void {
    $unknownFields = array_diff(
        array_keys($data),
        $allowedFields
    );

    if ($unknownFields !== []) {
        sendError(
            422,
            'Field tidak didukung: '
            . implode(', ', $unknownFields)
        );
    }
}

function normalizeTask(array $row): array
{
    return [
        'id' => (int) $row['id'],
        'title' => (string) $row['title'],
        'note' => (string) ($row['note'] ?? ''),
        'priority' => (string) $row['priority'],
        'deadline' => $row['deadline'] === null
            ? null
            : (string) $row['deadline'],
        'done' => (bool) $row['done'],
        'created_at' => (string) $row['created_at'],
        'updated_at' => (string) $row['updated_at'],
    ];
}

function findTask(PDO $pdo, int $id): ?array
{
    $statement = $pdo->prepare(
        'SELECT
            id,
            title,
            note,
            priority,
            deadline,
            done,
            created_at,
            updated_at
         FROM tasks
         WHERE id = ?'
    );

    $statement->execute([$id]);

    $row = $statement->fetch();

    return $row === false
        ? null
        : normalizeTask($row);
}

$method = $_SERVER['REQUEST_METHOD'] ?? 'GET';

$allowedMethods = [
    'GET',
    'POST',
    'PATCH',
    'DELETE',
];

if (!in_array($method, $allowedMethods, true)) {
    header('Allow: GET, POST, PATCH, DELETE, OPTIONS');

    sendError(405, 'HTTP method tidak didukung.');
}

try {
    $pdo = getDatabase();

    /*
    |--------------------------------------------------------------------------
    | READ
    |--------------------------------------------------------------------------
    */

    if ($method === 'GET') {
        $statement = $pdo->query(
            'SELECT
                id,
                title,
                note,
                priority,
                deadline,
                done,
                created_at,
                updated_at
             FROM tasks
             ORDER BY id DESC'
        );

        $rows = $statement->fetchAll();

        $tasks = array_map(
            'normalizeTask',
            $rows
        );

        sendJson(200, [
            'success' => true,
            'data' => $tasks,
        ]);
    }

    /*
    |--------------------------------------------------------------------------
    | CREATE
    |--------------------------------------------------------------------------
    */

    if ($method === 'POST') {
        $data = readJsonBody();

        validateFields(
            $data,
            [
                'title',
                'note',
                'priority',
                'deadline',
            ]
        );

        $title = validateTitle(
            $data['title'] ?? ''
        );

        $note = validateNote(
            $data['note'] ?? ''
        );

        $priority = validatePriority(
            array_key_exists('priority', $data)
                ? $data['priority']
                : 'Medium'
        );

        $deadline = validateDeadline(
            $data['deadline'] ?? null
        );

        $statement = $pdo->prepare(
            'INSERT INTO tasks (
                title,
                note,
                priority,
                deadline,
                done
             ) VALUES (?, ?, ?, ?, 0)'
        );

        $statement->execute([
            $title,
            $note,
            $priority,
            $deadline,
        ]);

        $id = (int) $pdo->lastInsertId();

        sendJson(201, [
            'success' => true,
            'message' => 'Task berhasil ditambahkan.',
            'id' => $id,
            'data' => findTask($pdo, $id),
        ]);
    }

    /*
    |--------------------------------------------------------------------------
    | UPDATE
    |--------------------------------------------------------------------------
    */

    if ($method === 'PATCH') {
        $id = getTaskId();

        $data = readJsonBody();

        validateFields(
            $data,
            [
                'title',
                'note',
                'priority',
                'deadline',
                'done',
            ]
        );

        if ($data === []) {
            sendError(
                422,
                'Tidak ada field yang diperbarui.'
            );
        }

        $updates = [];
        $parameters = [];

        if (array_key_exists('title', $data)) {
            $updates[] = 'title = ?';

            $parameters[] = validateTitle(
                $data['title']
            );
        }

        if (array_key_exists('note', $data)) {
            $updates[] = 'note = ?';

            $parameters[] = validateNote(
                $data['note']
            );
        }

        if (array_key_exists('priority', $data)) {
            $updates[] = 'priority = ?';

            $parameters[] = validatePriority(
                $data['priority']
            );
        }

        if (array_key_exists('deadline', $data)) {
            $updates[] = 'deadline = ?';

            $parameters[] = validateDeadline(
                $data['deadline']
            );
        }

        if (array_key_exists('done', $data)) {
            $updates[] = 'done = ?';

            $parameters[] = validateDone(
                $data['done']
            );
        }

        $parameters[] = $id;

        $sql = 'UPDATE tasks SET '
            . implode(', ', $updates)
            . ' WHERE id = ?';

        $statement = $pdo->prepare($sql);

        $statement->execute($parameters);

        $task = findTask($pdo, $id);

        if ($task === null) {
            sendError(404, 'Task tidak ditemukan.');
        }

        sendJson(200, [
            'success' => true,
            'message' => 'Task berhasil diperbarui.',
            'data' => $task,
        ]);
    }

    /*
    |--------------------------------------------------------------------------
    | DELETE
    |--------------------------------------------------------------------------
    */

    if ($method === 'DELETE') {
        $id = getTaskId();

        $statement = $pdo->prepare(
            'DELETE FROM tasks WHERE id = ?'
        );

        $statement->execute([$id]);

        if ($statement->rowCount() === 0) {
            sendError(404, 'Task tidak ditemukan.');
        }

        sendJson(200, [
            'success' => true,
            'message' => 'Task berhasil dihapus.',
        ]);
    }

    sendError(405, 'HTTP method tidak didukung.');

} catch (PDOException $exception) {
    error_log(
        '[SmartTask][Database] '
        . $exception->getMessage()
    );

    sendError(
        500,
        'Terjadi kesalahan pada database.'
    );

} catch (Throwable $exception) {
    error_log(
        '[SmartTask][Server] '
        . $exception->getMessage()
    );

    sendError(
        500,
        'Terjadi kesalahan pada server.'
    );
}
