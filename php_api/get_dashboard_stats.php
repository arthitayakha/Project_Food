<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
include 'condb.php'; // ดึงไฟล์เชื่อมต่อฐานข้อมูลมาใช้

try {
    // 1. นับจำนวนลูกค้าทั้งหมด (เฉพาะคนที่เป็น user)
    $stmt = $conn->query("SELECT COUNT(*) as count FROM customers WHERE role = 'user'");
    $customers = $stmt->fetch(PDO::FETCH_ASSOC)['count'];

    // 2. นับจำนวนเมนูอาหารทั้งหมดในร้าน
    $stmt = $conn->query("SELECT COUNT(*) as count FROM menus");
    $menus = $stmt->fetch(PDO::FETCH_ASSOC)['count'];

    // 3. ยอดขายรวมทั้งหมด (นับเฉพาะออเดอร์ที่สถานะเป็น 'success' เท่านั้น)
    $stmt = $conn->query("SELECT SUM(total_price) as sum FROM orders WHERE status = 'success'");
    $total_sales = $stmt->fetch(PDO::FETCH_ASSOC)['sum'] ?? 0;

    // 4. จำนวนออเดอร์ทั้งหมดที่เคยสั่งเข้ามา
    $stmt = $conn->query("SELECT COUNT(*) as count FROM orders");
    $total_orders = $stmt->fetch(PDO::FETCH_ASSOC)['count'];

    // 5. นับแยกสถานะออเดอร์ทั้ง 5 สถานะ (ตามที่มึงแก้ใหม่)
    $status_counts = ["pending" => 0, "preparing" => 0, "shipping" => 0, "success" => 0, "canceled" => 0];
    $stmt = $conn->query("SELECT status, COUNT(*) as count FROM orders GROUP BY status");
    $results = $stmt->fetchAll(PDO::FETCH_ASSOC);
    foreach ($results as $row) {
        $status_counts[$row['status']] = (int)$row['count'];
    }

    // 6. 🔥 ดึงยอดขาย 7 วันย้อนหลัง (เอาไปวาดกราฟเส้นของจริง)
    $weekly_sales = [];
    for ($i = 6; $i >= 0; $i--) {
        $date = date('Y-m-d', strtotime("-$i days")); // หาวันที่ย้อนหลัง
        // รวมยอดขายของวันนั้นๆ (เฉพาะที่ success)
        $stmt_week = $conn->prepare("SELECT SUM(total_price) as sum FROM orders WHERE DATE(order_date) = ? AND status = 'success'");
        $stmt_week->execute([$date]);
        $sum = $stmt_week->fetch(PDO::FETCH_ASSOC)['sum'] ?? 0;
        
        $weekly_sales[] = [
            "day" => date('D', strtotime($date)), // แปลงวันที่เป็นตัวย่อวัน (Mon, Tue, Wed...)
            "total" => (float)$sum // ยอดรวมของวันนั้น
        ];
    }

    // 7. แพ็กข้อมูลทั้งหมดส่งกลับไปให้หน้า AdminPage (Flutter) เป็น JSON
    echo json_encode([
        "customers" => $customers,
        "menus" => $menus,
        "total_sales" => (float)$total_sales,
        "total_orders" => $total_orders,
        "status_counts" => $status_counts,
        "weekly_sales" => $weekly_sales
    ]);

} catch (PDOException $e) {
    // ถ้าพัง ให้ส่ง Error แจ้งเตือนกลับไป
    echo json_encode(["status" => "error", "message" => $e->getMessage()]);
}
?>