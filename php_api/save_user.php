<?php
header("Access-Control-Allow-Origin: *");
include 'condb.php';

$customer_id = isset($_POST['customer_id']) ? $_POST['customer_id'] : "";
$name = isset($_POST['name']) ? $_POST['name'] : "";
$username = isset($_POST['username']) ? $_POST['username'] : "";
$phone = isset($_POST['phone']) ? $_POST['phone'] : "";
$password = isset($_POST['password']) ? $_POST['password'] : "";
$role = isset($_POST['role']) ? $_POST['role'] : "user";

try {
    if ($customer_id == "") {
        $sql = "INSERT INTO customers (name, username, phone, password, role) VALUES (?, ?, ?, ?, ?)";
        $stmt = $conn->prepare($sql);
        $stmt->execute([$name, $username, $phone, $password, $role]);
    } else {
        if ($password != "") {
            $sql = "UPDATE customers SET name=?, username=?, phone=?, password=?, role=? WHERE customer_id=?";
            $stmt = $conn->prepare($sql);
            $stmt->execute([$name, $username, $phone, $password, $role, $customer_id]);
        } else {
            $sql = "UPDATE customers SET name=?, username=?, phone=?, role=? WHERE customer_id=?";
            $stmt = $conn->prepare($sql);
            $stmt->execute([$name, $username, $phone, $role, $customer_id]);
        }
    }
    echo json_encode(["status" => "success"]);
} catch (PDOException $e) {
    echo json_encode(["status" => "error", "message" => $e->getMessage()]);
}
?>