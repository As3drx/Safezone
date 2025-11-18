<?php
require_once __DIR__ . '/_bootstrap.php';
// تضمين ملف دالة الإشعارات الذي أنشأناه سابقاً
require_once __DIR__ . '/../inc/notifications.php';

$data = pull_data();
if (empty($data)) {
    json_out(['error' => 'No data received'], 400);
}

$postId = (int)($data['post_id'] ?? 0);
$text = trim($data['text'] ?? '');

if ($postId <= 0 || empty($text)) {
    json_out(['error' => 'Post ID and comment text are required'], 400);
}

$username = trim($data['username'] ?? 'Anonymous');
if (empty($username)) $username = 'Anonymous';

// 1. إضافة التعليق الجديد إلى قاعدة البيانات
$sql = "INSERT INTO comments (post_id, username, text) VALUES (?, ?, ?)";
$stmt = $pdo->prepare($sql);
$stmt->execute([$postId, $username, $text]);

$commentId = $pdo->lastInsertId();

// ----- بداية كود الإشعارات الجديد -----

try {
    // 2. البحث عن صاحب المنشور الأصلي للحصول على الـ fcm_token الخاص به
    $stmt_author = $pdo->prepare("
        SELECT u.fcm_token 
        FROM posts p
        JOIN app_users u ON p.app_user_id = u.id
        WHERE p.id = ? AND u.fcm_token IS NOT NULL
    ");
    $stmt_author->execute([$postId]);
    $author = $stmt_author->fetch();

    // 3. إذا وجدنا الـ token، قم بإرسال الإشعار
    if ($author && !empty($author['fcm_token'])) {
        $fcm_token = $author['fcm_token'];
        $title = 'New Comment on Your Post';
        $body = "{$username} commented on your post: \"{$text}\"";

        // استدعاء دالة إرسال الإشعار
        send_fcm_notification($fcm_token, $title, $body);
    }
} catch (Exception $e) {
    // تجاهل أي خطأ في الإشعار
}

// ----- نهاية كود الإشعارات الجديد -----

json_out(['ok' => true, 'comment_id' => $commentId]);