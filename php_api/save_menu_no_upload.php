<?php
include 'condb.php';

$menu_id = $_POST['menu_id'];
$menu_name = $_POST['menu_name'];
$price = $_POST['price'];
$image = $_POST['image'];
$category_id = $_POST['category_id'];

if ($menu_id == "") {
    // เพิ่มข้อมูลใหม่
    $sql = "INSERT INTO menus (menu_name, price, image, category_id) VALUES (?, ?, ?, ?)";
    $stmt = $conn->prepare($sql);
    $stmt->execute([$menu_name, $price, $image, $category_id]);
} else {
    // แก้ไขข้อมูลเดิม
    $sql = "UPDATE menus SET menu_name=?, price=?, image=?, category_id=? WHERE menu_id=?";
    $stmt = $conn->prepare($sql);
    $stmt->execute([$menu_name, $price, $image, $category_id, $menu_id]);
}
echo "success";
?>