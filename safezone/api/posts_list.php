<?php
require_once __DIR__.'/_bootstrap.php';

// Main query to get all posts
$posts_sql = "
    SELECT p.*,
           (SELECT COUNT(*) FROM post_likes WHERE post_id = p.id) as likes_count,
           (SELECT COUNT(*) FROM comments WHERE post_id = p.id) as comments_count
    FROM posts p
    ORDER BY p.created_at DESC
";
$posts_stmt = $pdo->query($posts_sql);
$posts = $posts_stmt->fetchAll(PDO::FETCH_ASSOC);

if (!$posts) {
    json_out([]);
    exit;
}

$post_ids = array_column($posts, 'id');

// Fetch all comments for the retrieved posts in one query
$comments = [];
if (!empty($post_ids)) {
    $in_placeholders = implode(',', array_fill(0, count($post_ids), '?'));
    $comments_sql = "SELECT * FROM comments WHERE post_id IN ($in_placeholders) ORDER BY created_at ASC";
    $comments_stmt = $pdo->prepare($comments_sql);
    $comments_stmt->execute($post_ids);
    $all_comments = $comments_stmt->fetchAll(PDO::FETCH_ASSOC);

    // Group comments by post_id
    foreach ($all_comments as $comment) {
        $comments[$comment['post_id']][] = $comment;
    }
}

// Attach comments to their respective posts
foreach ($posts as &$post) {
    $post['comments'] = $comments[$post['id']] ?? [];
}

json_out($posts);