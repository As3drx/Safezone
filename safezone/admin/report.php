<?php
// We only require the db file here. The header will handle the rest.
require_once __DIR__.'/../inc/db.php';

// First, we include the header. This file will start the session via lang.php.
require_once __DIR__.'/includes/header.php';

// NOW that the session has been started by the header, we can safely check if the user is logged in.
if (!isset($_SESSION['user_id'])) {
    // If not logged in, redirect to login page. This was the cause of your problem.
    header("Location: login.php");
    exit;
}

// The rest of the page logic continues from here...
$id = (int)($_GET['id'] ?? 0);
if ($id <= 0) { echo "<p>Invalid Report ID.</p>"; require_once __DIR__.'/includes/footer.php'; exit; }

$sql = "SELECT r.*, u.first_name, u.last_name, u.phone_number 
        FROM reports AS r LEFT JOIN app_users AS u ON r.app_user_id = u.id 
        WHERE r.id = ?";
$stmt = $pdo->prepare($sql);
$stmt->execute([$id]);
$report = $stmt->fetch();

if (!$report) { echo "<p>Report not found.</p>"; require_once __DIR__.'/includes/footer.php'; exit; }

$stmt_photos = $pdo->prepare("SELECT url FROM report_photos WHERE report_id = ?");
$stmt_photos->execute([$id]);
$photos = $stmt_photos->fetchAll();

// This query will now work because the table exists.
$stmt_notes = $pdo->prepare("SELECT rn.*, a.username as admin_username FROM report_notes rn JOIN admins a ON rn.admin_id = a.id WHERE report_id = ? ORDER BY created_at DESC");
$stmt_notes->execute([$id]);
$notes = $stmt_notes->fetchAll();

$allowed_statuses = ['new', 'verified', 'in_progress', 'cleared', 'false_report'];

function getUrgencyColor($urgency) {
    switch ($urgency) {
        case 'critical': return 'background-color: #fee2e2; color: #991b1b; border-color: #fecaca;';
        case 'high': return 'background-color: #ffedd5; color: #9a3412; border-color: #fed7aa;';
        case 'medium': return 'background-color: #fef3c7; color: #92400e; border-color: #fde68a;';
        case 'low': return 'background-color: #dcfce7; color: #166534; border-color: #bbf7d0;';
        default: return 'background-color: #f3f4f6; color: #374151; border-color: #e5e7eb;';
    }
}
function getStatusColor($status) {
    switch ($status) {
        case 'new': return 'background-color: #dbeafe; color: #1e40af; border-color: #bfdbfe;';
        case 'in_progress': return 'background-color: #fef3c7; color: #92400e; border-color: #fde68a;';
        case 'cleared': return 'background-color: #dcfce7; color: #166534; border-color: #bbf7d0;';
        case 'verified': return 'background-color: #ffedd5; color: #9a3412; border-color: #fed7aa;';
        case 'false_report': return 'background-color: #f3f4f6; color: #374151; border-color: #e5e7eb;';
        default: return 'background-color: #f3f4f6; color: #374151; border-color: #e5e7eb;';
    }
}
function getYesNoBadge($value) {
    $style = $value ? 'background-color: #fee2e2; color: #991b1b;' : 'background-color: #f3f4f6; color: #374151;';
    $text = $value ? t('yes') : t('no');
    return "<span class='badge' style='{$style}'>{$text}</span>";
}
?>

<a href="dashboard.php" class="btn btn-outline" style="margin-bottom: 1.5rem; width: auto;">
    <i data-lucide="arrow-left" class="icon"></i> <?= t('back_to_dashboard') ?>
</a>

<div class="details-grid">
    <div class="details-section">
        <div class="card">
            <div class="card-header"><h3 class="card-title"><?= t('main_details') ?></h3></div>
            <div class="card-content">
                <div class="detail-row"><label>Type:</label><p><?= t('threat_' . $report['type']) ?></p></div>
                <div class="detail-row"><label>Urgency:</label><p><span class="badge" style="<?= getUrgencyColor($report['urgency']) ?>"><?= t('urgency_' . $report['urgency']) ?></span></p></div>
                <div class="detail-row"><label>Status:</label><p><span class="badge" style="<?= getStatusColor($report['status']) ?>"><?= t('status_' . $report['status']) ?></span></p></div>
                <div class="detail-row"><label>Location:</label><p><?= htmlspecialchars($report['location_desc']) ?></p></div>
                <div class="detail-row"><label>Coordinates:</label><?php if (!empty($report['lat']) && !empty($report['lng'])): ?><p><a href="http://googleusercontent.com/maps/google.com/3<?= $report['lat'] ?>,<?= $report['lng'] ?>" target="_blank"><?= htmlspecialchars($report['lat']) ?>, <?= htmlspecialchars($report['lng']) ?></a></p><?php else: ?><p>N/A</p><?php endif; ?></div>
                <div class="detail-row"><label>Description:</label><p><?= nl2br(htmlspecialchars($report['description'])) ?></p></div>
            </div>
        </div>
        <div class="card">
            <div class="card-header"><h3 class="card-title"><?= t('reporter_info') ?></h3></div>
            <div class="card-content"><?php if (!empty($report['app_user_id'])): ?><div class="detail-row"><label>Full Name:</label><p><?= htmlspecialchars($report['first_name'] . ' ' . $report['last_name']) ?></p></div><div class="detail-row"><label>Phone Number:</label><p><?= htmlspecialchars($report['phone_number']) ?></p></div><?php else: ?><p><?= t('reporter_info_not_available') ?></p><?php endif; ?></div>
                <div class="detail-row">
    <label>Report Time:</label>
    <p><?= date('Y-m-d h:i A', strtotime($report['created_at'])) ?></p>
