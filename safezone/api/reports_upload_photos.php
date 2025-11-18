<?php
require_once __DIR__.'/_bootstrap.php';

$reportId = isset($_POST['report_id']) ? (int)$_POST['report_id'] : 0;
if (!$reportId) json_out(['error'=>'report_id required'], 400);

$uploadDir = __DIR__.'/../uploads';
if (!is_dir($uploadDir)) mkdir($uploadDir, 0777, true);

$files = $_FILES['photos'] ?? null;
if (!$files) json_out(['error'=>'no files'], 400);

$urls = [];
for ($i=0; $i<count($files['name']); $i++) {
  if ($files['error'][$i] !== UPLOAD_ERR_OK) continue;

  $ext = strtolower(pathinfo($files['name'][$i], PATHINFO_EXTENSION) ?: 'jpg');
  $name = uniqid('img_').'.'.$ext;
  $tmp  = $files['tmp_name'][$i];
  $dest = $uploadDir.'/'.$name;

  if (move_uploaded_file($tmp, $dest)) {
    $url = base_url().'/uploads/'.$name;
    $pdo->prepare("INSERT INTO report_photos (report_id, url) VALUES (?,?)")->execute([$reportId, $url]);
    $urls[] = $url;
  }
}
json_out(['ok'=>true, 'urls'=>$urls]);