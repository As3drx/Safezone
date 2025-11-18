<?php
require_once __DIR__ . '/_bootstrap.php';

$data = pull_data();

$identifier = $data['identifier'] ?? '';
$password = $data['password'] ?? '';

if (empty($identifier) || empty($password)) {
    json_out(['status' => 'error', 'message' => 'Username/email and password are required'], 400);
}

$stmt = $pdo->prepare("SELECT id, first_name, last_name, username, email, phone_number, password FROM app_users WHERE email = ? OR username = ?");
$stmt->execute([$identifier, $identifier]);
$user = $stmt->fetch();

if ($user && password_verify($password, $user['password'])) {
    
    json_out([
        'status' => 'success',
        'message' => 'Login successful',
        'user_id' => (int)$user['id'],
        'first_name' => $user['first_name'],
        'last_name' => $user['last_name'],
        'username' => $user['username'],
        'email' => $user['email'],
        'phone_number' => $user['phone_number']
    ]);
} else {
    json_out(['status' => 'error', 'message' => 'Invalid login details'], 401);
}