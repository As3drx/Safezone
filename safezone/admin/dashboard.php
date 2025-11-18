<?php
// We only need to require the db file here.
require_once __DIR__.'/../inc/db.php';

// We removed session_start() from this file, because the header includes lang.php which already handles it.
// This will fix the PHP Notice at the top of the page.

// Include the new header file which contains the sidebar and top navigation.
require_once __DIR__.'/includes/header.php';

// This part of the code for fetching reports from the database remains the same.
$status = $_GET['status'] ?? '';
$params = [];
$sql = "SELECT * FROM reports";
$allowed_statuses = ['new', 'verified', 'in_progress', 'cleared', 'false_report'];
if (in_array($status, $allowed_statuses)) {
    $sql .= " WHERE status = ?";
    $params[] = $status;
}
$sql .= " ORDER BY created_at DESC";

try {
    $stmt = $pdo->prepare($sql);
    $stmt->execute($params);
    $reports = $stmt->fetchAll();
} catch (PDOException $e) {
    die("Error fetching reports: " . $e->getMessage());
}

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
?>

<div class="stats-grid">
    <div class="stat-card" style="border-left-color: rgba(229, 62, 62, 0.3);">
        <div class="stat-card-content">
            <div class="stat-card-text">
                <p>Total Reports</p>
                <p style="color: var(--primary);"><?= count($reports) ?></p>
            </div>
            <div class="stat-card-icon" style="background-color: rgba(229, 62, 62, 0.1);"><i data-lucide="shield-alert" style="color: var(--primary);"></i></div>
        </div>
    </div>
    <div class="stat-card" style="border-left-color: rgba(239, 68, 68, 0.5);">
        <div class="stat-card-content">
            <div class="stat-card-text">
                <p>New Reports</p>
                <p style="color: #ef4444;"><?= count(array_filter($reports, fn($r) => $r['status'] == 'new')) ?></p>
            </div>
            <div class="stat-card-icon" style="background-color: #fee2e2;"><i data-lucide="alert-circle" style="color: #ef4444;"></i></div>
        </div>
    </div>
    <div class="stat-card" style="border-left-color: rgba(249, 115, 22, 0.5);">
         <div class="stat-card-content">
            <div class="stat-card-text">
                <p>In Progress</p>
                <p style="color: #f97316;"><?= count(array_filter($reports, fn($r) => $r['status'] == 'in_progress')) ?></p>
            </div>
            <div class="stat-card-icon" style="background-color: #ffedd5;"><i data-lucide="settings" style="color: #f97316;"></i></div>
        </div>
    </div>
    <div class="stat-card" style="border-left-color: rgba(34, 197, 94, 0.5);">
        <div class="stat-card-content">
            <div class="stat-card-text">
                <p>Resolved</p>
                <p style="color: #22c55e;"><?= count(array_filter($reports, fn($r) => $r['status'] == 'cleared')) ?></p>
            </div>
            <div class="stat-card-icon" style="background-color: #dcfce7;"><i data-lucide="check-circle" style="color: #22c55e;"></i></div>
        </div>
    </div>
</div>

<div class="card">
    <div class="form-group">
        <label for="status-filter">Filter by Status:</label>
        <form method="GET" style="margin: 0;">
            <select name="status" id="status-filter" class="form-control" onchange="this.form.submit()">
                <option value="">All Statuses</option>
                <?php foreach ($allowed_statuses as $s): ?>
                    <option value="<?= $s ?>" <?= $status == $s ? 'selected' : '' ?>><?= t('status_' . $s) ?></option>
                <?php endforeach; ?>
            </select>
        </form>
    </div>
</div>

<div class="card">
    <div class="card-header">
        <h3 class="card-title">Reports List</h3>
    </div>
    <div class="card-content">
        <div class="table-container">
            <table class="table">
                <thead>
                    <tr>
                        <th>#</th>
                        <th>Type</th>
                        <th>Urgency</th>
                        <th>Location</th>
                        <th>Status</th>
                        <th>Date</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <?php if (empty($reports)): ?>
                        <tr>
                            <td colspan="7" style="text-align: center;">No reports found.</td>
                        </tr>
                    <?php else: ?>
                        <?php foreach ($reports as $index => $r): ?>
                        <tr>
                            <td><?= $index + 1 ?></td>
                            <td><?= t('threat_' . $r['type']) ?></td>
                            <td><span class="badge" style="<?= getUrgencyColor($r['urgency']) ?>"><?= t('urgency_' . $r['urgency']) ?></span></td>
                            <td><?= htmlspecialchars($r['location_desc']) ?></td>
                            <td><span class="badge" style="<?= getStatusColor($r['status']) ?>"><?= t('status_' . $r['status']) ?></span></td>
                            <td><?= date('Y/m/d', strtotime($r['created_at'])) ?></td>
                            <td>
                                <div style="display: flex; gap: 0.5rem;">
                                    <a href="report.php?id=<?= $r['id'] ?>" class="btn btn-outline" style="padding: 0.5rem;"><i data-lucide="eye"></i></a>
                                    <form action="actions/delete_report.php" method="POST" onsubmit="return confirm('Are you sure?')">
                                        <input type="hidden" name="id" value="<?= $r['id'] ?>">
                                        <button type="submit" class="btn btn-destructive" style="padding: 0.5rem;"><i data-lucide="trash-2"></i></button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                        <?php endforeach; ?>
                    <?php endif; ?>
                </tbody>
            </table>
        </div>
    </div>
</div>


<?php
require_once __DIR__.'/includes/footer.php';
?>

<script>
  lucide.createIcons();
</script>