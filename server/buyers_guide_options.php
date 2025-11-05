<?php
// buyers_guide_options.php
// Returns distinct categories, subcategories and countries from buyers table
header('Content-Type: application/json; charset=utf-8');

$DB_HOST = '127.0.0.1';
$DB_NAME = 'your_database';
$DB_USER = 'your_user';
$DB_PASS = 'your_password';

try {
    $pdo = new PDO("mysql:host=$DB_HOST;dbname=$DB_NAME;charset=utf8mb4", $DB_USER, $DB_PASS, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_COLUMN,
    ]);
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(['status' => 'error', 'message' => 'DB connection failed']);
    exit;
}

try {
    $cats = $pdo->query('SELECT DISTINCT TRIM(category) FROM buyers WHERE category IS NOT NULL AND category != "" ORDER BY category COLLATE utf8mb4_unicode_ci')->fetchAll();
    $subs = $pdo->query('SELECT DISTINCT TRIM(subcategory) FROM buyers WHERE subcategory IS NOT NULL AND subcategory != "" ORDER BY subcategory COLLATE utf8mb4_unicode_ci')->fetchAll();
    $ctrs = $pdo->query('SELECT DISTINCT TRIM(country) FROM buyers WHERE country IS NOT NULL AND country != "" ORDER BY country COLLATE utf8mb4_unicode_ci')->fetchAll();

    echo json_encode([
        'status' => 'success',
        'categories' => array_values($cats),
        'subcategories' => array_values($subs),
        'countries' => array_values($ctrs),
    ], JSON_UNESCAPED_UNICODE);
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(['status' => 'error', 'message' => 'Query failed']);
}
