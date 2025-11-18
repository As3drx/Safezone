<?php
require_once __DIR__.'/../inc/lang.php';

if (session_status() === PHP_SESSION_NONE) session_start();
if (!isset($_SESSION['user_id'])) { header("Location: login.php"); exit; }

require_once __DIR__.'/../inc/db.php';

$id = (int)($_GET['id'] ?? 0);
if ($id <= 0) exit("Invalid Post ID.");

$stmt = $pdo->prepare("SELECT * FROM posts WHERE id = ?");
$stmt->execute([$id]);
$post = $stmt->fetch();
if (!$post) exit("Post not found.");

$stmt_comments = $pdo->prepare("SELECT * FROM comments WHERE post_id = ? ORDER BY created_at ASC");
$stmt_comments->execute([$id]);
$comments = $stmt_comments->fetchAll();
?>
<!DOCTYPE html>
<html lang="<?= $_SESSION['lang'] ?>">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?= t('post_details_title') ?></title>
    <link rel="stylesheet" href="assets/style.css">
    <style>
        .navbar { background-color: var(--primary-color); color: white; padding: 1rem; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        .navbar .container { display: flex; justify-content: space-between; align-items: center; max-width: 1200px; margin: 0 auto; padding: 0 1rem; }
        .navbar a { color: white; text-decoration: none; font-weight: bold; }
        .container { max-width: 900px; margin: 2rem auto; padding: 0 1rem; }
        .post-content { line-height: 1.7; font-size: 1.1rem; }
        .comments-section { margin-top: 2rem; }
        .comment { border-bottom: 1px solid var(--border-color); padding: 1rem 0; }
        .comment-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 0.5rem; }
        .comment-author { font-weight: bold; }
        .comment-time { font-size: 0.8rem; color: #777; }
        .btn-danger { background-color: var(--error-color); color: white; border: none; padding: 5px 10px; cursor: pointer; border-radius: 5px; font-size: 0.8rem; }
    </style>
</head>
<body class="<?= $_SESSION['lang'] == 'ar' ? 'rtl' : '' ?>">
    <div class="navbar">
        <div class="container">
            <span><?= t('post_details_title') ?></span>
            <a href="community.php"><?= t('back_to_community') ?></a>
        </div>
    </div>

    <div class="container">
        <div class="card">
            <h3><?= t('original_post') ?></h3>
            <p><strong><?= t('table_username') ?>:</strong> <?= htmlspecialchars($post['username']) ?></p>
            <p><strong><?= t('table_timestamp') ?>:</strong> <?= htmlspecialchars($post['created_at']) ?></p>
            <hr>
            <p class="post-content"><?= nl2br(htmlspecialchars($post['text'])) ?></p>
        </div>

        <div class="card comments-section">
            <h3><?= t('comments') ?> (<?= count($comments) ?>)</h3>
            <?php if (empty($comments)): ?>
                <p><?= t('no_comments_found') ?></p>
            <?php else: ?>
                <?php foreach ($comments as $comment): ?>
                    <div class="comment">
                        <div class="comment-header">
                            <div>
                                <span class="comment-author"><?= htmlspecialchars($comment['username']) ?></span>
                                <span class="comment-time"><?= htmlspecialchars($comment['created_at']) ?></span>
                            </div>
                            <form action="actions/delete_comment.php" method="post" onsubmit="return confirm('<?= t('confirm_comment_delete_message') ?>');">
                                <input type="hidden" name="comment_id" value="<?= $comment['id'] ?>">
                                <input type="hidden" name="post_id" value="<?= $post['id'] ?>"> <!-- للعودة لنفس الصفحة -->
                                <button type="submit" class="btn-danger"><?= t('delete_btn') ?></button>
                            </form>
                        </div>
                        <p><?= nl2br(htmlspecialchars($comment['text'])) ?></p>
                    </div>
                <?php endforeach; ?>
            <?php endif; ?>
        </div>
    </div>
</body>
</html>