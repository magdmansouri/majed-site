<?php
require_once __DIR__ . '/config/config.php';
require_once __DIR__ . '/config/database.php';

try {
    $db = Database::getInstance();
    $result = $db->fetchAll("SHOW TABLES");
    echo "✅ اتصال به دیتابیس موفق!<br>";
    echo "📋 لیست جدول‌ها:<br>";
    foreach ($result as $row) {
        echo "- " . implode('', $row) . "<br>";
    }
} catch (Exception $e) {
    echo "❌ خطا: " . $e->getMessage();
}
?>