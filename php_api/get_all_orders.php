<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
include 'condb.php';

try {
    // ✅ เพิ่ม payments.method และ payments.slip_image เข้ามาใน SELECT
    // ✅ เพิ่ม LEFT JOIN payments เพื่อเชื่อมโยงข้อมูลการชำระเงินของออเดอร์นั้นๆ
    $sql = "SELECT orders.*, customers.name, payments.method, payments.slip_image 
        FROM orders 
        INNER JOIN customers ON orders.customer_id = customers.customer_id 
        LEFT JOIN payments ON orders.order_id = payments.order_id
        ORDER BY orders.order_id DESC";
            
    $stmt = $conn->prepare($sql);
    $stmt->execute();
    $orders = $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode($orders);
} catch (PDOException $e) {
    echo json_encode(["status" => "error", "message" => $e->getMessage()]);
}
?>