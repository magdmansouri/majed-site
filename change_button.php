<?php
require_once __DIR__ . '/config/config.php';
require_once __DIR__ . '/includes/security.php';
require_once __DIR__ . '/includes/functions.php';
require_once __DIR__ . '/config/database.php';
require_once __DIR__ . '/models/SiteContent.php';

$content = new SiteContent();
$message = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $newText = $_POST['text'] ?? '';
    if ($newText) {
        try {
            $content->set('home.cta_button', $newText);
            $message = '✅ ذخیره شد!';
        } catch (Exception $e) {
            $message = '❌ خطا: ' . $e->getMessage();
        }
    }
}

$currentText = $content->get('home.cta_button') ?: 'BOOK A SESSION';
?>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>تغییر دکمه</title>
    <style>
        body { background: #0a0908; color: #f4f1ea; font-family: Arial; text-align: center; padding: 50px; }
        input, button { padding: 10px 20px; font-size: 16px; border-radius: 8px; border: none; }
        input { background: #222; color: #fff; width: 300px; }
        button { background: #c8a862; color: #000; cursor: pointer; }
        .msg { padding: 10px; margin: 20px; border-radius: 8px; }
        .ok { background: #1a3a1a; color: #4ade80; }
        .err { background: #3a1a1a; color: #f87171; }
    </style>
</head>
<body>
    <h1>🔧 تغییر متن دکمه</h1>
    <p>متن فعلی: <strong><?php echo htmlspecialchars($currentText); ?></strong></p>
    
    <?php if ($message): ?>
        <div class="msg <?php echo strpos($message, '✅') !== false ? 'ok' : 'err'; ?>">
            <?php echo $message; ?>
        </div>
    <?php endif; ?>
    
    <form method="POST">
        <input type="text" name="text" value="<?php echo htmlspecialchars($currentText); ?>">
        <button type="submit">ذخیره</button>
    </form>
    
    <br>
    <a href="/" style="color:#c8a862;">بازگشت به سایت</a>
</body>
</html>