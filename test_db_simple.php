<?php
echo "مرحله ۱: شروع تست<br>";

$host = 'localhost';
$dbname = 'lowfuz_lowfuzion_db';
$user = 'lowfuz_lowfuzion_user';
$pass = 'Lowfuzion@2024#Secure';

echo "مرحله ۲: اتصال به دیتابیس...<br>";

try {
    $pdo = new PDO("mysql:host=$host;dbname=$dbname", $user, $pass);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    echo "✅ اتصال به دیتابیس موفق!<br>";
    
    // تست کوئری
    $stmt = $pdo->query("SELECT * FROM site_contents LIMIT 1");
    $row = $stmt->fetch();
    
    if ($row) {
        echo "✅ جدول site_contents وجود داره!<br>";
        echo "مقدار نمونه: " . $row['value'];
    } else {
        echo "❌ جدول site_contents خالی هست!";
    }
    
} catch (Exception $e) {
    echo "❌ خطا: " . $e->getMessage();
}
?>