<?php
// ============================================
// 🔧 تنظیمات دیتابیس برای cPanel
// ============================================

$host = 'localhost';
$dbname = 'lowfuz_majed_portfolio';  // اسم دیتابیس
$username = 'lowfuz_majed_user';      // کاربر جدید (با پیشوند)
$password = '-AMM^qo3GblX5^N^';        // رمز عبور

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8mb4", $username, $password);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    echo "✅ اتصال به دیتابیس موفق!";
} catch(PDOException $e) {
    die("❌ خطا در اتصال به دیتابیس: " . $e->getMessage());
}
?>