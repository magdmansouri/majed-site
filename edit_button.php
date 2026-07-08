<?php
// edit_button.php - ویرایش دکمه رزرو

require_once __DIR__ . '/config/config.php';
require_once __DIR__ . '/includes/security.php';
require_once __DIR__ . '/includes/functions.php';
require_once __DIR__ . '/config/database.php';
require_once __DIR__ . '/models/SiteContent.php';

$contentModel = new SiteContent();
$message = '';

// ذخیره کردن
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $newText = $_POST['button_text'] ?? '';
    if (!empty($newText)) {
        try {
            $contentModel->set('home.cta_button', $newText);
            $message = '✅ متن دکمه با موفقیت تغییر کرد!';
        } catch (Exception $e) {
            $message = '❌ خطا: ' . $e->getMessage();
        }
    }
}

// دریافت مقدار فعلی
$currentText = $contentModel->get('home.cta_button') ?: 'BOOK A SESSION';
?>
<!DOCTYPE html>
<html lang="fa" dir="rtl">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ویرایش دکمه رزرو</title>
    <style>
        body {
            background: #0a0908;
            color: #f4f1ea;
            font-family: 'Vazirmatn', sans-serif;
            display: flex;
            align-items: center;
            justify-content: center;
            min-height: 100vh;
            padding: 2rem;
            margin: 0;
        }
        .box {
            max-width: 500px;
            width: 100%;
            background: rgba(255,255,255,0.03);
            border: 1px solid rgba(200,168,98,0.1);
            border-radius: 1rem;
            padding: 2rem;
        }
        .box h1 {
            font-family: 'Cormorant Garamond', Georgia, serif;
            font-weight: 300;
            text-align: center;
            margin-bottom: 0.5rem;
            color: #c8a862;
        }
        .box .sub {
            text-align: center;
            color: #8a8580;
            font-size: 0.85rem;
            margin-bottom: 2rem;
        }
        .box label {
            display: block;
            font-size: 0.85rem;
            color: #8a8580;
            margin-bottom: 0.3rem;
        }
        .box input {
            width: 100%;
            padding: 0.7rem 1rem;
            background: rgba(255,255,255,0.05);
            border: 1px solid rgba(200,168,98,0.15);
            border-radius: 0.5rem;
            color: #f4f1ea;
            font-size: 1rem;
            margin-bottom: 1rem;
        }
        .box input:focus {
            outline: none;
            border-color: #c8a862;
        }
        .box button {
            width: 100%;
            padding: 0.8rem;
            background: #c8a862;
            border: none;
            border-radius: 9999px;
            color: #0a0908;
            font-size: 0.9rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        .box button:hover {
            background: #b8944a;
            transform: scale(1.02);
        }
        .message {
            padding: 0.8rem 1rem;
            border-radius: 0.5rem;
            margin-bottom: 1rem;
            text-align: center;
        }
        .success {
            background: rgba(34,197,94,0.15);
            border: 1px solid rgba(34,197,94,0.3);
            color: #4ade80;
        }
        .error {
            background: rgba(239,68,68,0.15);
            border: 1px solid rgba(239,68,68,0.3);
            color: #f87171;
        }
        .current {
            text-align: center;
            color: #8a8580;
            font-size: 0.8rem;
            margin-bottom: 1.5rem;
            padding: 0.5rem;
            background: rgba(200,168,98,0.05);
            border-radius: 0.5rem;
        }
        .current strong {
            color: #c8a862;
        }
        .link {
            display: block;
            text-align: center;
            margin-top: 1.5rem;
            color: #8a8580;
            font-size: 0.75rem;
        }
        .link a {
            color: #c8a862;
            text-decoration: none;
        }
        .link a:hover {
            text-decoration: underline;
        }
    </style>
</head>
<body>
    <div class="box">
        <h1>✏️ ویرایش دکمه</h1>
        <p class="sub">متن دکمه «رزرو نوبت» رو عوض کن</p>
        
        <div class="current">
            متن فعلی: <strong><?php echo htmlspecialchars($currentText); ?></strong>
        </div>
        
        <?php if ($message): ?>
            <div class="message <?php echo strpos($message, '✅') !== false ? 'success' : 'error'; ?>">
                <?php echo $message; ?>
            </div>
        <?php endif; ?>
        
        <form method="POST">
            <label>متن جدید دکمه:</label>
            <input type="text" name="button_text" value="<?php echo htmlspecialchars($currentText); ?>" placeholder="مثال: رزرو نوبت">
            <button type="submit">💾 ذخیره تغییرات</button>
        </form>
        
        <div class="link">
            <a href="<?php echo url(''); ?>" target="_blank">👀 مشاهده سایت</a> | 
            <a href="<?php echo url('admin/content'); ?>">🔙 برگشت به مدیریت محتوا</a>
        </div>
    </div>
</body>
</html>