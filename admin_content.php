<?php
// admin_content.php - مدیریت محتوا (نسخه مستقل و بدون خطا)

error_reporting(E_ALL);
ini_set('display_errors', 1);

require_once __DIR__ . '/config/config.php';
require_once __DIR__ . '/includes/security.php';
require_once __DIR__ . '/includes/functions.php';
require_once __DIR__ . '/config/database.php';
require_once __DIR__ . '/models/SiteContent.php';

$contentModel = new SiteContent();
$message = '';
$messageType = '';

// دریافت همه محتوا
$contents = $contentModel->getAll();

// ===== پردازش ذخیره =====
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    
    // ذخیره تکی
    if (isset($_POST['save_content']) && isset($_POST['key'])) {
        $key = $_POST['key'] ?? '';
        $value = $_POST['value'] ?? '';
        
        if (!empty($key)) {
            try {
                $contentModel->set($key, $value);
                $message = '✅ محتوا با موفقیت ذخیره شد!';
                $messageType = 'success';
                header('Location: ' . $_SERVER['PHP_SELF'] . '?saved=1');
                exit;
            } catch (Exception $e) {
                $message = '❌ خطا: ' . $e->getMessage();
                $messageType = 'error';
            }
        }
    }
    
    // ذخیره همه
    if (isset($_POST['save_all'])) {
        try {
            foreach ($_POST['content'] as $key => $value) {
                $contentModel->set($key, $value);
            }
            $message = '✅ همه محتوا با موفقیت ذخیره شد!';
            $messageType = 'success';
            header('Location: ' . $_SERVER['PHP_SELF'] . '?saved=1');
            exit;
        } catch (Exception $e) {
            $message = '❌ خطا: ' . $e->getMessage();
            $messageType = 'error';
        }
    }
}

// پیام موفقیت از طریق GET
if (isset($_GET['saved'])) {
    $message = '✅ محتوا با موفقیت ذخیره شد!';
    $messageType = 'success';
}

