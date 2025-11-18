<?php
require_once __DIR__.'/_bootstrap.php';

$rows = $pdo->query("SELECT * FROM reports ORDER BY created_at DESC")->fetchAll();
if (!$rows) json_out([]);

$ids = array_column($rows, 'id');
$photosMap = [];
if ($ids) {
  $in = implode(',', array_fill(0, count($ids), '?'));
  $ph = $pdo->prepare("SELECT report_id, url FROM report_photos WHERE report_id IN ($in)");
  $ph->execute($ids);
  foreach ($ph as $p) {
    $photosMap[$p['report_id']][] = $p['url'];
  }
}

$out = [];
foreach ($rows as $r) {
  $r['photos'] = $photosMap[$r['id']] ?? [];
  $out[] = $r;
}
json_out($out);