<?php
require_once __DIR__.'/../../inc/lang.php';

$current_page = basename($_SERVER['PHP_SELF']);
$base_url = 'http://' . $_SERVER['HTTP_HOST'] . '/safezone/admin/';
?>
<!DOCTYPE html>
<html lang="<?= $_SESSION['lang'] ?? 'en' ?>">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SafeZone Admin</title>
    <link rel="stylesheet" href="<?= $base_url ?>assets/style.css?v=1.3">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <script src="https://unpkg.com/lucide@latest"></script>
</head>
<body class="<?= ($_SESSION['lang'] ?? 'en') == 'ar' ? 'rtl' : '' ?>">
    
<?php
// This PHP block checks for a flash message and displays it.
if (isset($_SESSION['flash_message'])) {
    echo '<div class="flash-message">' . htmlspecialchars($_SESSION['flash_message']) . '</div>';
    unset($_SESSION['flash_message']); // Unset the message so it doesn't show again.
}
?>

<div class="wrapper">
    <aside class="sidebar">
        <div class="sidebar-header">
            <img src="<?= $base_url ?>assets/logo.png" alt="SafeZone Logo" />
            <div class="sidebar-title"><h2>SafeZone</h2><p>Admin Panel</p></div>
        </div>
        <nav>
            <a href="dashboard.php" class="btn <?= $current_page == 'dashboard.php' ? 'active' : 'btn-ghost' ?>"><i data-lucide="shield-alert" class="icon"></i> Reports</a>
            <a href="community.php" class="btn <?= $current_page == 'community.php' ? 'active' : 'btn-ghost' ?>"><i data-lucide="message-square" class="icon"></i> Community</a>
            <a href="#" class="btn btn-ghost"><i data-lucide="users" class="icon"></i> Users</a>
            <a href="#" class="btn btn-ghost"><i data-lucide="settings" class="icon"></i> Settings</a>
        </nav>
    </aside>
    <div class="main-content">
        <header class="header">
            <div class="header-content">
                <div class="header-logo">
                    <img src="<?= $base_url ?>assets/logo.png" alt="SafeZone Logo" />
                    <div class="header-title"><h1>SafeZone</h1><p>Administrative Dashboard</p></div>
                </div>
            </div>
        </header>
        <main>