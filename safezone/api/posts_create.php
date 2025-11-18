<?php
require_once __DIR__ . '/_bootstrap.php';

$data = pull_data();
if (empty($data['text'])) {
    json_out(['error' => 'Message text is required'], 400);
}

$appUserId = isset($data['app_user_id']) ? (int)$data['app_user_id'] : null;
$username = !empty($data['username']) ? trim($data['username']) : 'Anonymous';
$category = in_array($data['category'] ?? '', ['warning', 'help', 'general']) ? $data['category'] : 'warning';

$sql = "INSERT INTO posts (username, category, text, location, app_user_id) VALUES (?, ?, ?, ?, ?)";
$stmt = $pdo->prepare($sql);
$stmt->execute([
    $username,
    $category,
    $data['text'],
    $data['location'] ?? null,
    $appUserId 
]);

json_out(['ok' => true, 'post_id' => $pdo->lastInsertId()]);