<?php
session_start();

// اطلاعات ادمین
$adminUser = 'admin';
$adminPass = '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi';

// بررسی فرم ارسال شده
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $username = $_POST['username'] ?? '';
    $password = $_POST['password'] ?? '';
    
    if ($username === 'admin' && password_verify($password, $adminPass)) {
        $_SESSION['user_id'] = 1;
        $_SESSION['username'] = 'admin';
        $_SESSION['role'] = 'admin';
        header('Location: admin');
        exit;
    } else {
        $error = 'نام کاربری یا رمز عبور اشتباه است';
    }
}
?>
<!DOCTYPE html>
<html lang="fa" dir="rtl">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ورود به پنل ادمین</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            background: #0a0908;
            color: #f4f1ea;
            font-family: 'Vazirmatn', sans-serif;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 2rem;
        }
        .login-box {
            max-width: 400px;
            width: 100%;
            background: rgba(255,255,255,0.03);
            border: 1px solid rgba(200,168,98,0.1);
            border-radius: 1rem;
            padding: 2.5rem;
        }
        .login-box .logo {
            text-align: center;
            font-size: 2rem;
            font-weight: 300;
            color: #f4f1ea;
            margin-bottom: 2rem;
        }
        .login-box .logo span { color: #c8a862; }
        .login-box h1 {
            text-align: center;
            font-size: 2rem;
            font-weight: 300;
            margin-bottom: 0.5rem;
        }
        .login-box .subtitle {
            text-align: center;
            color: #8a8580;
            font-size: 0.85rem;
            margin-bottom: 2rem;
        }
        .form-group { margin-bottom: 1.5rem; }
        .form-group label {
            display: block;
            font-size: 0.85rem;
            color: #8a8580;
            margin-bottom: 0.3rem;
        }
        .form-group input {
            width: 100%;
            padding: 0.7rem 1rem;
            background: rgba(255,255,255,0.05);
            border: 1px solid rgba(200,168,98,0.15);
            border-radius: 0.5rem;
            color: #f4f1ea;
            font-size: 0.95rem;
        }
        .form-group input:focus {
            outline: none;
            border-color: #c8a862;
        }
        .btn-login {
            width: 100%;
            padding: 0.8rem;
            background: #c8a862;
            border: none;
            border-radius: 9999px;
            color: #0a0908;
            font-size: 0.9rem;
            font-weight: 600;
            cursor: pointer;
        }
        .btn-login:hover { background: #b8944a; }
        .alert {
            padding: 0.8rem 1rem;
            border-radius: 0.5rem;
            margin-bottom: 1rem;
            text-align: center;
        }
        .alert-error {
            background: rgba(239,68,68,0.15);
            border: 1px solid rgba(239,68,68,0.3);
            color: #f87171;
        }
        .footer-text {
            text-align: center;
            color: #8a8580;
            font-size: 0.75rem;
            margin-top: 1.5rem;
        }
        .info-box {
            background: rgba(200,168,98,0.08);
            border: 1px solid rgba(200,168,98,0.15);
            border-radius: 0.5rem;
            padding: 0.8rem;
            text-align: center;
            margin-bottom: 1.5rem;
            font-size: 0.8rem;
            color: #8a8580;
        }
        .info-box strong { color: #c8a862; }
    </style>
</head>
<body>
    <div class="login-box">
        <div class="logo">Low<span>fuzion</span></div>
        <h1>ورود</h1>
        <p class="subtitle">به پنل مدیریت خوش آمدید</p>
        
        <div class="info-box">
            <strong>admin</strong> / <strong>password</strong>
        </div>
        
        <?php if (isset($error)): ?>
            <div class="alert alert-error"><?php echo htmlspecialchars($error); ?></div>
        <?php endif; ?>
        
        <form method="POST" action="">
            <div class="form-group">
                <label>نام کاربری</label>
                <input type="text" name="username" required placeholder="admin">
            </div>
            <div class="form-group">
                <label>رمز عبور</label>
                <input type="password" name="password" required placeholder="••••••••">
            </div>
            <button type="submit" class="btn-login">ورود</button>
        </form>
        
        <div class="footer-text">Lowfuzion &copy; 2024 — based on Earth.</div>
    </div>
</body>
</html>