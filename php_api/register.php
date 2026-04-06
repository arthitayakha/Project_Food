<?php
include 'condb.php';

$name     = $_POST['name']     ?? '';
$phone    = $_POST['phone']    ?? ''; 
$username = $_POST['username'] ?? '';
$password = $_POST['password'] ?? '';

// เช็คว่ากรอกข้อมูลครบไหม
if (empty($name) || empty($phone) || empty($username) || empty($password)) {
    echo json_encode(["status" => "error", "message" => "กรุณากรอกข้อมูลให้ครบทุกช่อง"]);
    exit;
}

try {
    $checkUser = $conn->prepare("SELECT customer_id FROM customers WHERE username = ?");
    $checkUser->execute([$username]);

    if ($checkUser->rowCount() > 0) {
        echo json_encode(["status" => "error", "message" => "ชื่อผู้ใช้นี้ถูกใช้งานแล้ว"]);
    } else {
        $stmt = $conn->prepare("INSERT INTO customers (name, phone, username, password, role) VALUES (?, ?, ?, ?, 'user')");
        $result = $stmt->execute([$name, $phone, $username, $password]);

        if ($result) {
            echo json_encode(["status" => "success", "message" => "สมัครสมาชิกสำเร็จ"]);
        } else {
            echo json_encode(["status" => "error", "message" => "ไม่สามารถบันทึกข้อมูลได้"]);
        }
    }
} catch (PDOException $e) {
    echo json_encode(["status" => "error", "message" => "Database Error: " . $e->getMessage()]);
}
?>