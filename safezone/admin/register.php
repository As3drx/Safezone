<?php
require_once __DIR__.'/../inc/lang.php';
require_once __DIR__.'/../inc/db.php';
$errors = [];
$success_message = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $full_name = trim($_POST['full_name'] ?? '');
    $username = trim($_POST['username'] ?? '');
    $password = $_POST['password'] ?? '';
    $password_confirm = $_POST['password_confirm'] ?? '';

    if (empty($full_name) || empty($username) || empty($password)) $errors[] = 'Please fill all required fields.';
    if ($password !== $password_confirm) $errors[] = 'Passwords do not match.';
    if (strlen($password) < 6) $errors[] = 'Password must be at least 6 characters.';

    $stmt = $pdo->prepare("SELECT id FROM users WHERE username = ?");
    $stmt->execute([$username]);
    if ($stmt->fetch()) $errors[] = 'This username is already taken.';

    if (empty($errors)) {
        $password_hash = password_hash($password, PASSWORD_DEFAULT);
        $sql = "INSERT INTO users (full_name, username, password_hash) VALUES (?, ?, ?)";
        $stmt = $pdo->prepare($sql);
        $stmt->execute([$full_name, $username, $password_hash]);
        $success_message = 'Account created successfully! You can now log in.';
    }
}
?>
<!DOCTYPE html>
<html lang="<?= $_SESSION['lang'] ?>">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?= t('register_title') ?></title>
    <link rel="stylesheet" href="assets/style.css">
</head>
<body class="<?= $_SESSION['lang'] == 'ar' ? 'rtl' : '' ?>">
    <div class="auth-container">
        <div class="auth-card">
            <h2><?= t('register_title') ?></h2>
            <?php if (!empty($errors)): ?>
                <div class="alert alert-error">
                    <?php foreach ($errors as $error): ?><p><?= htmlspecialchars($error) ?></p><?php endforeach; ?>
                </div>
            <?php endif; ?>
            <?php if ($success_message): ?>
                <div class="alert alert-success"><p><?= htmlspecialchars($success_message) ?></p></div>
            <?php else: ?>
                <form method="POST">
                    <input type="text" name="full_name" class="form-control" placeholder="<?= t('full_name') ?>" required>
                    <input type="text" name="username" class="form-control" placeholder="<?= t('username') ?>" required>
                    <input type="password" name="password" class="form-control" placeholder="<?= t('password') ?>" required>
                    <input type="password" name="password_confirm" class="form-control" placeholder="<?= t('confirm_password') ?>" required>
                    <button type="submit" class="btn"><?= t('register_btn') ?></button>
                </form>
            <?php endif; ?>
            <div class="auth-link">
                <p><?= t('have_account') ?> <a href="login.php"><?= t('login_btn') ?></a></p>
            </div>
        </div>
    </div>
</body>
</html>