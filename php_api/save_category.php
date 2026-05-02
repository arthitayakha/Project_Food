<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
include 'condb.php';

$id = isset($_POST['category_id']) ? $_POST['category_id'] : "";
$name = isset($_POST['category_name']) ? $_POST['category_name'] : "";
$image = "default.png"; 

if ($name == "") {
    echo json_encode(["status" => "error", "message" => "กรุณากรอกชื่อหมวดหมู่"]);
    exit;
}

// ✅ ส่วนที่เพิ่มเข้ามา: จัดการรับไฟล์รูปภาพที่แอปส่งมา
$hasNewImage = false;
if (isset($_FILES['image']) && $_FILES['image']['error'] === UPLOAD_ERR_OK) {
    // ตั้งชื่อไฟล์ใหม่โดยเอาเวลามานำหน้า จะได้ชื่อไม่ซ้ำกัน
    $image = time() . "_" . basename($_FILES['image']['name']);
    $targetFilePath = "images/" . $image;
    
    // ย้ายไฟล์ไปที่โฟลเดอร์ images
    move_uploaded_file($_FILES['image']['tmp_name'], $targetFilePath);
    $hasNewImage = true;
}

try {
    if ($id == "") {
        // กรณีเพิ่มข้อมูลใหม่ (จะใช้ default.png หรือรูปที่อัปโหลดก็ส่งไปพร้อมกันเลย)
        $sql = "INSERT INTO categories (category_name, image) VALUES (?, ?)";
        $stmt = $conn->prepare($sql);
        $stmt->execute([$name, $image]);
    } else {
        // กรณีแก้ไขข้อมูล
        if ($hasNewImage) {
            // ถ้ามีการเลือกรูปใหม่มาด้วย ให้อัปเดตทั้งชื่อและรูป
            $sql = "UPDATE categories SET category_name = ?, image = ? WHERE category_id = ?";
            $stmt = $conn->prepare($sql);
            $stmt->execute([$name, $image, $id]);
        } else {
            // ถ้าไม่ได้เลือกรูปใหม่ อัปเดตแค่ชื่ออย่างเดียว (ตามโค้ดเดิมของคุณ)
            $sql = "UPDATE categories SET category_name = ? WHERE category_id = ?";
            $stmt = $conn->prepare($sql);
            $stmt->execute([$name, $id]);
        }
    }
    
    echo json_encode(["status" => "success"]);

} catch (PDOException $e) {
    echo json_encode(["status" => "error", "message" => $e->getMessage()]);
}
?>