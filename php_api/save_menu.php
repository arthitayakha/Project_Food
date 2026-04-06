<?php
header("Access-Control-Allow-Origin: *");
include 'condb.php';

// รับค่าจาก Flutter
$menu_id = isset($_POST['menu_id']) ? $_POST['menu_id'] : "";
$menu_name = $_POST['menu_name'];
$price = $_POST['price'];
$category_id = $_POST['category_id'];

// จัดการเรื่องรูปภาพ
$image = "";
if (isset($_FILES['image'])) {
    $image = time() . "_" . $_FILES['image']['name']; // ตั้งชื่อใหม่กันชื่อซ้ำ
    $imagePath = 'images/' . $image;
    $tmp_name = $_FILES['image']['tmp_name'];
    move_uploaded_file($tmp_name, $imagePath);
}

try {
    if ($menu_id == "") {
        // --- กรณีเพิ่มใหม่ (INSERT) ---
        $sql = "INSERT INTO menus (menu_name, price, category_id, image) VALUES (?, ?, ?, ?)";
        $stmt = $conn->prepare($sql);
        $stmt->execute([$menu_name, $price, $category_id, $image]);
    } else {
        // --- กรณีแก้ไข (UPDATE) ---
        if ($image != "") {
            // ถ้ามีการเลือกรูปใหม่มาด้วย ให้เปลี่ยนรูป
            $sql = "UPDATE menus SET menu_name=?, price=?, category_id=?, image=? WHERE menu_id=?";
            $stmt = $conn->prepare($sql);
            $stmt->execute([$menu_name, $price, $category_id, $image, $menu_id]);
        } else {
            // ถ้าไม่ได้เลือกรูปใหม่ ให้แก้แค่ชื่อกับราคา (รูปเดิม)
            $sql = "UPDATE menus SET menu_name=?, price=?, category_id=? WHERE menu_id=?";
            $stmt = $conn->prepare($sql);
            $stmt->execute([$menu_name, $price, $category_id, $menu_id]);
        }
    }
    echo json_encode(["status" => "success"]);
} catch (PDOException $e) {
    echo json_encode(["status" => "error", "message" => $e->getMessage()]);
}
?>