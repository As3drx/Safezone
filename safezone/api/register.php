<?php
require_once __DIR__ . '/_bootstrap.php';

$data = pull_data();

$first_name = $data['first_name'] ?? '';
$last_name = $data['last_name'] ?? '';
$username = $data['username'] ?? '';
$email = $data['email'] ?? '';
$password = $data['password'] ?? '';
$phone_number = $data['phone_number'] ?? '';

if (empty($first_name) || empty($last_name) || empty($username) || empty($email) || empty($password)) {
    json_out(['status' => 'error', 'message' => 'Please fill in all required fields'], 400);
}

// التحقق من وجود المستخدم أو الإيميل
$stmt_check = $pdo->prepare("SELECT id FROM app_users WHERE email = ? OR username = ?");
$stmt_check->execute([$email, $username]);
if ($stmt_check->fetch()) {
    json_out(['status' => 'error', 'message' => 'Username or email address is already in use'], 409);
}

// تشفير كلمة المرور وإضافة المستخدم
$hashed_password = password_hash($password, PASSWORD_DEFAULT);
$stmt_insert = $pdo->prepare("INSERT INTO app_users (first_name, last_name, username, email, phone_number, password) VALUES (?, ?, ?, ?, ?, ?)");

if ($stmt_insert->execute([$first_name, $last_name, $username, $email, $phone_number, $hashed_password])) {
    json_out(['status' => 'success', 'message' => 'Account created successfully']);
} else {
    json_out(['status' => 'error', 'message' => 'An error occurred while creating the account'], 500);
}