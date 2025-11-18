<?php
require_once __DIR__ . '/_bootstrap.php';

$data = pull_data();
if (empty($data)) {
    json_out(['error' => 'No data received'], 400);
}

$required = ['type', 'locationDesc', 'description', 'urgency'];
foreach ($required as $field) {
    if (empty($data[$field])) {
        json_out(['error' => "$field is required"], 400);
    }
}

$isNearPeople = filter_var($data['isNearPeople'] ?? false, FILTER_VALIDATE_BOOLEAN) ? 1 : 0;
$isNearSchool = filter_var($data['isNearSchool'] ?? false, FILTER_VALIDATE_BOOLEAN) ? 1 : 0;
$isVisible = filter_var($data['isVisible'] ?? false, FILTER_VALIDATE_BOOLEAN) ? 1 : 0;
$isMultipleDevices = filter_var($data['isMultipleDevices'] ?? false, FILTER_VALIDATE_BOOLEAN) ? 1 : 0;
$hasSuspiciousComponents = filter_var($data['hasSuspiciousComponents'] ?? false, FILTER_VALIDATE_BOOLEAN) ? 1 : 0;

$appUserId = isset($data['app_user_id']) ? (int)$data['app_user_id'] : null;
$sql = "INSERT INTO reports (
            type, location_desc, lat, lng, description, urgency,
            is_near_people, is_near_school, is_visible, is_multiple_devices, has_suspicious_components,
            app_user_id 
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"; 

$stmt = $pdo->prepare($sql);
$stmt->execute([
    $data['type'],
    $data['locationDesc'],
    !empty($data['lat']) ? $data['lat'] : null,
    !empty($data['lng']) ? $data['lng'] : null,
    $data['description'],
    $data['urgency'],
    $isNearPeople,
    $isNearSchool,
    $isVisible,
    $isMultipleDevices,
    $hasSuspiciousComponents,
    $appUserId 
]);

$reportId = $pdo->lastInsertId();

json_out(['ok' => true, 'report_id' => $reportId]);