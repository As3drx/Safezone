<?php
header("Cache-Control: no-cache, no-store, must-revalidate");
header("Pragma: no-cache");
header("Expires: 0");

require_once __DIR__.'/../inc/lang.php';

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

if (!isset($_SESSION['user_id'])) {
    header("Location: login.php");
    exit;
}

require_once __DIR__.'/../inc/db.php';

try {
    $stmt = $pdo->prepare("SELECT * FROM posts ORDER BY created_at DESC");
    $stmt->execute();
    $posts = $stmt->fetchAll();
} catch (PDOException $e) {
    die("Error fetching posts: " . $e->getMessage());
}

function truncate($text, $length = 50) {
    return mb_strlen($text, 'UTF-8') > $length ? mb_substr($text, 0, $length, 'UTF-8') . '...' : $text;
}
?>
<!DOCTYPE html>
<html lang="<?= $_SESSION['lang'] ?>">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?= t('community_moderation_title') ?></title>
    <link rel="stylesheet" href="assets/style.css">
    <style>
        .navbar { background-color: var(--primary-color); color: white; padding: 1rem; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        .navbar .container { display: flex; justify-content: space-between; align-items: center; max-width: 1200px; margin: 0 auto; padding: 0 1rem; }
        .navbar a { color: white; text-decoration: none; font-weight: bold; }
        .container { max-width: 1200px; margin: 2rem auto; padding: 0 1rem; }
        .table { width: 100%; border-collapse: collapse; margin-top: 1.5rem; font-size: 0.9rem; }
        .table th, .table td { padding: 0.8rem; border-bottom: 1px solid var(--border-color); }
        body.rtl .table th, body.rtl .table td { text-align: right; }
        body:not(.rtl) .table th, body:not(.rtl) .table td { text-align: left; }
        .table th { background-color: #f9f9f9; font-weight: 600; }
        .table tr:hover { background-color: #ffebee; }
        .btn-secondary { background-color: #f1f1f1; color: var(--text-color); border: 1px solid var(--border-color); }
        .btn-danger { background-color: var(--error-color); color: white; border: none; padding: 5px 10px; cursor: pointer; border-radius: 5px; font-size: 0.8rem; }
        .btn-danger:hover { background-color: #a71c1c; }
        .modal-overlay { position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0, 0, 0, 0.6); display: none; justify-content: center; align-items: center; z-index: 1000; }
        .modal-content { background: white; padding: 2rem; border-radius: 8px; box-shadow: 0 5px 15px rgba(0,0,0,0.3); width: 90%; max-width: 400px; text-align: center; }
        .modal-buttons { margin-top: 1.5rem; display: flex; justify-content: center; gap: 1rem; }
    </style>
</head>
<body class="<?= $_SESSION['lang'] == 'ar' ? 'rtl' : '' ?>">
    <div class="navbar">
        <div class="container">
            <span><?= t('community_moderation_title') ?></span>
            <a href="dashboard.php"><?= t('back_to_dashboard') ?></a>
        </div>
    </div>

    <div class="container">
        <div class="card">
            <h2><?= t('community_posts') ?></h2>
            <div style="overflow-x: auto;">
                <table class="table">
                    <thead>
                        <tr>
                            <th>#</th>
                            <th><?= t('table_username') ?></th>
                            <th><?= t('table_post_text') ?></th>
                            <th><?= t('table_category') ?></th>
                            <th><?= t('table_timestamp') ?></th>
                            <th><?= t('table_actions') ?></th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php $row_number = 1; ?>
                        <?php if (isset($posts) && !empty($posts)): ?>
                            <?php foreach ($posts as $p): ?>
                            <tr>
                                <td><?= $row_number++ ?></td>
                                <td><?= htmlspecialchars($p['username']) ?></td>
                                <td title="<?= htmlspecialchars($p['text']) ?>"><?= htmlspecialchars(truncate($p['text'])) ?></td>
                                <td><?= htmlspecialchars($p['category']) ?></td>
                                <td><?= htmlspecialchars($p['created_at']) ?></td>
                                <td>
<a href="post_details.php?id=<?= $p['id'] ?>" class="btn btn-secondary"><?= t('details_btn') ?></a>
<button type="button" class="btn-danger" style="margin-inline-start: 5px;" onclick="showDeleteModal(<?= $p['id'] ?>)"><?= t('delete_btn') ?></button>                                </td>
                            </tr>
                            <?php endforeach; ?>
                        <?php else: ?>
                            <tr>
                                <td colspan="6" style="text-align: center;"><?= t('no_posts_found') ?></td>
                            </tr>
                        <?php endif; ?>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <div id="deleteModal" class="modal-overlay">
        <div class="modal-content">
            <h3><?= t('confirm_post_delete_title') ?></h3>
            <p><?= t('confirm_post_delete_message') ?></p>
            <div class="modal-buttons">
                <button type="button" class="btn btn-secondary" onclick="hideDeleteModal()"><?= t('cancel_btn') ?></button>
                <form id="deleteForm" action="actions/delete_post.php" method="post">
                    <input type="hidden" name="id" id="postIdToDelete">
                    <button type="submit" class="btn-danger"><?= t('delete_btn') ?></button>
                </form>
            </div>
        </div>
    </div>

    <script>
        const modal = document.getElementById('deleteModal');
        const postIdInput = document.getElementById('postIdToDelete');
        function showDeleteModal(id) {
            postIdInput.value = id;
            modal.style.display = 'flex';
        }
        function hideDeleteModal() {
            modal.style.display = 'none';
        }
        window.onclick = function(event) {
            if (event.target == modal) {
                hideDeleteModal();
            }
        }
    </script>
</body>
</html>