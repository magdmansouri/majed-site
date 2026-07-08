<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>تست تقویم شمسی</title>
    <!-- ===== استفاده از CDN جایگزین ===== -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/persian-datepicker@1.2.0/dist/css/persian-datepicker.min.css">
    <script src="https://cdn.jsdelivr.net/npm/persian-date@1.1.0/dist/persian-date.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/persian-datepicker@1.2.0/dist/js/persian-datepicker.min.js"></script>
</head>
<body>
    <h3>🧪 تست تقویم شمسی (CDN)</h3>
    <input type="text" id="datepicker" placeholder="انتخاب تاریخ" style="padding:12px;font-size:16px;width:280px;border-radius:8px;border:1px solid #c8a862;background:#1a1a1a;color:#fff;cursor:pointer;">
    
    <p id="status" style="margin-top:20px;font-weight:bold;"></p>
    
    <script>
        document.addEventListener('DOMContentLoaded', function() {
            const status = document.getElementById('status');
            
            console.log('persianDate:', typeof persianDate);
            console.log('persianDatepicker:', typeof persianDatepicker);
            
            if (typeof persianDatepicker !== 'undefined') {
                new persianDatepicker(document.getElementById('datepicker'), {
                    format: 'YYYY/MM/DD',
                    autoClose: true,
                    initialValue: false
                });
                status.innerHTML = '✅ تقویم شمسی با موفقیت بارگذاری شد!';
                status.style.color = '#4ade80';
            } else {
                status.innerHTML = '❌ کتابخانه تقویم بارگذاری نشد!<br><span style="font-size:13px;">سعی کن از مسیر CDN استفاده کنی</span>';
                status.style.color = '#f87171';
            }
        });
    </script>
</body>
</html>