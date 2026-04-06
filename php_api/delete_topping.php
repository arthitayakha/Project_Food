<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
include 'condb.php';

$id = isset($_POST['option_id']) ? $_POST['option_id'] : "";
if ($id == "") {
    echo json_encode(["status" => "error", "message" => "ไม่พบรหัสที่ต้องการลบ"]);
    exit;
}

try {
    // 🔥 1. สำหรับท็อปปิ้ง ให้ใช้การดักจับ Error Code จากฐานข้อมูล (รหัส 23000 คือติดการผูกข้อมูล)
    $sql = "DELETE FROM options WHERE option_id = ?";
    $stmt = $conn->prepare($sql);
    $stmt->execute([$id]);

    echo json_encode(["status" => "success"]);

} catch (PDOException $e) {
    // ถ้าฐานข้อมูลบล็อกการลบ (เพราะมีลูกค้าเคยสั่งท็อปปิ้งนี้ไปแล้ว หรือผูกกับเมนูอยู่)
    if ($e->getCode() == '23000') {
        echo json_encode(["status" => "error", "message" => "ลบไม่ได้! ท็อปปิ้งนี้ถูกใช้งานอยู่ในเมนู หรือมีลูกค้าเคยสั่งไปแล้ว"]);
    } else {
        echo json_encode(["status" => "error", "message" => "เกิดข้อผิดพลาด: " . $e->getMessage()]);
    }
}
?>