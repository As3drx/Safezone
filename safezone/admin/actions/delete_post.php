<?php
session_start();

if (!isset($_SESSION['user_id'])) {
    http_response_code(403);
    exit('You must be logged in to perform this action.');
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header("Location: ../community.php");
    exit;
}

require_once __DIR__.'/../../inc/db.php';

$id = (int)($_POST['id'] ?? 0);

if ($id > 0) {
    try {
        $stmt = $pdo->prepare("DELETE FROM posts WHERE id = ?");
        $stmt->execute([$id]);
    } catch (PDOException $e) {
    }
}

header("Location: ../community.php");
exit;