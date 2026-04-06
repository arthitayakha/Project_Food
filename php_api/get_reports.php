<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
include 'condb.php';

$type = isset($_GET['type']) ? $_GET['type'] : '';

try {
    $sql = ""; 

    if ($type == 'order_summary') {

        $sql = "SELECT DATE(order_date) as order_date, COUNT(*) as qty, SUM(total_price) as total 
                FROM orders 
                WHERE status = 'success'
                GROUP BY DATE(order_date)
                ORDER BY order_date DESC";

    } else if ($type == 'top_seller') {

        $sql = "SELECT menus.menu_name, SUM(order_details.quantity) as total_qty 
                FROM order_details 
                JOIN menus ON order_details.menu_id = menus.menu_id 
                GROUP BY menus.menu_id 
                ORDER BY total_qty DESC 
                LIMIT 5";

    } else if ($type == 'user_behavior') {
        // 3. รายงานพฤติกรรมลูกค้า (เฉพาะ Role เป็น user)
        $sql = "SELECT customers.name, menus.menu_name, COUNT(order_details.menu_id) as buy_count 
                FROM orders 
                JOIN customers ON orders.customer_id = customers.customer_id 
                JOIN order_details ON orders.order_id = order_details.order_id 
                JOIN menus ON order_details.menu_id = menus.menu_id 
                WHERE customers.role = 'user' 
                GROUP BY customers.customer_id, menus.menu_id 
                ORDER BY buy_count DESC";
    }
    if ($sql != "") {
        $stmt = $conn->query($sql);
        $result = $stmt->fetchAll(PDO::FETCH_ASSOC);
        echo json_encode($result);
    } else {
        echo json_encode(["status" => "error", "message" => "Invalid report type"]);
    }

} catch (PDOException $e) {
    echo json_encode(["status" => "error", "message" => $e->getMessage()]);
}
?>