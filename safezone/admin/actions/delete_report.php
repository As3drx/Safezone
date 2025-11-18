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

$id = (int)($_POST['id'] ?? 0);

if ($id > 0) {
    try {
        $stmt = $pdo->prepare("DELETE FROM reports WHERE id = ?");
        $stmt->execute([$id]);
        $_SESSION['flash_message'] = 'Report deleted successfully!';
    } catch (PDOException $e) {
        $_SESSION['flash_message'] = 'Error: Could not delete report.';
    }
}

// After deleting, redirect to the main dashboard
header("Location: ../dashboard.php");
exit;