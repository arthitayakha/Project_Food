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

try {
    if ($id == "") {
        $sql = "INSERT INTO categories (category_name, image) VALUES (?, ?)";
        $stmt = $conn->prepare($sql);
        $stmt->execute([$name, $image]);
    } else {
        $sql = "UPDATE categories SET category_name = ? WHERE category_id = ?";
        $stmt = $conn->prepare($sql);
        $stmt->execute([$name, $id]);
    }
    
    echo json_encode(["status" => "success"]);

} catch (PDOException $e) {
    echo json_encode(["status" => "error", "message" => $e->getMessage()]);
}
?>