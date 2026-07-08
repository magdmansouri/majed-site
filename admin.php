<?php
require 'config.php';
session_start();

if (\['REQUEST_METHOD'] == 'POST' && isset(\['login'])) {
    if (\['user'] == 'majed' && \['pass'] == 'majed123') {
        \['admin'] = true;
    }
}

if (isset(\['logout'])) {
    session_destroy();
    header('Location: admin.php');
}

if (\['REQUEST_METHOD'] == 'POST' && isset(\['add_project'])) {
    \ = \['title'];
    \ = \['description'];
    \ = \['link'];
    \ = \['image']['name'];
    \ = "uploads/" . basename(\);
    
    if (move_uploaded_file(\['image']['tmp_name'], \)) {
        \ = \->prepare("INSERT INTO projects (title, description, link, image) VALUES (?, ?, ?, ?)");
        \->execute([\, \, \, \]);
        echo "<div style='color:green;text-align:center;padding:20px;'>✅ پروژه با موفقیت اضافه شد!</div>";
    } else {
        echo "<div style='color:red;text-align:center;padding:20px;'>❌ خطا در آپلود عکس!</div>";
    }
}

if (isset(\['delete'])) {
    \ = \['delete'];
    \ = \->prepare("DELETE FROM projects WHERE id = ?");
    \->execute([\]);
    header('Location: admin.php');
}

\ = \->query("SELECT * FROM projects ORDER BY id DESC")->fetchAll();
?>
<!DOCTYPE html>
<html lang="fa" dir="rtl">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>پنل مدیریت | Majed Mansouri</title>
    <link rel="stylesheet" href="style.css">
    <style>
        .admin-panel { max-width: 800px; margin: 100px auto; padding: 40px; background: #1a1a2e; border-radius: 20px; }
        .admin-panel input, .admin-panel textarea { width: 100%; padding: 12px; margin: 10px 0; background: #0a0a0a; color: #fff; border: 1px solid #6C63FF; border-radius: 8px; font-family: 'Vazirmatn', sans-serif; }
        .admin-panel button { padding: 12px 30px; background: linear-gradient(135deg, #6C63FF, #FF6B6B); color: #fff; border: none; border-radius: 8px; cursor: pointer; font-weight: 700; }
        .project-item { display: flex; justify-content: space-between; align-items: center; padding: 15px; margin: 10px 0; background: #0a0a0a; border-radius: 8px; }
        .login-form { max-width: 400px; margin: 100px auto; padding: 40px; background: #1a1a2e; border-radius: 20px; }
        .login-form h2 { text-align: center; color: #6C63FF; }
        .login-form input { width: 100%; padding: 12px; margin: 10px 0; background: #0a0a0a; color: #fff; border: 1px solid #6C63FF; border-radius: 8px; }
        .login-form button { width: 100%; padding: 12px; background: linear-gradient(135deg, #6C63FF, #FF6B6B); color: #fff; border: none; border-radius: 8px; cursor: pointer; font-weight: 700; }
        .admin-panel h2, .admin-panel h3 { color: #6C63FF; }
        .info-box { background: rgba(108, 99, 255, 0.1); border: 1px solid #6C63FF; padding: 15px; border-radius: 8px; margin: 10px 0; }
        .info-box small { color: #aaa; }
    </style>
</head>
<body>
    <?php if(!isset(\['admin'])): ?>
    <div class="login-form">
        <h2>🔐 ورود به پنل مدیریت</h2>
        <p style="text-align:center; color:#aaa;">Majed Mansouri</p>
        <div class="info-box" style="text-align:center; margin-bottom:20px;">
            <small style="color:#6C63FF;">نام کاربری: majed | رمز: majed123</small>
        </div>
        <form method="post">
            <input type="text" name="user" placeholder="نام کاربری" required>
            <input type="password" name="pass" placeholder="رمز عبور" required>
            <button type="submit" name="login">ورود</button>
        </form>
    </div>
    <?php else: ?>
    <div class="admin-panel">
        <div style="display:flex;justify-content:space-between;align-items:center;">
            <h2>📁 مدیریت پروژه‌ها</h2>
            <a href="?logout" style="color:#FF6B6B;text-decoration:none;">🚪 خروج</a>
        </div>
        
        <h3>➕ افزودن پروژه جدید</h3>
        <form method="post" enctype="multipart/form-data">
            <input type="text" name="title" placeholder="عنوان پروژه" required>
            <textarea name="description" placeholder="توضیحات پروژه" rows="3"></textarea>
            <input type="url" name="link" placeholder="لینک پروژه (مثلاً https://...)">
            <input type="file" name="image" accept="image/*" required>
            <button type="submit" name="add_project">افزودن پروژه</button>
        </form>
        
        <h3>📋 لیست پروژه‌ها</h3>
        <?php if(count(\) == 0): ?>
            <div class="info-box" style="text-align:center;">
                <small>هیچ پروژه‌ای ثبت نشده است. اولین پروژه خود را اضافه کنید!</small>
            </div>
        <?php else: ?>
            <?php foreach(\ as \): ?>
            <div class="project-item">
                <div>
                    <strong style="color:#fff;"><?= htmlspecialchars(\['title']) ?></strong>
                    <small style="color:#aaa;display:block;"><?= htmlspecialchars(substr(\['description'], 0, 50)) ?>...</small>
                </div>
                <a href="?delete=<?= \['id'] ?>" style="color:#FF6B6B;text-decoration:none;font-size:20px;" onclick="return confirm('آیا مطمئنی می‌خوای این پروژه رو حذف کنی؟')">🗑️</a>
            </div>
            <?php endforeach; ?>
        <?php endif; ?>
    </div>
    <?php endif; ?>
</body>
</html>
