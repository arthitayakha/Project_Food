<?php
header("Access-Control-Allow-Origin: *");
include 'condb.php';

$id = isset($_POST['customer_id']) ? $_POST['customer_id'] : "";

if ($id != "") {
    $stmt = $conn->prepare("DELETE FROM customers WHERE customer_id=?");
    $stmt->execute([$id]);
    echo json_encode(["status" => "success"]);
} else {
    echo json_encode(["status" => "error", "message" => "No ID provided"]);
}
?>