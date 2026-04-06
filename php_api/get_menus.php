<?php
// 🔥 ไฟล์ get_menus.php (แก้ JOIN เพื่อให้กรองได้ถูกต้อง)
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Content-Type: application/json; charset=UTF-8");
include 'condb.php';

// รับค่า category_id จาก Flutter (ถ้ามี)
$catId = isset($_GET['category_id']) ? $_GET['category_id'] : '';

try {
    // 🔥 สั่ง SQL ให้เชื่อมตาราง menus กับ categories
    $sql = "SELECT menus.*, categories.category_name FROM menus 
            JOIN categories ON menus.category_id = categories.category_id";

    // ถ้ารับ category_id มา ให้เติม WHERE เพื่อกรอง
    if (!empty($catId)) {
        $sql .= " WHERE menus.category_id = :catId";
    }

    $stmt = $conn->prepare($sql);

    // ถ้ามีการกรอง ให้ผูกค่า category_id เข้าไป
    if (!empty($catId)) {
        $stmt->bindParam(':catId', $catId);
    }

    $stmt->execute();
    $result = $stmt->fetchAll(PDO::FETCH_ASSOC);

    // ส่งผลลัพธ์กลับเป็น JSON
    echo json_encode($result);

} catch(PDOException $e) {
    // ถ้าพัง ให้ส่ง Error กลับไป
    echo json_encode(["error" => $e->getMessage()]);
}
?>