<?php
error_reporting(E_ALL);
ini_set('display_errors', 1);

require_once __DIR__ . '/config/config.php';
require_once __DIR__ . '/includes/security.php';
require_once __DIR__ . '/includes/functions.php';
require_once __DIR__ . '/config/database.php';

// بارگذاری مدل SiteContent
require_once __DIR__ . '/models/SiteContent.php';

try {
    $content = new SiteContent();
    
    // ذخیره مقدار جدید
    $result = $content->set('home.eyebrow', 'THIS IS A TEST');
    
    if ($result) {
        echo "✅ ذخیره شد!<br>";
        echo "مقدار جدید: <strong>" . htmlspecialchars($content->get('home.eyebrow')) . "</strong>";
    } else {
        echo "❌ ذخیره نشد!";
    }
    
} catch (Exception $e) {
    echo "❌ خطا: " . $e->getMessage();
    echo "<br>فایل: " . $e->getFile();
    echo "<br>خط: " . $e->getLine();
}
?>