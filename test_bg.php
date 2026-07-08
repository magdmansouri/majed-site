<?php
require_once __DIR__ . '/config/config.php';
require_once __DIR__ . '/includes/security.php';
require_once __DIR__ . '/includes/functions.php';
require_once __DIR__ . '/config/database.php';
require_once __DIR__ . '/models/SiteContent.php';

$content = new SiteContent();
$bg = $content->get('booking.background');

echo "<h1>🔍 تست بک‌گراند</h1>";
echo "<h3>مقدار ذخیره شده در دیتابیس:</h3>";
echo "<pre>";
var_dump($bg);
echo "</pre>";

if (!empty($bg)) {
    echo "<h3>✅ مسیر وجود داره:</h3>";
    echo "<code>" . htmlspecialchars($bg) . "</code><br><br>";
    echo "<img src='" . $bg . "' style='max-width:400px; border:1px solid #c8a862; border-radius:8px;'>";
    echo "<br><br>";
    echo "<a href='" . $bg . "' target='_blank' style='color:#c8a862;'>🔗 باز کردن مستقیم عکس</a>";
} else {
    echo "<h3 style='color:red;'>❌ بک‌گراند در دیتابیس وجود نداره!</h3>";
    echo "<p style='color:orange;'>➡️ برو به پنل ادمین → رسانه → بک‌گراند صفحه رزرو رو آپلود کن</p>";
}

echo "<hr>";
echo "<h3>📋 همه محتوای دیتابیس:</h3>";
$all = $content->getAll();
echo "<pre>";
print_r($all);
echo "</pre>";
?>