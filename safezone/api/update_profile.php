<?php
require_once __DIR__ . '/_bootstrap.php';

$data = pull_data();

$userId = $data['user_id'] ?? 0;
if (!$userId) {
    json_out(['status' => 'error', 'message' => 'User ID is required'], 400);
}

// تقسيم الاسم الكامل إلى اسم أول وأخير
$fullName = trim($data['full_name'] ?? '');
$parts = explode(' ', $fullName, 2);
$firstName = $parts[0];
$lastName = $parts[1] ?? '';

$username = $data['username'] ?? '';
$email = $data['email'] ?? '';
$phoneNumber = $data['phone_number'] ?? '';

// تحديث البيانات في قاعدة البيانات
$sql = "UPDATE app_users 
        SET first_name = ?, last_name = ?, username = ?, email = ?, phone_number = ? 
        WHERE id = ?";

$stmt = $pdo->prepare($sql);
if ($stmt->execute([$firstName, $lastName, $username, $email, $phoneNumber, $userId])) {
    json_out(['status' => 'success', 'message' => 'Profile updated successfully']);
} else {
    json_out(['status' => 'error', 'message' => 'Failed to update profile'], 500);
}