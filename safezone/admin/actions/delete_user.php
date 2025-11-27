<?php
session_start();
if (!isset($_SESSION['user_id'])) { exit('Access Denied.'); }

require_once __DIR__.'/../../inc/db.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header("Location: ../users.php");
    exit;
}

$user_id = (int)($_POST['id'] ?? 0);

if ($user_id > 0) {
    try {
        $stmt = $pdo->prepare("DELETE FROM app_users WHERE id = ?");
        $stmt->execute([$user_id]);
        $_SESSION['flash_message_key'] = 'flash_user_deleted';
    } catch (PDOException $e) {
        $_SESSION['flash_message'] = 'Error deleting user.';
    }
}

header("Location: ../users.php");
exit;