<?php
session_start();
if (!isset($_SESSION['user_id'])) { exit('Access Denied.'); }
if ($_SERVER['REQUEST_METHOD'] !== 'POST') { header("Location: ../community.php"); exit; }

require_once __DIR__.'/../../inc/db.php';

$commentId = (int)($_POST['comment_id'] ?? 0);
$postId = (int)($_POST['post_id'] ?? 0); 

if ($commentId > 0) {
    try {
        $stmt = $pdo->prepare("DELETE FROM comments WHERE id = ?");
        $stmt->execute([$commentId]);
    } catch (PDOException $e) { /* Log error if needed */ }
}


if ($postId > 0) {
    header("Location: ../post_details.php?id=" . $postId);
} else {
    header("Location: ../community.php");
}
exit;