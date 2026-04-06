<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Content-Type: application/json; charset=UTF-8");

include "condb.php";

$stmt = $conn->query("SELECT * FROM customers");
$data = $stmt->fetchAll(PDO::FETCH_ASSOC);

echo json_encode($data);
?>