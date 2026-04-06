<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
include 'condb.php';

$id = isset($_POST['category_id']) ? $_POST['category_id'] : "";

if ($id == "") {
    echo json_encode(["status" => "error", "message" => "ไม่พบรหัสที่ต้องการลบ"]);
    exit;
}

try {
    // 🔥 1. เช็คก่อนว่ามี "เมนูอาหาร" ในหมวดหมู่นี้ไหม
    $check_sql = "SELECT COUNT(*) FROM menus WHERE category_id = ?";
    $check_stmt = $conn->prepare($check_sql);
    $check_stmt->execute([$id]);
    $count = $check_stmt->fetchColumn();

    if ($count > 0) {
        // ถ้ามีเมนูค้างอยู่ ห้ามลบ! ส่งข้อความไปเตือนแอดมิน
        echo json_encode(["status" => "error", "message" => "ลบไม่ได้! กรุณาลบหรือย้ายเมนูอาหาร ($count เมนู) ในหมวดหมู่นี้ก่อน"]);
        exit;
    }

    // 🔥 2. ถ้าไม่มีเมนูค้างอยู่ ลบได้เลย!
    $sql = "DELETE FROM categories WHERE category_id = ?";
    $stmt = $conn->prepare($sql);
    $stmt->execute([$id]);

    echo json_encode(["status" => "success"]);

} catch (PDOException $e) {
    echo json_encode(["status" => "error", "message" => "เกิดข้อผิดพลาด: " . $e->getMessage()]);
}
?>