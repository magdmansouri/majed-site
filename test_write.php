<?php
error_reporting(E_ALL);
ini_set('display_errors', 1);

echo "1. شروع تست<br>";

require_once __DIR__ . '/config/config.php';
echo "2. config loaded<br>";

require_once __DIR__ . '/includes/security.php';
echo "3. security loaded<br>";

require_once __DIR__ . '/includes/functions.php';
echo "4. functions loaded<br>";

require_once __DIR__ . '/config/database.php';
echo "5. database loaded<br>";

require_once __DIR__ . '/models/SiteContent.php';
echo "6. SiteContent loaded<br>";

try {
    $content = new SiteContent();
    echo "7. SiteContent created<br>";
    
    // ===== تست نوشتن مستقیم با PDO =====
    $db = Database::getInstance();
    $conn = $db->getConnection();
    
    $testKey = 'test_write_' . time();
    $testValue = 'مقدار تست در تاریخ ' . date('Y-m-d H:i:s');
    
    // حذف رکورد قبلی (اگه باشه)
    $conn->prepare("DELETE FROM site_contents WHERE `key` = ?")->execute([$testKey]);
    
    // INSERT مستقیم
    $sql = "INSERT INTO site_contents (`key`, value) VALUES (?, ?)";
    $stmt = $conn->prepare($sql);
    $result = $stmt->execute([$testKey, $testValue]);
    
    echo "8. INSERT مستقیم: " . ($result ? "✅ موفق" : "❌ ناموفق") . "<br>";
    
    // خوندن
    $stmt = $conn->prepare("SELECT value FROM site_contents WHERE `key` = ?");
    $stmt->execute([$testKey]);
    $row = $stmt->fetch();
    
    echo "9. مقدار خوانده شده: <strong>" . htmlspecialchars($row['value'] ?? 'خالی') . "</strong><br>";
    
    echo "<h2 style='color:green;'>✅ همه چی درسته!</h2>";
    
} catch (Exception $e) {
    echo "<h2 style='color:red;'>❌ خطا: " . $e->getMessage() . "</h2>";
    echo "<br>فایل: " . $e->getFile();
    echo "<br>خط: " . $e->getLine();
}