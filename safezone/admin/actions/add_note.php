<?php
session_start();
if (!isset($_SESSION['user_id'])) {
    exit('Access Denied.');
}
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header("Location: ../dashboard.php");
    exit;
}

require_once __DIR__.'/../../inc/db.php';

$report_id = (int)($_POST['report_id'] ?? 0);
$note_text = trim($_POST['note_text'] ?? '');
$admin_id = (int)$_SESSION['user_id'];

if ($report_id > 0 && !empty($note_text)) {
    try {
        $stmt = $pdo->prepare("INSERT INTO report_notes (report_id, admin_id, note_text) VALUES (?, ?, ?)");
        $stmt->execute([$report_id, $admin_id, $note_text]);
    } catch (PDOException $e) {
        // You can log the error if needed
    }
}

// Redirect back to the same report details page
header("Location: ../report.php?id=" . $report_id);
exit;