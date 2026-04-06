<?php
header("Access-Control-Allow-Origin: *");
include 'condb.php';
$option_id = $_POST['option_id'];
$value_name = $_POST['value_name'];
$extra_price = $_POST['extra_price'];

$sql = "INSERT INTO option_values (option_id, value_name, extra_price) VALUES (?, ?, ?)";
$stmt = $conn->prepare($sql);
$stmt->execute([$option_id, $value_name, $extra_price]);
echo json_encode(["status" => "success"]);
?>