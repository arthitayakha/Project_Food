<?php
include 'condb.php';

// รับค่าจาก Flutter
$customer_id = $_POST['customer_id'];
$address_id = $_POST['address_id']; 
$total_price = $_POST['total_price'];
$status = $_POST['status'] ?? 'Pending'; 
$payment_method = $_POST['payment_method'] ?? 'เก็บเงินปลายทาง'; // ✅ รับค่าวิธีชำระเงิน
$items = json_decode($_POST['items'], true); 

$slip_name = "";

// จัดการอัปโหลดไฟล์สลิป (ถ้ามี)
if (isset($_FILES['slip_image'])) {
    $ext = pathinfo($_FILES['slip_image']['name'], PATHINFO_EXTENSION);
    $slip_name = "slip_" . time() . "_" . uniqid() . "." . $ext;
    $upload_path = "images/" . $slip_name;
    
    if (!move_uploaded_file($_FILES['slip_image']['tmp_name'], $upload_path)) {
        $slip_name = ""; 
    }
}

try {
    $conn->beginTransaction();

    $addr_id_val = empty($address_id) ? null : $address_id;

    // 1. บันทึกลงตาราง orders
    $stmt = $conn->prepare("INSERT INTO orders (customer_id, address_id, total_price, status) VALUES (?, ?, ?, ?)");
    $stmt->execute([$customer_id, $addr_id_val, $total_price, $status]);
    $order_id = $conn->lastInsertId();

    // 2. บันทึกลงตาราง order_details และ order_detail_options
    foreach ($items as $item) {
        $qty = isset($item['quantity']) ? $item['quantity'] : (isset($item['qty']) ? $item['qty'] : 1);
        
        $stmt_item = $conn->prepare("INSERT INTO order_details (order_id, menu_id, quantity, price) VALUES (?, ?, ?, ?)");
        $stmt_item->execute([$order_id, $item['menu_id'], $qty, $item['price']]);
        
        $order_detail_id = $conn->lastInsertId();

        // บันทึกท็อปปิ้ง (ถ้ามี)
        if (isset($item['selected_options']) && is_array($item['selected_options'])) {
            foreach ($item['selected_options'] as $option) {
                if (isset($option['value_id'])) {
                    $stmt_opt = $conn->prepare("INSERT INTO order_detail_options (order_detail_id, value_id) VALUES (?, ?)");
                    $stmt_opt->execute([$order_detail_id, $option['value_id']]);
                }
            }
        }
    }

    // 3. บันทึกลงตาราง payments
    $p_status = ($payment_method == "พร้อมเพย์") ? "รอตรวจสอบ" : "ชำระเงินปลายทาง";
    $stmt_payment = $conn->prepare("INSERT INTO payments (order_id, method, status, slip_image) VALUES (?, ?, ?, ?)");
    $stmt_payment->execute([$order_id, $payment_method, $p_status, $slip_name]);

    $conn->commit();
    echo json_encode(["status" => "success", "order_id" => $order_id]);
} catch (Exception $e) {
    $conn->rollBack(); 
    echo json_encode(["status" => "error", "message" => $e->getMessage()]);
}
?>