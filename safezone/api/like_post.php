<?php
require_once __DIR__ . '/_bootstrap.php';

$data = pull_data();
$postId = (int)($data['post_id'] ?? 0);
$userId = (int)($data['user_id'] ?? 0);

if ($postId <= 0 || $userId <= 0) {
    json_out(['status' => 'error', 'message' => 'Post ID and User ID are required'], 400);
}

// Check if the user has already liked this post
$stmt_check = $pdo->prepare("SELECT id FROM post_likes WHERE post_id = ? AND app_user_id = ?");
$stmt_check->execute([$postId, $userId]);
$existing_like = $stmt_check->fetch();

if ($existing_like) {
    // If like exists, remove it (unlike)
    $stmt_delete = $pdo->prepare("DELETE FROM post_likes WHERE id = ?");
    $stmt_delete->execute([$existing_like['id']]);
    $action = 'unliked';
} else {
    // If like does not exist, add it
    $stmt_insert = $pdo->prepare("INSERT INTO post_likes (post_id, app_user_id) VALUES (?, ?)");
    $stmt_insert->execute([$postId, $userId]);
    $action = 'liked';
}

// Get the new total likes count
$stmt_count = $pdo->prepare("SELECT COUNT(*) FROM post_likes WHERE post_id = ?");
$stmt_count->execute([$postId]);
$new_count = $stmt_count->fetchColumn();

json_out([
    'status' => 'success',
    'action' => $action,
    'likes_count' => (int)$new_count
]);