$sections = [
    'home' => [
        'title' => '🏠 صفحه اصلی',
        'fields' => [
            'home.eyebrow' => 'خط بالای هیرو',
            'home.title_line1' => 'عنوان هیرو — خط اول',
            'home.title_line2' => 'عنوان هیرو — خط دوم (طلایی)',
            'home.subtitle' => 'زیرنویس هیرو',
            'home.cta_button' => 'متن دکمه (رزرو)',
        ],
    ],
    'about' => [
        'title' => '📄 صفحه درباره',
        'fields' => [
            'about.title' => 'عنوان اصلی (About)',
            'about.text' => 'پاراگراف توضیح',
            'about.address' => 'آدرس استودیو',
            'about.phone' => 'شماره تماس',
            'about.email' => 'ایمیل',
        ],
    ],
    'booking' => [
        'title' => '📅 صفحه رزرو',
        'fields' => [
            'booking.title' => 'عنوان صفحه رزرو',
            'booking.subtitle' => 'زیرنویس صفحه رزرو',
        ],
    ],
];
?>
<!DOCTYPE html>
<html lang="fa" dir="rtl">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>مدیریت محتوا</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            background: #0a0908;
            color: #f4f1ea;
            font-family: 'Vazirmatn', sans-serif;
            padding: 2rem;
            min-height: 100vh;
        }
        .container { max-width: 900px; margin: 0 auto; }
        .header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
            padding-bottom: 1rem;
            border-bottom: 1px solid rgba(200,168,98,0.1);
        }
        .header h1 {
            font-family: 'Cormorant Garamond', Georgia, serif;
            font-size: 2.5rem;
            font-weight: 300;
            color: #c8a862;
        }
        .header .links a {
            color: #8a8580;
            text-decoration: none;
            font-size: 0.85rem;
            margin-right: 1rem;
        }
        .header .links a:hover { color: #c8a862; }
        .card {
            background: rgba(255,255,255,0.03);
            border: 1px solid rgba(200,168,98,0.08);
            border-radius: 0.75rem;
            padding: 1.5rem;
            margin-bottom: 1.5rem;
        }
        .card-title {
            font-family: 'Cormorant Garamond', Georgia, serif;
            font-size: 1.3rem;
            font-weight: 300;
            color: #c8a862;
            margin-bottom: 1rem;
            padding-bottom: 0.5rem;
            border-bottom: 1px solid rgba(200,168,98,0.06);
        }
        .field-row {
            display: flex;
            gap: 0.6rem;
            align-items: flex-end;
            margin-bottom: 0.9rem;
        }
        .field-row .flex-1 { flex: 1; }
        .field-row label {
            display: block;
            font-size: 0.75rem;
            color: #8a8580;
            margin-bottom: 0.35rem;
        }
        .field-row input {
            width: 100%;
            padding: 0.65rem 1rem;
            background: rgba(255,255,255,0.05);
            border: 1px solid rgba(200,168,98,0.12);
            border-radius: 0.6rem;
            color: #f4f1ea;
            font-size: 0.88rem;
            transition: all 0.3s ease;
        }
        .field-row input:focus {
            outline: none;
            border-color: #c8a862;
            box-shadow: 0 0 0 3px rgba(200,168,98,0.1);
        }
        .btn {
            display: inline-flex;
            align-items: center;
            gap: 0.4rem;
            padding: 0.55rem 1.2rem;
            background: #c8a862;
            border: none;
            border-radius: 9999px;
            color: #0a0908;
            font-weight: 600;
            cursor: pointer;
            font-size: 0.75rem;
            white-space: nowrap;
            transition: all 0.3s ease;
        }
        .btn:hover { background: #b8944a; transform: translateY(-1px); }
        .btn-save-all {
            padding: 0.7rem 2rem;
            font-size: 0.9rem;
            margin-top: 0.5rem;
        }
        .message {
            padding: 1rem;
            border-radius: 0.75rem;
            margin-bottom: 1.5rem;
            text-align: center;
            font-size: 0.95rem;
        }
        .message.success {
            background: rgba(34,197,94,0.08);
            border: 1px solid rgba(34,197,94,0.3);
            color: #4ade80;
        }
        .message.error {
            background: rgba(239,68,68,0.08);
            border: 1px solid rgba(239,68,68,0.3);
            color: #f87171;
        }
        .footer-links {
            text-align: center;
            margin-top: 2rem;
            padding-top: 1rem;
            border-top: 1px solid rgba(200,168,98,0.06);
        }
        .footer-links a {
            color: #8a8580;
            text-decoration: none;
            font-size: 0.8rem;
            margin: 0 0.5rem;
        }
        .footer-links a:hover { color: #c8a862; }
        .badge {
            background: rgba(200,168,98,0.1);
            color: #c8a862;
            padding: 0.1rem 0.6rem;
            border-radius: 9999px;
            font-size: 0.6rem;
        }
    </style>
</head>
<body>
<div class="container">
    <div class="header">
        <h1>✏️ مدیریت محتوا</h1>
        <div class="links">
            <a href="<?php echo url('admin'); ?>">← داشبورد</a>
            <a href="<?php echo url(''); ?>" target="_blank">👀 سایت</a>
        </div>
    </div>

    <?php if ($message): ?>
        <div class="message <?php echo $messageType; ?>">
            <?php echo $message; ?>
        </div>
    <?php endif; ?>

    <form method="POST" action="">
        <?php foreach ($sections as $sectionKey => $section): ?>
            <div class="card">
                <h3 class="card-title"><?php echo $section['title']; ?></h3>

                <?php foreach ($section['fields'] as $key => $label): ?>
                    <div class="field-row">
                        <div class="flex-1">
                            <label><?php echo $label; ?> <span class="badge"><?php echo $key; ?></span></label>
                            <input type="text" name="content[<?php echo $key; ?>]" value="<?php echo htmlspecialchars($contents[$key] ?? ''); ?>">
                        </div>
                        <button type="submit" name="save_content" value="1" class="btn">
                            💾 ذخیره
                        </button>
                        <input type="hidden" name="key" value="<?php echo $key; ?>">
                        <input type="hidden" name="value" value="<?php echo htmlspecialchars($contents[$key] ?? ''); ?>">
                    </div>
                <?php endforeach; ?>
            </div>
        <?php endforeach; ?>

        <button type="submit" name="save_all" value="1" class="btn btn-save-all">
            💾 ذخیره همه
        </button>
    </form>

    <div class="footer-links">
        <a href="<?php echo url('admin'); ?>">← بازگشت به داشبورد</a>
        <a href="<?php echo url(''); ?>" target="_blank">🌐 مشاهده سایت</a>
    </div>
</div>

<script>
// وقتی input عوض میشه، value هیدن هم عوض بشه
document.querySelectorAll('.field-row input[type="text"]').forEach(function(input) {
    input.addEventListener('change', function() {
        var hidden = this.closest('.field-row').querySelector('input[type="hidden"][name="value"]');
        if (hidden) {
            hidden.value = this.value;
        }
    });
});
</script>

</body>
</html>