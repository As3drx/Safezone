<?php
session_start();
if (!isset($_SESSION['user_id'])) { exit('Access Denied.'); }

require_once __DIR__.'/../../inc/db.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header("Location: ../users.php");
    exit;
}

$user_id = (int)($_POST['user_id'] ?? 0);
$current_status = $_POST['current_status'] ?? 'active';

if ($user_id > 0) {
    $new_status = ($current_status == 'active') ? 'suspended' : 'active';
    
    try {
        $stmt = $pdo->prepare("UPDATE app_users SET status = ? WHERE id = ?");
        $stmt->execute([$new_status, $user_id]);
        $_SESSION['flash_message_key'] = 'flash_user_status_updated';
    } catch (PDOException $e) {
        $_SESSION['flash_message'] = 'Error updating user status.';
    }
}

header("Location: ../user_details.php?id=" . $user_id);
exit;