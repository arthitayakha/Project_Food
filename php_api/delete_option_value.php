<?php
header("Access-Control-Allow-Origin: *");
include 'condb.php';
$value_id = $_POST['value_id'];
$sql = "DELETE FROM option_values WHERE value_id = ?";
$stmt = $conn->prepare($sql);
$stmt->execute([$value_id]);
echo json_encode(["status" => "success"]);
?>