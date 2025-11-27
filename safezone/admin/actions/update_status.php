<?php
session_start();

if (!isset($_SESSION['user_id'])) {
    http_response_code(403);
    exit('You must be logged in to perform this action.');
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header("Location: ../dashboard.php");
    exit;
}

require_once __DIR__.'/../../inc/db.php';
require_once __DIR__.'/../../inc/notifications.php';

$id = (int)($_POST['id'] ?? 0);
$status = $_POST['status'] ?? '';
$allowed = ['new','verified','in_progress','cleared','false_report'];

$admin_username = $_SESSION['username'] ?? 'Admin';

if ($id > 0 && in_array($status, $allowed)) {
    $stmt = $pdo->prepare("UPDATE reports SET status = ?, updated_by = ? WHERE id = ?");
    $stmt->execute([$status, $admin_username, $id]);
    
    try {
        $stmt_user = $pdo->prepare("
            SELECT u.fcm_token 
            FROM reports r JOIN app_users u ON r.app_user_id = u.id
            WHERE r.id = ? AND u.fcm_token IS NOT NULL
        ");
        $stmt_user->execute([$id]);
        $user = $stmt_user->fetch();

        if ($user && !empty($user['fcm_token'])) {
            $fcm_token = $user['fcm_token'];
            $title = 'Report Status Updated';
            $body = "The status of your report has been updated to: " . ucfirst($status);
            
            $data_payload = ['type' => 'status_update'];
            send_fcm_notification($fcm_token, $title, $body, $data_payload);
        }
    } catch (Exception $e) { }

    $_SESSION['flash_message_key'] = 'flash_status_updated';
}

header("Location: ../report.php?id=" . $id);
exit;
