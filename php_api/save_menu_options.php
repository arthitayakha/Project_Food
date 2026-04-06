<?php
header("Access-Control-Allow-Origin: *");
include 'condb.php';

$menu_id = $_POST['menu_id'];
$option_ids = json_decode($_POST['option_ids']); // รับเป็น Array [1, 2, 3]

try {
    $stmt = $conn->prepare("DELETE FROM menu_options WHERE menu_id = ?");
    $stmt->execute([$menu_id]);
    $stmt = $conn->prepare("INSERT INTO menu_options (menu_id, option_id) VALUES (?, ?)");
    foreach ($option_ids as $opt_id) {
        $stmt->execute([$menu_id, $opt_id]);
    }

    echo json_encode(["status" => "success"]);
} catch (PDOException $e) {
    echo json_encode(["status" => "error", "message" => $e->getMessage()]);
}
?>