<?php
require_once __DIR__ . '/_bootstrap.php';

$data = pull_data();
$commentId = (int)($data['comment_id'] ?? 0);
$reporterId = (int)($data['user_id'] ?? 0);

if ($commentId <= 0 || $reporterId <= 0) {
    json_out(['status' => 'error', 'message' => 'Comment ID and User ID are required'], 400);
}

$sql = "INSERT INTO comment_reports (comment_id, reporter_id) VALUES (?, ?)";
$stmt = $pdo->prepare($sql);
$stmt->execute([$commentId, $reporterId]);

json_out(['status' => 'success', 'message' => 'Comment reported successfully']);