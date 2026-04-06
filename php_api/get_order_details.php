<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
include 'condb.php';

// รับ order_id จาก Flutter
$order_id = isset($_GET['order_id']) ? $_GET['order_id'] : "";

if ($order_id == "") {
    echo json_encode(["status" => "error", "message" => "ไม่ได้ส่ง order_id มาสัส"]);
    exit;
}

try {
    // JOIN ตารางเพื่อเอาชื่อเมนูมาโชว์ (สำคัญมาก)
    $sql = "SELECT od.quantity, od.price, m.menu_name 
            FROM order_details od
            JOIN menus m ON od.menu_id = m.menu_id
            WHERE od.order_id = ?";
            
    $stmt = $conn->prepare($sql);
    $stmt->execute([$order_id]);
    $result = $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode($result);

} catch (PDOException $e) {
    echo json_encode(["status" => "error", "message" => $e->getMessage()]);
}
?>