<?php
/**
 * server/notifications.php
 * Simple notifications list endpoint matching the database structure:
 *  - id (int)
 *  - title (varchar)
 *  - text (varchar)
 *  - created_at (timestamp)
 *
 * Query params:
 *  - page (int, default 1)
 *  - per_page (int, default 20)
 *
 * Example response:
 * { "success": true, "page":1, "per_page":20, "total":42, "total_pages":3, "notifications": [ {...} ] }
 */

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');

$dbHost = '127.0.0.1';
$dbName = 'your_database';
$dbUser = 'your_db_user';
$dbPass = 'your_db_password';
$dbCharset = 'utf8mb4';

$dsn = "mysql:host=$dbHost;dbname=$dbName;charset=$dbCharset";
$options = [
    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    PDO::ATTR_EMULATE_PREPARES => false,
];

try {
    $pdo = new PDO($dsn, $dbUser, $dbPass, $options);
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(['success' => false, 'error' => 'Database connection failed']);
    exit;
}

$page = isset($_GET['page']) ? max(1, (int)$_GET['page']) : 1;
$perPage = isset($_GET['per_page']) ? max(1, min(100, (int)$_GET['per_page'])) : 20;
$offset = ($page - 1) * $perPage;

// Total count
$countStmt = $pdo->prepare('SELECT COUNT(*) as cnt FROM notifications');
$countStmt->execute();
$total = (int)$countStmt->fetchColumn();

$sql = 'SELECT id, title, text, created_at FROM notifications ORDER BY created_at DESC LIMIT :limit OFFSET :offset';
$stmt = $pdo->prepare($sql);
$stmt->bindValue(':limit', (int)$perPage, PDO::PARAM_INT);
$stmt->bindValue(':offset', (int)$offset, PDO::PARAM_INT);
$stmt->execute();
$rows = $stmt->fetchAll(PDO::FETCH_ASSOC);

echo json_encode([
    'success' => true,
    'page' => $page,
    'per_page' => $perPage,
    'total' => $total,
    'total_pages' => $perPage ? (int)ceil($total / $perPage) : 1,
    'notifications' => $rows,
]);

?>
