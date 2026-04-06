<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Content-Type: application/json; charset=UTF-8");

include "condb.php";

$customer_id = $_GET['customer_id'] ?? '';

$sql = "SELECT * FROM addresses WHERE customer_id=:customer_id";

$stmt = $conn->prepare($sql);
$stmt->bindParam(':customer_id',$customer_id);
$stmt->execute();

echo json_encode($stmt->fetchAll(PDO::FETCH_ASSOC) ?: []);
?>