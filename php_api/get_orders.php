<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
include 'condb.php';

$status = $_GET['status'] ?? '';
$cust_id = $_GET['customer_id'] ?? '';

if (empty($status) || empty($cust_id)) {
    echo json_encode([]);
    exit;
}

try {
    // 1. ดึงออเดอร์ + Join ที่อยู่และวิธีจ่ายเงิน
    $sql = "SELECT o.*, 
                   a.address AS address_detail, 
                   p.method AS payment_method
            FROM orders o
            LEFT JOIN addresses a ON o.address_id = a.address_id
            LEFT JOIN payments p ON o.order_id = p.order_id
            WHERE o.customer_id = ? AND o.status = ? 
            ORDER BY o.order_id DESC";
            
    $stmt = $conn->prepare($sql);
    $stmt->execute([$cust_id, $status]);
    $orders = $stmt->fetchAll(PDO::FETCH_ASSOC);

    $result = [];
    foreach ($orders as $order) {
        $order_id = $order['order_id'];
        
        // 2. ดึงรายการอาหาร
        $sqlD = "SELECT od.*, m.menu_name, m.image 
                 FROM order_details od 
                 JOIN menus m ON od.menu_id = m.menu_id 
                 WHERE od.order_id = ?";
        $stmtD = $conn->prepare($sqlD);
        $stmtD->execute([$order_id]);
        $items = $stmtD->fetchAll(PDO::FETCH_ASSOC);
        
        // 3. ดึงท็อปปิ้งของแต่ละรายการ
        foreach ($items as &$item) {
            $detail_id = $item['order_detail_id'];
            
            $sqlTop = "SELECT ov.value_name
                       FROM order_detail_options odo
                       JOIN option_values ov ON odo.value_id = ov.value_id
                       WHERE odo.order_detail_id = ?";
            $stmtTop = $conn->prepare($sqlTop);
            $stmtTop->execute([$detail_id]);
            $toppingsArr = $stmtTop->fetchAll(PDO::FETCH_COLUMN);
            
            $item['toppings'] = implode(", ", $toppingsArr);
        }
        
        $order['items'] = $items;
        $order['address'] = $order['address_detail'] ?? '';
        $order['payment_method'] = $order['payment_method'] ?? 'ไม่ระบุ';
        
        $result[] = $order;
    }

    echo json_encode($result);
} catch (PDOException $e) {
    echo json_encode(["status" => "error", "message" => $e->getMessage()]);
}
?>