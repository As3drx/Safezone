<?php
require_once __DIR__ . '/_bootstrap.php';

$data = pull_data();
$postId = (int)($data['post_id'] ?? 0);
$reporterId = (int)($data['user_id'] ?? 0);

if ($postId <= 0 || $reporterId <= 0) {
    json_out(['status' => 'error', 'message' => 'Post ID and User ID are required'], 400);
}

// To prevent duplicate reports, you can add a check here if you want
// For now, we will just insert the report
$sql = "INSERT INTO post_reports (post_id, reporter_id) VALUES (?, ?)";
$stmt = $pdo->prepare($sql);
$stmt->execute([$postId, $reporterId]);

json_out(['status' => 'success', 'message' => 'Post reported successfully']);