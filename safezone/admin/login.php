<?php
require_once __DIR__.'/../inc/lang.php';
require_once __DIR__.'/../inc/db.php';
$error = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $username = trim($_POST['username'] ?? '');
    $password = $_POST['password'] ?? '';
    $stmt = $pdo->prepare("SELECT * FROM admins WHERE username = ?");
    $stmt->execute([$username]);
    $user = $stmt->fetch();
    if ($user && password_verify($password, $user['password_hash'])) {
        $_SESSION['user_id'] = $user['id'];
        $_SESSION['username'] = $user['username'];
        header("Location: dashboard.php");
        exit;
    } else {
        $error = 'Invalid username or password.';
    }
}
?>
<!DOCTYPE html>
<html lang="<?= $_SESSION['lang'] ?>">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?= t('login_title') ?></title>
    <link rel="stylesheet" href="assets/style.css">
</head>
<body class="<?= $_SESSION['lang'] == 'ar' ? 'rtl' : '' ?>">
    <div class="auth-container">
        <div class="auth-card">
            <div class="lang-switcher">
                <a href="?lang=<?= $_SESSION['lang'] == 'en' ? 'ar' : 'en' ?>">
                    <?= $_SESSION['lang'] == 'en' ? 'العربية' : 'English' ?>
                </a>
            </div>
            <h2>SafeZone Admin</h2>
            <?php if ($error): ?>
                <div class="alert alert-error"><p><?= htmlspecialchars($error) ?></p></div>
            <?php endif; ?>
            <form method="POST">
                <input type="text" name="username" class="form-control" placeholder="<?= t('username') ?>" required>
                <input type="password" name="password" class="form-control" placeholder="<?= t('password') ?>" required>
                <button type="submit" class="btn"><?= t('login_btn') ?></button>
            </form>
            <div class="auth-link">
                <p><?= t('no_account') ?> <a href="register.php"><?= t('create_one') ?></a></p>
            </div>
        </div>
    </div>
</body>
</html>