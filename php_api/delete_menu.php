<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: *");
header("Content-Type: application/json; charset=UTF-8");

include "condb.php";

$id = $_POST['id'];

$stmt = $conn->prepare("DELETE FROM menus WHERE menu_id=?");
$stmt->execute([$id]);

echo json_encode(["status"=>"success"]);
?>