</div>
        </div>
         <div class="card">
            <div class="card-header"><h3 class="card-title">Notes</h3></div>
            <div class="card-content"><?php if (empty($notes)): ?><p>No notes for this report.</p><?php else: ?><?php foreach($notes as $note): ?><div class="detail-item"><p><?= htmlspecialchars($note['note_text']) ?><br><small>by <?= htmlspecialchars($note['admin_username']) ?> on <?= date('Y-m-d H:i', strtotime($note['created_at'])) ?></small></p></div><?php endforeach; ?><?php endif; ?></div>
        </div>
    </div>
    <div class="details-section">
        <div class="card">
            <div class="card-header"><h3 class="card-title"><?= t('risk_factors') ?></h3></div>
            <div class="card-content"><div class="detail-item"><label><?= t('near_people') ?></label><?= getYesNoBadge($report['is_near_people']) ?></div><div class="detail-item"><label><?= t('near_school') ?></label><?= getYesNoBadge($report['is_near_school']) ?></div><div class="detail-item"><label><?= t('is_visible') ?></label><?= getYesNoBadge($report['is_visible']) ?></div><div class="detail-item"><label><?= t('multiple_devices') ?></label><?= getYesNoBadge($report['is_multiple_devices']) ?></div><div class="detail-item"><label><?= t('suspicious_components') ?></label><?= getYesNoBadge($report['has_suspicious_components']) ?></div></div>
        </div>
        <div class="card">
            <div class="card-header"><h3 class="card-title"><?= t('photos') ?></h3></div>
            <div class="card-content"><?php if (empty($photos)): ?><div class="no-photos"><i data-lucide="image-off" style="width: 48px; height: 48px; margin: 0 auto 0.5rem;"></i><p><?= t('no_photos') ?></p></div><?php else: ?><div class="photo-gallery"><?php foreach ($photos as $photo): ?><a href="<?= htmlspecialchars($photo['url']) ?>" target="_blank"><img src="<?= htmlspecialchars($photo['url']) ?>" alt="Report Photo"></a><?php endforeach; ?></div><?php endif; ?></div>
        </div>
        <div class="card">
            <div class="card-header"><h3 class="card-title">Actions</h3></div>
            <div class="card-content actions-card">
                <button type="button" class="btn btn-outline" onclick="openModal('statusModal')">Change Status</button>
                <button type="button" class="btn btn-outline" onclick="openModal('noteModal')">Add Note</button>
                <button type="button" class="btn btn-destructive" onclick="openModal('deleteModal')"><i data-lucide="trash-2" class="icon"></i> Delete Report</button>
            </div>
        </div>
    </div>
</div>

<div id="deleteModal" class="modal-overlay" onclick="closeModal('deleteModal')"><div class="modal-content" onclick="event.stopPropagation();"><div class="modal-header"><h3><?= t('confirm_delete_title') ?></h3><button class="btn-ghost" onclick="closeModal('deleteModal')"><i data-lucide="x"></i></button></div><div class="modal-body"><p><?= t('confirm_delete_message') ?></p></div><div class="modal-footer"><button type="button" class="btn btn-outline" onclick="closeModal('deleteModal')"><?= t('cancel_btn') ?></button><form action="actions/delete_report.php" method="POST" style="margin:0;"><input type="hidden" name="id" value="<?= $report['id'] ?>"><button type="submit" class="btn btn-destructive"><?= t('delete_btn') ?></button></form></div></div></div>
<div id="statusModal" class="modal-overlay" onclick="closeModal('statusModal')"><div class="modal-content" onclick="event.stopPropagation();"><form action="actions/update_status.php" method="POST"><input type="hidden" name="id" value="<?= $report['id'] ?>"><div class="modal-header"><h3>Change Report Status</h3><button type="button" class="btn-ghost" onclick="closeModal('statusModal')"><i data-lucide="x"></i></button></div><div class="modal-body"><label for="status-select">New Status:</label><select name="status" id="status-select" class="form-control" style="width: 100%; margin-top: 0.5rem;"><?php foreach ($allowed_statuses as $s): ?><option value="<?= $s ?>" <?= $report['status'] == $s ? 'selected' : '' ?>><?= t('status_' . $s) ?></option><?php endforeach; ?></select></div><div class="modal-footer"><button type="button" class="btn btn-outline" onclick="closeModal('statusModal')">Cancel</button><button type="submit" class="btn btn-primary">Update Status</button></div></form></div></div>
<div id="noteModal" class="modal-overlay" onclick="closeModal('noteModal')"><div class="modal-content" onclick="event.stopPropagation();"><form action="actions/add_note.php" method="POST"><input type="hidden" name="report_id" value="<?= $report['id'] ?>"><div class="modal-header"><h3>Add a Note</h3><button type="button" class="btn-ghost" onclick="closeModal('noteModal')"><i data-lucide="x"></i></button></div><div class="modal-body"><label for="note_text">Note:</label><textarea name="note_text" id="note_text" required></textarea></div><div class="modal-footer"><button type="button" class="btn btn-outline" onclick="closeModal('noteModal')">Cancel</button><button type="submit" class="btn btn-primary">Save Note</button></div></form></div></div>

<?php require_once __DIR__.'/includes/footer.php'; ?>
<script>
  lucide.createIcons();
  function openModal(modalId) { document.getElementById(modalId).style.display = 'flex'; }
  function closeModal(modalId) { document.getElementById(modalId).style.display = 'none'; }
</script>