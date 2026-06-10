<?php

$pdo = new PDO('mysql:host=127.0.0.1;port=3336;dbname=shop;charset=utf8mb4', 'root', 'root', [
    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION
]);

$inputFile = 'orders.csv';
$errorFile = 'errors.txt';

$in = fopen($inputFile, 'r');
$out = fopen($errorFile, 'w');

if (!$in) {
    die('Cannot open input file: ' . $inputFile . PHP_EOL);
}

if (!$out) {
    fclose($in);
    die('Cannot open error file: ' . $errorFile . PHP_EOL);
}

// подготовим запросы заранее (быстрее и безопаснее)
$checkClient = $pdo->prepare("SELECT COUNT(*) FROM clients WHERE id = ?");
$checkItem = $pdo->prepare("SELECT COUNT(*) FROM merchandise WHERE id = ?");
$insertOrder = $pdo->prepare("
    INSERT INTO orders (item_id, customer_id, comment, status, order_date)
    VALUES (?, ?, ?, 'new', NOW())
");

$stats = [
    'total' => 0,
    'imported' => 0,
    'skipped_comment' => 0,
    'skipped_empty' => 0,
    'errors_format' => 0,
    'errors_client' => 0,
    'errors_item' => 0,
    'errors_db' => 0,
];

while (($line = fgets($in)) !== false) {
    $stats['total']++;
    $originalLine = $line;
    $line = trim($line);

    // пропускаем пустые строки
    if ($line === '') {
        $stats['skipped_empty']++;
        continue;
    }

    // пропускаем комментарии (строки с #)
    if (str_starts_with($line, '#')) {
        $stats['skipped_comment']++;
        continue;
    }

    // удаляем комментарии в конце строки (например: 6;16;   # пробелы как комментарий)
    if (preg_match('/\s+#.*$/', $line)) {
        $line = preg_replace('/\s+#.*$/', '', $line);
        $line = trim($line);
    }

    $parts = explode(';', $line);

    // проверка количества полей
    if (count($parts) !== 3) {
        $stats['errors_format']++;
        fwrite($out, "FORMAT_ERROR: {$originalLine}" . PHP_EOL);
        continue;
    }

    [$itemId, $customerId, $comment] = $parts;

    // удаляем пробелы из itemId и customerId
    $itemId = trim($itemId);
    $customerId = trim($customerId);

    // проверка чисел
    if ($itemId === '' || $customerId === '') {
        $stats['errors_format']++;
        fwrite($out, "EMPTY_FIELDS: {$originalLine}" . PHP_EOL);
        continue;
    }

    if (!ctype_digit($itemId) || !ctype_digit($customerId)) {
        $stats['errors_format']++;
        fwrite($out, "INVALID_NUMBER: {$originalLine}" . PHP_EOL);
        continue;
    }

    // нормализуем комментарий (убираем ведущие/завершающие пробелы)
    $comment = trim($comment);

    // Проверка: разрешаем любые UTF-8 символы (включая русский текст)
    // Prepared statements уже защищают от SQL injection
    // Проверяем только валидность UTF-8 и длину (опционально)
    if (!mb_check_encoding($comment, 'UTF-8')) {
        $stats['errors_format']++;
        fwrite($out, "INVALID_FORMAT: {$originalLine}" . PHP_EOL);
        continue;
    }

    // Проверка: только буквы, цифры, пробелы и базовая пунктуация
    // Разрешено: . , ! ? - _
    // Запрещено: @ # $ % ^ & * ( ) и другие спецсимволы
    if ($comment !== '' && !preg_match('/^[\p{L}\p{N}\s\.\,\!\?\-\_]+$/u', $comment)) {
        $stats['errors_special_chars']++;
        fwrite($out, "INVALID_FORMAT: {$originalLine}" . PHP_EOL);
        continue;
    }

    // Ограничение длины комментария (VARCHAR 255 или больше)
    if (mb_strlen($comment) > 1000) {
        $stats['errors_format']++;
        fwrite($out, "COMMENT_TOO_LONG: {$originalLine}" . PHP_EOL);
        continue;
    }

    // проверка существования клиента
    $checkClient->execute([$customerId]);
    if (!$checkClient->fetchColumn()) {
        $stats['errors_client']++;
        fwrite($out, "CLIENT_NOT_FOUND: {$originalLine}" . PHP_EOL);
        continue;
    }

    // проверка товара
    $checkItem->execute([$itemId]);
    if (!$checkItem->fetchColumn()) {
        $stats['errors_item']++;
        fwrite($out, "ITEM_NOT_FOUND: {$originalLine}" . PHP_EOL);
        continue;
    }

    // вставка с обработкой ошибок PDO
    try {
        $insertOrder->execute([$itemId, $customerId, $comment]);
        $stats['imported']++;
    } catch (PDOException $e) {
        $stats['errors_db']++;
        fwrite($out, "DB_ERROR: {$originalLine} | {$e->getMessage()}" . PHP_EOL);
    }
}

fclose($in);
fclose($out);

// вывод статистики
echo "Import finished\n";
echo "Total lines:       {$stats['total']}\n";
echo "Imported:          {$stats['imported']}\n";
echo "Skipped (comment): {$stats['skipped_comment']}\n";
echo "Skipped (empty):   {$stats['skipped_empty']}\n";
echo "Errors format:     {$stats['errors_format']}\n";
echo "Errors client:     {$stats['errors_client']}\n";
echo "Errors item:       {$stats['errors_item']}\n";
echo "Errors DB:         {$stats['errors_db']}\n";
echo "Errors file: {$errorFile}\n";