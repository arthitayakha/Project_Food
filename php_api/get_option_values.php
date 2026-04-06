<?php
header("Access-Control-Allow-Origin: *");
include 'condb.php';
$option_id = $_GET['option_id'];
$sql = "SELECT * FROM option_values WHERE option_id = ? ORDER BY value_id ASC";
$stmt = $conn->prepare($sql);
$stmt->execute([$option_id]);
echo json_encode($stmt->fetchAll(PDO::FETCH_ASSOC));
?>