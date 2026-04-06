<?php
include 'condb.php';
$customer_id = $_POST['customer_id'];
$address = $_POST['address'];
$phone = $_POST['phone'];

try {
    $stmt = $conn->prepare("INSERT INTO addresses (customer_id, address, phone) VALUES (?, ?, ?)");
    $stmt->execute([$customer_id, $address, $phone]);
    echo json_encode(["status" => "success"]);
} catch (PDOException $e) {
    echo json_encode(["status" => "error"]);
}
?>