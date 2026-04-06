<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Content-Type: application/json; charset=UTF-8");

include "condb.php";

$username = $_POST['username'] ?? '';
$password = $_POST['password'] ?? '';

$sql = "SELECT * FROM customers WHERE username=:username AND password=:password";

$stmt = $conn->prepare($sql);
$stmt->bindParam(':username',$username);
$stmt->bindParam(':password',$password);
$stmt->execute();

$user = $stmt->fetch(PDO::FETCH_ASSOC);

if($user){
    echo json_encode([
        "status" => "success",
        "customer_id" => $user["customer_id"],
        "username" => $user["username"],
        "name" => $user["name"],
        "role" => $user["role"] 
    ]);
}else{
    echo json_encode([
        "status" => "error"
    ]);
}
?>