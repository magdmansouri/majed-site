<?php
echo "1. شروع<br>";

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
    
    $value = $content->get('home.cta_button');
    echo "8. Value: " . htmlspecialchars($value) . "<br>";
    
    echo "✅ همه چی کار میکنه!";
} catch (Exception $e) {
    echo "❌ خطا: " . $e->getMessage();
}
?>