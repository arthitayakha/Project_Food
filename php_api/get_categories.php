<?php
include 'condb.php';
try {
    $stmt = $conn->query("SELECT * FROM categories ORDER BY category_id ASC");
    echo json_encode($stmt->fetchAll(PDO::FETCH_ASSOC));
} catch (PDOException $e) {
    echo json_encode([]);
}
?>