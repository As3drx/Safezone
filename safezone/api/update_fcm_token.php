<?php
require_once __DIR__ . '/_bootstrap.php';

$data = pull_data();

$userId = $data['user_id'] ?? 0;
$fcmToken = $data['fcm_token'] ?? null;

if (empty($userId) || empty($fcmToken)) {
    json_out([
        'status' => 'error',
        'message' => 'User ID and FCM token are required'
    ], 400);
}

try {
    $sql = "UPDATE app_users SET fcm_token = ? WHERE id = ?";
    $stmt = $pdo->prepare($sql);
    
    if ($stmt->execute([$fcmToken, $userId])) {
        json_out([
            'status' => 'success',
            'message' => 'FCM token updated successfully'
        ]);
    } else {
        json_out([
            'status' => 'error',
            'message' => 'Failed to update FCM token'
        ], 500);
    }

} catch (PDOException $e) {
    // في حال حدوث خطأ في قاعدة البيانات
    json_out([
        'status' => 'error',
        'message' => 'Database error: ' . $e->getMessage()
    ], 500);
}
?>