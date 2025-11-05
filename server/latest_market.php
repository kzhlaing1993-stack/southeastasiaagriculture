<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');

/*
 Simple endpoint that returns the latest (last) row from a `market_prices` table.
 Expected schema (example):
  - id INT PRIMARY KEY AUTO_INCREMENT
  - title VARCHAR(255)
  - location VARCHAR(128)
  - created_at DATETIME
  - rows_json TEXT    -- JSON-encoded array of rows, each row is {"label":..., "left":..., "right":...}

 The endpoint will return a JSON object:
 {
   "status": "success",
   "data": {
     "id": 123,
     "title": "...",
     "location": "YANGON",
     "created_at": "2025-11-03",
     "rows": [ {"label":"...","left":"...","right":"..."}, ... ]
   }
 }

 If DB is not configured or table not found it falls back to sample data for development.
*/

// DB credentials - replace with your actual values or include from a secure config
$dbHost = '127.0.0.1';
$dbName = 'your_database';
$dbUser = 'your_db_user';
$dbPass = 'your_db_password';
$dbCharset = 'utf8mb4';

try {
    $dsn = "mysql:host=$dbHost;dbname=$dbName;charset=$dbCharset";
    $options = [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ];
    $pdo = new PDO($dsn, $dbUser, $dbPass, $options);

    // Try to select the last row from market_prices
    $stmt = $pdo->query('SELECT id, title, location, created_at, rows_json FROM market_prices ORDER BY id DESC LIMIT 1');
    $row = $stmt->fetch();

    if ($row) {
        $rows = [];
        if (!empty($row['rows_json'])) {
            $decoded = json_decode($row['rows_json'], true);
            if (is_array($decoded)) $rows = $decoded;
        }

        // If rows_json not provided, try to create rows from other columns (simple fallback)
        if (empty($rows)) {
            // Example fallback: try to read numeric columns col1_left/col1_right etc (adjust to your schema)
            $rows = [
                ['label' => 'Sample', 'left' => '15000 - 16000', 'right' => '16000 - 17000']
            ];
        }

        echo json_encode(['status' => 'success', 'data' => [
            'id' => (int)$row['id'],
            'title' => $row['title'],
            'location' => $row['location'],
            'created_at' => $row['created_at'],
            'rows' => $rows
        ]], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_PRETTY_PRINT);
        exit;
    }

    // No row found - return sample
    echo json_encode(['status' => 'success', 'data' => [
        'id' => null,
        'title' => 'ကြက် / လက်ရှိဈေးနှုန်း',
        'location' => 'YANGON',
        'created_at' => date('Y-m-d'),
        'rows' => [
            ['label' => 'အသားထည်', 'left' => '15000 - 16000', 'right' => '16000 - 17000'],
            ['label' => '16500', 'left' => '16500', 'right' => '17500'],
            ['label' => '12500', 'left' => '12500', 'right' => '13500']
        ]
    ]], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_PRETTY_PRINT);
    exit;
} catch (Exception $e) {
    // On error, return a friendly sample payload (so client can still render during development)
    echo json_encode(['status' => 'success', 'data' => [
        'id' => null,
        'title' => 'ကြက် / လက်ရှိဈေးနှုန်း',
        'location' => 'YANGON',
        'created_at' => date('Y-m-d'),
        'rows' => [
            ['label' => 'အိတ္', 'left' => '15000 - 16000', 'right' => '16000 - 17000'],
            ['label' => '16500', 'left' => '16500', 'right' => '17500'],
            ['label' => '12500', 'left' => '12500', 'right' => '13500']
        ]
    ]], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_PRETTY_PRINT);
    exit;
}

?>