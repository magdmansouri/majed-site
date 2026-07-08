<?php
if (\['REQUEST_METHOD'] == 'POST') {
    \ = \['name'];
    \ = \['email'];
    \ = \['message'];
    
    \ = "majed@example.com";
    \ = "پیام جدید از سایت Majed Mansouri";
    \ = "نام: \\nایمیل: \\nپیام:\n\";
    \ = "From: \\r\n";
    \ .= "Reply-To: \\r\n";
    \ .= "Content-Type: text/plain; charset=UTF-8\r\n";
    
    if (mail(\, \, \, \)) {
        echo "<div style='text-align:center;padding:50px;color:green;font-size:24px;'>✅ پیام شما با موفقیت ارسال شد!</div>";
    } else {
        echo "<div style='text-align:center;padding:50px;color:red;font-size:24px;'>❌ ارسال ناموفق بود! (در لوکال هاست ممکنه کار نکنه)</div>";
    }
}
?>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta http-equiv="refresh" content="3;url=index.php">
    <style>
        body { font-family: Vazirmatn, sans-serif; background: #0a0a0a; color: #fff; text-align:center; padding:50px; }
    </style>
</head>
<body>
</body>
</html>
