<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
include 'condb.php';

$menu_id = $_GET['menu_id'];

// 1. ดึงหัวข้อหลัก (เช่น เพิ่มท็อปปิ้ง, เลือกซอส)
$sql = "SELECT o.option_id, o.option_name 
        FROM options o 
        JOIN menu_options mo ON o.option_id = mo.option_id 
        WHERE mo.menu_id = ?";
$stmt = $conn->prepare($sql);
$stmt->execute([$menu_id]);
$options = $stmt->fetchAll(PDO::FETCH_ASSOC);

$result = [];
foreach ($options as $opt) {
    // 2. ดึงรายการย่อยของหัวข้อนั้นๆ (เช่น ชีส, เบคอน, ซอสพริก)
    $sqlV = "SELECT value_id, value_name, extra_price FROM option_values WHERE option_id = ?";
    $stmtV = $conn->prepare($sqlV);
    $stmtV->execute([$opt['option_id']]);
    $opt['values'] = $stmtV->fetchAll(PDO::FETCH_ASSOC);
    
    $result[] = $opt;
}

echo json_encode($result);
?>