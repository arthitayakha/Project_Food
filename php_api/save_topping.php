<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
include 'condb.php';

$id = isset($_POST['option_id']) ? $_POST['option_id'] : "";
$name = isset($_POST['option_name']) ? $_POST['option_name'] : "";

if ($name == "") {
    echo json_encode(["status" => "error", "message" => "กรุณากรอกข้อมูลให้ครบถ้วน"]);
    exit;
}

try {
    if ($id == "") {
        $sql = "INSERT INTO options (option_name) VALUES (?)";
        $stmt = $conn->prepare($sql);
        $stmt->execute([$name]);
    } else {
        $sql = "UPDATE options SET option_name = ? WHERE option_id = ?";
        $stmt = $conn->prepare($sql);
        $stmt->execute([$name, $id]);
    }
    
    echo json_encode(["status" => "success"]);

} catch (PDOException $e) {
    echo json_encode(["status" => "error", "message" => $e->getMessage()]);
}
?>