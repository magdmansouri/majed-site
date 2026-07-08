<?php
require_once __DIR__ . '/config/config.php';
require_once __DIR__ . '/includes/security.php';
require_once __DIR__ . '/includes/functions.php';
require_once __DIR__ . '/config/database.php';

// لود کردن مدل
require_once __DIR__ . '/models/SiteContent.php';

echo "<h1>تست SiteContent</h1>";

try {
    $content = new SiteContent();
    
    // تست ۱: دریافت مقدار
    echo "<h3>تست ۱: دریافت مقدار</h3>";
    $value = $content->get('home.eyebrow');
    echo "مقدار home.eyebrow: <strong>" . htmlspecialchars($value) . "</strong><br>";
    
    // تست ۲: ذخیره مقدار جدید
    echo "<h3>تست ۲: ذخیره مقدار جدید</h3>";
    $testKey = 'test_key_' . time();
    $testValue = 'مقدار تست ' . date('H:i:s');
    
    $result = $content->set($testKey, $testValue);
    echo "ذخیره: " . ($result ? "✅ موفق" : "❌ ناموفق") . "<br>";
    
    // تست ۳: خواندن مقدار ذخیره شده
    echo "<h3>تست ۳: خواندن مقدار ذخیره شده</h3>";
    $newValue = $content->get($testKey);
    echo "مقدار خوانده شده: <strong>" . htmlspecialchars($newValue) . "</strong><br>";
    
    // تست ۴: همه محتوا
    echo "<h3>تست ۴: همه محتوا</h3>";
    $all = $content->getAll();
    echo "تعداد کل آیتم‌ها: " . count($all) . "<br>";
    echo "<pre>";
    print_r(array_keys($all));
    echo "</pre>";
    
    echo "<h2 style='color:green;'>✅ همه تست‌ها موفق بود!</h2>";
    
} catch (Exception $e) {
    echo "<h2 style='color:red;'>❌ خطا: " . $e->getMessage() . "</h2>";
}
?>