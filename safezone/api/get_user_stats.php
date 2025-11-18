<?php
require_once __DIR__ . '/_bootstrap.php';

if (!isset($_GET['user_id'])) { 
    json_out(['error' => 'User ID is required'], 400);
}

$userId = (int)$_GET['user_id'];

$stmt_reports = $pdo->prepare("SELECT COUNT(*) as count FROM reports WHERE app_user_id = ?");
$stmt_reports->execute([$userId]);
$reports_count = $stmt_reports->fetchColumn();

$stmt_posts = $pdo->prepare("SELECT COUNT(*) as count FROM posts WHERE app_user_id = ?");
$stmt_posts->execute([$userId]);
$posts_count = $stmt_posts->fetchColumn();

json_out([
    'reports_count' => (int)$reports_count,
    'posts_count' => (int)$posts_count
]);

