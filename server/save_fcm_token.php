<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');

// Simple endpoint to save/update an FCM device token.
// Accepts POST fields:
//  - token (optional): user's API token for authentication
//  - fcm_token (required): the FCM registration token
//  - platform (optional): e.g. 'android' or 'ios'

$dbHost = '127.0.0.1';
$dbName = 'your_database';
$dbUser = 'your_db_user';
$dbPass = 'your_db_password';
$dbCharset = 'utf8mb4';

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

$fcm = isset($_POST['fcm_token']) ? trim($_POST['fcm_token']) : null;
$token = isset($_POST['token']) ? trim($_POST['token']) : null;
$platform = isset($_POST['platform']) ? trim($_POST['platform']) : null;

if (empty($fcm)) {
    echo json_encode(['status' => 'error', 'message' => 'Missing fcm_token']);
    exit;
}

try {
    $dsn = "mysql:host=$dbHost;dbname=$dbName;charset=$dbCharset";
    $options = [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ];
    $pdo = new PDO($dsn, $dbUser, $dbPass, $options);

    $userId = null;
    if (!empty($token)) {
        // try to map token to user id (adjust table/column names if different)
        $stmt = $pdo->prepare('SELECT id FROM users WHERE api_token = :t LIMIT 1');
        $stmt->execute([':t' => $token]);
        $row = $stmt->fetch();
        if ($row && isset($row['id'])) $userId = (int)$row['id'];
    }

    // If the fcm token already exists, update its user/platform/timestamps
    $stmt = $pdo->prepare('SELECT id FROM fcm_tokens WHERE fcm_token = :f LIMIT 1');
    $stmt->execute([':f' => $fcm]);
    $exists = $stmt->fetch();

    if ($exists && isset($exists['id'])) {
        $update = $pdo->prepare('UPDATE fcm_tokens SET user_id = :uid, platform = :plt, updated_at = NOW() WHERE id = :id');
        $update->execute([':uid' => $userId, ':plt' => $platform, ':id' => $exists['id']]);
        echo json_encode(['status' => 'success', 'message' => 'Token updated']);
        exit;
    }

    // Insert new
    $ins = $pdo->prepare('INSERT INTO fcm_tokens (user_id, fcm_token, platform, created_at, updated_at) VALUES (:uid, :f, :plt, NOW(), NOW())');
    $ins->execute([':uid' => $userId, ':f' => $fcm, ':plt' => $platform]);

    echo json_encode(['status' => 'success', 'message' => 'Token saved']);
    exit;
} catch (Exception $e) {
    echo json_encode(['status' => 'error', 'message' => 'Server error']);
    exit;
}

?>