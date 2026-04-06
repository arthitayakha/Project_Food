<?php
header("Access-Control-Allow-Origin: *");
include 'condb.php';

$order_id = $_POST['order_id'];
$status = $_POST['status'];

$sql = "UPDATE orders SET status = ? WHERE order_id = ?";
$stmt = $conn->prepare($sql);
$res = $stmt->execute([$status, $order_id]);

if($res) {
    echo json_encode(["status" => "success"]);
} else {
    echo json_encode(["status" => "error"]);
}
?>