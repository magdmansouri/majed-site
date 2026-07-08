@echo off
echo ========================================
echo  Creating Lowfuzion PHP Project Structure
echo ========================================
echo.

REM ایجاد پوشه‌های اصلی
mkdir config 2>nul
mkdir controllers 2>nul
mkdir database 2>nul
mkdir includes 2>nul
mkdir models 2>nul
mkdir routes 2>nul
mkdir uploads 2>nul
mkdir uploads\gallery 2>nul
mkdir uploads\packages 2>nul
mkdir views 2>nul
mkdir views\partials 2>nul
mkdir assets 2>nul
mkdir assets\css 2>nul
mkdir assets\js 2>nul
mkdir assets\images 2>nul
mkdir logs 2>nul

echo [OK] Directories created.
echo.

REM ============================================
REM 1. فایل config/config.php
REM ============================================
echo Creating config/config.php ...
(
echo ^<?php
echo // config/config.php
echo // تنظیمات اصلی پروژه
echo.
echo // نمایش همه خطاها در محیط توسعه
echo error_reporting^(E_ALL^);
echo ini_set^('display_errors', 1^);
echo.
echo // تنظیمات سایت
echo define^('SITE_NAME', 'Lowfuzion'^);
echo define^('SITE_URL', 'http://localhost/lowfuzion'^);
echo define^('SITE_DESCRIPTION', 'Lowfuzion — based on Earth. Book portrait, and brand photography sessions.'^);
echo.
echo // تنظیمات مسیرها
echo define^('BASE_PATH', dirname^(__DIR__^)^);
echo define^('VIEWS_PATH', BASE_PATH . '/views'^);
echo define^('PARTIALS_PATH', VIEWS_PATH . '/partials'^);
echo define^('CONTROLLERS_PATH', BASE_PATH . '/controllers'^);
echo define^('MODELS_PATH', BASE_PATH . '/models'^);
echo define^('ASSETS_PATH', BASE_PATH . '/assets'^);
echo define^('UPLOADS_PATH', BASE_PATH . '/uploads'^);
echo.
echo // تنظیمات Session
echo ini_set^('session.cookie_httponly', 1^);
echo ini_set^('session.use_only_cookies', 1^);
echo ini_set^('session.cookie_secure', 0^);
echo ini_set^('session.cookie_samesite', 'Lax'^);
echo ini_set^('session.gc_maxlifetime', 86400^);
echo session_set_cookie_params^([
echo     'lifetime' =^> 86400,
echo     'path' =^> '/',
echo     'domain' =^> '',
echo     'secure' =^> false,
echo     'httponly' =^> true,
echo     'samesite' =^> 'Lax'
echo ]^);
echo.
echo if ^(session_status^(^) === PHP_SESSION_NONE^) {
echo     session_start^(^);
echo }
echo.
echo // تنظیمات زمان
echo date_default_timezone_set^('Asia/Tehran'^);
echo.
echo // تنظیمات دیتابیس
echo define^('DB_HOST', 'localhost'^);
echo define^('DB_NAME', 'lowfuzion_db'^);
echo define^('DB_USER', 'root'^);
echo define^('DB_PASS', ''^);
echo define^('DB_CHARSET', 'utf8mb4'^);
echo ?^>
) > config\config.php
echo [OK] config/config.php created.

REM ============================================
REM 2. فایل includes/security.php
REM ============================================
echo Creating includes/security.php ...
(
echo ^<?php
echo // includes/security.php
echo // توابع امنیتی
echo.
echo function h^(^$string^) {
echo     return htmlspecialchars^(^$string, ENT_QUOTES ^| ENT_HTML5, 'UTF-8'^);
echo }
echo.
echo function h_json^(^$data^) {
echo     return json_encode^(^$data, JSON_HEX_TAG ^| JSON_HEX_AMP ^| JSON_HEX_APOS ^| JSON_HEX_QUOT ^| JSON_UNESCAPED_UNICODE^);
echo }
echo.
echo function generate_csrf_token^(^) {
echo     if ^(empty^(^$_SESSION['csrf_token']^)^) {
echo         ^$_SESSION['csrf_token'] = bin2hex^(random_bytes^(32^)^);
echo     }
echo     return ^$_SESSION['csrf_token'];
echo }
echo.
echo function verify_csrf_token^(^$token^) {
echo     if ^(!isset^(^$_SESSION['csrf_token']^) ^|| ^$token !== ^$_SESSION['csrf_token']^) {
echo         return false;
echo     }
echo     return true;
echo }
echo.
echo function csrf_field^(^) {
echo     ^$token = generate_csrf_token^(^);
echo     return '<input type="hidden" name="csrf_token" value="' . ^$token . '"^>';
echo }
echo.
echo function sanitize_input^(^$data^) {
echo     if ^(is_array^(^$data^)^) {
echo         return array_map^('sanitize_input', ^$data^);
echo     }
echo     return trim^(htmlspecialchars^(^$data, ENT_QUOTES ^| ENT_HTML5, 'UTF-8'^)^);
echo }
echo.
echo function validate_email^(^$email^) {
echo     return filter_var^(^$email, FILTER_VALIDATE_EMAIL^) !== false;
echo }
echo.
echo function validate_phone^(^$phone^) {
echo     ^$phone = preg_replace^('/[^0-9]/', '', ^$phone^);
echo     return preg_match^('/^09[0-9]{9}$/', ^$phone^) === 1;
echo }
echo.
echo function rate_limit^(^$key, ^$limit = 10, ^$time = 60^) {
echo     ^$storage = ^$_SESSION['rate_limit'] ^?? [];
echo     ^$now = time^(^);
echo     if ^(!isset^(^$storage[^$key]^)^) {
echo         ^$storage[^$key] = ['count' =^> 1, 'first' =^> ^$now];
echo         ^$_SESSION['rate_limit'] = ^$storage;
echo         return true;
echo     }
echo     if ^(^$now - ^$storage[^$key]['first'] ^> ^$time^) {
echo         ^$storage[^$key] = ['count' =^> 1, 'first' =^> ^$now];
echo         ^$_SESSION['rate_limit'] = ^$storage;
echo         return true;
echo     }
echo     if ^(^$storage[^$key]['count'] ^>= ^$limit^) {
echo         return false;
echo     }
echo     ^$storage[^$key]['count']++;
echo     ^$_SESSION['rate_limit'] = ^$storage;
echo     return true;
echo }
echo.
echo function hash_password^(^$password^) {
echo     return password_hash^(^$password, PASSWORD_ARGON2ID, [
echo         'memory_cost' =^> 65536,
echo         'time_cost' =^> 4,
echo         'threads' =^> 3
echo     ]^);
echo }
echo.
echo function verify_password^(^$password, ^$hash^) {
echo     return password_verify^(^$password, ^$hash^);
echo }
echo.
echo function generate_uuid^(^) {
echo     ^$data = random_bytes^(16^);
echo     ^$data[6] = chr^(ord^(^$data[6]^) ^& 0x0f ^| 0x40^);
echo     ^$data[8] = chr^(ord^(^$data[8]^) ^& 0x3f ^| 0x80^);
echo     return vsprintf^('%s%s-%s-%s-%s-%s%s%s', str_split^(bin2hex^(^$data^), 4^)^);
echo }
echo.
echo function log_error^(^$message, ^$data = null^) {
echo     ^$log = date^('Y-m-d H:i:s'^) . ' - ' . ^$message;
echo     if ^(^$data !== null^) {
echo         ^$log .= ' - ' . print_r^(^$data, true^);
echo     }
echo     ^$log .= PHP_EOL;
echo     ^$logFile = BASE_PATH . '/logs/error.log';
echo     ^$logDir = dirname^(^$logFile^);
echo     if ^(!is_dir^(^$logDir^)^) {
echo         mkdir^(^$logDir, 0755, true^);
echo     }
echo     error_log^(^$log, 3, ^$logFile^);
echo }
echo.
echo function set_security_headers^(^) {
echo     header^('X-Frame-Options: DENY'^);
echo     header^('X-Content-Type-Options: nosniff'^);
echo     header^('X-XSS-Protection: 1; mode=block'^);
echo     header^('Referrer-Policy: strict-origin-when-cross-origin'^);
echo     header^("Content-Security-Policy: default-src 'self'; script-src 'self' 'unsafe-inline' 'unsafe-eval'; style-src 'self' 'unsafe-inline'; img-src 'self' data: https:; font-src 'self' data:; connect-src 'self';"^);
echo }
echo ?^>
) > includes\security.php
echo [OK] includes/security.php created.

REM ============================================
REM 3. فایل includes/functions.php
REM ============================================
echo Creating includes/functions.php ...
(
echo ^<?php
echo // includes/functions.php
echo // توابع کمکی عمومی
echo.
echo function render^(^$view, ^$data = []^) {
echo     extract^(^$data^);
echo     ^$viewFile = VIEWS_PATH . '/' . ^$view . '.php';
echo     if ^(file_exists^(^$viewFile^)^) {
echo         ob_start^(^);
echo         include ^$viewFile;
echo         return ob_get_clean^(^);
echo     }
echo     throw new Exception^("View not found: {^$view}"^);
echo }
echo.
echo function render_partial^(^$partial, ^$data = []^) {
echo     extract^(^$data^);
echo     ^$partialFile = PARTIALS_PATH . '/' . ^$partial . '.php';
echo     if ^(file_exists^(^$partialFile^)^) {
echo         ob_start^(^);
echo         include ^$partialFile;
echo         return ob_get_clean^(^);
echo     }
echo     return '';
echo }
echo.
echo function asset^(^$path^) {
echo     return SITE_URL . '/assets/' . ltrim^(^$path, '/'^);
echo }
echo.
echo function image^(^$path^) {
echo     return SITE_URL . '/assets/images/' . ltrim^(^$path, '/'^);
echo }
echo.
echo function url^(^$path = ''^) {
echo     return SITE_URL . '/' . ltrim^(^$path, '/'^);
echo }
echo.
echo function redirect^(^$path = ''^) {
echo     header^('Location: ' . url^(^$path^)^);
echo     exit;
echo }
echo.
echo function cn^(...^$classes^) {
echo     ^$result = [];
echo     foreach ^(^$classes as ^$class^) {
echo         if ^(is_array^(^$class^)^) {
echo             foreach ^(^$class as ^$key =^> ^$value^) {
echo                 if ^(^$value^) {
echo                     ^$result[] = ^$key;
echo                 }
echo             }
echo         } else if ^(is_string^(^$class^) ^&^& !empty^(^$class^)^) {
echo             ^$result[] = ^$class;
echo         }
echo     }
echo     return implode^(' ', array_unique^(^$result^)^);
echo }
echo.
echo function cva^(^$base, ^$variants = [], ^$defaults = []^) {
echo     return function^(^$props = []^) use ^(^$base, ^$variants, ^$defaults^) {
echo         ^$classes = [^$base];
echo         foreach ^(^$variants as ^$key =^> ^$variant^) {
echo             ^$value = ^$props[^$key] ^?? ^$defaults[^$key] ^?? null;
echo             if ^(^$value ^&^& isset^(^$variant[^$value]^)^) {
echo                 ^$classes[] = ^$variant[^$value];
echo             }
echo         }
echo         return implode^(' ', array_unique^(^$classes^)^);
echo     };
echo }
echo.
echo function is_logged_in^(^) {
echo     return isset^(^$_SESSION['user_id']^) ^&^& !empty^(^$_SESSION['user_id']^);
echo }
echo.
echo function get_current_user^(^) {
echo     if ^(is_logged_in^(^)^) {
echo         return [
echo             'id' =^> ^$_SESSION['user_id'],
echo             'username' =^> ^$_SESSION['username'] ^?? '',
echo             'email' =^> ^$_SESSION['email'] ^?? '',
echo             'role' =^> ^$_SESSION['role'] ^?? 'user'
echo         ];
echo     }
echo     return null;
echo }
echo.
echo function flash_message^(^$key, ^$message = null^) {
echo     if ^(^$message !== null^) {
echo         ^$_SESSION['flash_' . ^$key] = ^$message;
echo     } else {
echo         if ^(isset^(^$_SESSION['flash_' . ^$key]^)^) {
echo             ^$msg = ^$_SESSION['flash_' . ^$key];
echo             unset^(^$_SESSION['flash_' . ^$key]^);
echo             return ^$msg;
echo         }
echo         return null;
echo     }
echo }
echo.
echo function truncate^(^$text, ^$length = 100, ^$suffix = '...'^) {
echo     if ^(mb_strlen^(^$text^) <= ^$length^) {
echo         return ^$text;
echo     }
echo     return mb_substr^(^$text, 0, ^$length^) . ^$suffix;
echo }
echo.
echo function format_date^(^$date, ^$format = 'Y-m-d H:i:s'^) {
echo     ^$timestamp = is_string^(^$date^) ? strtotime^(^$date^) : ^$date;
echo     return date^(^$format, ^$timestamp^);
echo }
echo.
echo function get_client_ip^(^) {
echo     ^$ipaddress = '';
echo     if ^(isset^(^$_SERVER['HTTP_CLIENT_IP']^)^)
echo         ^$ipaddress = ^$_SERVER['HTTP_CLIENT_IP'];
echo     else if^(isset^(^$_SERVER['HTTP_X_FORWARDED_FOR']^)^)
echo         ^$ipaddress = ^$_SERVER['HTTP_X_FORWARDED_FOR'];
echo     else if^(isset^(^$_SERVER['HTTP_X_FORWARDED']^)^)
echo         ^$ipaddress = ^$_SERVER['HTTP_X_FORWARDED'];
echo     else if^(isset^(^$_SERVER['HTTP_FORWARDED_FOR']^)^)
echo         ^$ipaddress = ^$_SERVER['HTTP_FORWARDED_FOR'];
echo     else if^(isset^(^$_SERVER['HTTP_FORWARDED']^)^)
echo         ^$ipaddress = ^$_SERVER['HTTP_FORWARDED'];
echo     else if^(isset^(^$_SERVER['REMOTE_ADDR']^)^)
echo         ^$ipaddress = ^$_SERVER['REMOTE_ADDR'];
echo     else
echo         ^$ipaddress = 'UNKNOWN';
echo     return ^$ipaddress;
echo }
echo.
echo function is_ajax^(^) {
echo     return isset^(^$_SERVER['HTTP_X_REQUESTED_WITH']^) ^&^& 
echo            strtolower^(^$_SERVER['HTTP_X_REQUESTED_WITH']^) === 'xmlhttprequest';
echo }
echo.
echo function json_response^(^$data, ^$status = 200^) {
echo     http_response_code^(^$status^);
echo     header^('Content-Type: application/json; charset=utf-8'^);
echo     echo json_encode^(^$data^);
echo     exit;
echo }
echo ?^>
) > includes\functions.php
echo [OK] includes/functions.php created.

REM ============================================
REM 4. فایل config/database.php
REM ============================================
echo Creating config/database.php ...
(
echo ^<?php
echo // config/database.php
echo // کانکشن دیتابیس با PDO
echo.
echo class Database {
echo     private static ^$instance = null;
echo     private ^$connection;
echo     
echo     private function __construct^(^) {
echo         try {
echo             ^$dsn = "mysql:host=" . DB_HOST . ";dbname=" . DB_NAME . ";charset=" . DB_CHARSET;
echo             ^$options = [
echo                 PDO::ATTR_ERRMODE =^> PDO::ERRMODE_EXCEPTION,
echo                 PDO::ATTR_DEFAULT_FETCH_MODE =^> PDO::FETCH_ASSOC,
echo                 PDO::ATTR_EMULATE_PREPARES =^> false,
echo                 PDO::ATTR_PERSISTENT =^> true,
echo                 PDO::MYSQL_ATTR_INIT_COMMAND =^> "SET NAMES " . DB_CHARSET . " COLLATE utf8mb4_unicode_ci"
echo             ];
echo             ^$this-^>connection = new PDO^(^$dsn, DB_USER, DB_PASS, ^$options^);
echo         } catch ^(PDOException ^$e^) {
echo             log_error^('Database connection failed', ^$e-^>getMessage^(^)^);
echo             throw new Exception^('Database connection failed: ' . ^$e-^>getMessage^(^)^);
echo         }
echo     }
echo     
echo     public static function getInstance^(^) {
echo         if ^(self::^$instance === null^) {
echo             self::^$instance = new self^(^);
echo         }
echo         return self::^$instance;
echo     }
echo     
echo     public function getConnection^(^) {
echo         return ^$this-^>connection;
echo     }
echo     
echo     public function query^(^$sql, ^$params = []^) {
echo         try {
echo             ^$stmt = ^$this-^>connection-^>prepare^(^$sql^);
echo             ^$stmt-^>execute^(^$params^);
echo             return ^$stmt;
echo         } catch ^(PDOException ^$e^) {
echo             log_error^('Query failed', ['sql' =^> ^$sql, 'params' =^> ^$params, 'error' =^> ^$e-^>getMessage^(^)^]^);
echo             throw ^$e;
echo         }
echo     }
echo     
echo     public function fetchOne^(^$sql, ^$params = []^) {
echo         ^$stmt = ^$this-^>query^(^$sql, ^$params^);
echo         return ^$stmt-^>fetch^(^);
echo     }
echo     
echo     public function fetchAll^(^$sql, ^$params = []^) {
echo         ^$stmt = ^$this-^>query^(^$sql, ^$params^);
echo         return ^$stmt-^>fetchAll^(^);
echo     }
echo     
echo     public function fetchColumn^(^$sql, ^$params = []^) {
echo         ^$stmt = ^$this-^>query^(^$sql, ^$params^);
echo         return ^$stmt-^>fetchColumn^(^);
echo     }
echo     
echo     public function insert^(^$table, ^$data^) {
echo         ^$columns = array_keys^(^$data^);
echo         ^$placeholders = array_fill^(0, count^(^$columns^), '?'^);
echo         ^$sql = "INSERT INTO {^$table} (" . implode^(', ', ^$columns^) . ") 
echo                 VALUES (" . implode^(', ', ^$placeholders^) . ")";
echo         ^$this-^>query^(^$sql, array_values^(^$data^)^);
echo         return ^$this-^>connection-^>lastInsertId^(^);
echo     }
echo     
echo     public function update^(^$table, ^$data, ^$where, ^$whereParams = []^) {
echo         ^$sets = [];
echo         foreach ^(array_keys^(^$data^) as ^$column^) {
echo             ^$sets[] = "{^$column} = ?";
echo         }
echo         ^$sql = "UPDATE {^$table} SET " . implode^(', ', ^$sets^) . " WHERE {^$where}";
echo         ^$params = array_merge^(array_values^(^$data^), ^$whereParams^);
echo         ^$this-^>query^(^$sql, ^$params^);
echo         return ^$this-^>connection-^>rowCount^(^);
echo     }
echo     
echo     public function delete^(^$table, ^$where, ^$params = []^) {
echo         ^$sql = "DELETE FROM {^$table} WHERE {^$where}";
echo         ^$this-^>query^(^$sql, ^$params^);
echo         return ^$this-^>connection-^>rowCount^(^);
echo     }
echo     
echo     public function beginTransaction^(^) {
echo         return ^$this-^>connection-^>beginTransaction^(^);
echo     }
echo     
echo     public function commit^(^) {
echo         return ^$this-^>connection-^>commit^(^);
echo     }
echo     
echo     public function rollback^(^) {
echo         return ^$this-^>connection-^>rollback^(^);
echo     }
echo }
echo.
echo function db^(^) {
echo     return Database::getInstance^(^);
echo }
echo ?^>
) > config\database.php
echo [OK] config/database.php created.

REM ============================================
REM 5. فایل models/SiteContent.php
REM ============================================
echo Creating models/SiteContent.php ...
(
echo ^<?php
echo // models/SiteContent.php
echo // مدل محتوای سایت
echo.
echo class SiteContent {
echo     private ^$db;
echo     
echo     public function __construct^(^) {
echo         ^$this-^>db = db^(^);
echo     }
echo     
echo     public function get^(^$key^) {
echo         ^$result = ^$this-^>db-^>fetchOne^(
echo             "SELECT value FROM site_contents WHERE `key` = ?",
echo             [^$key]
echo         ^);
echo         return ^$result ? ^$result['value'] : null;
echo     }
echo     
echo     public function getMultiple^(^$keys^) {
echo         if ^(empty^(^$keys^)^) {
echo             return [];
echo         }
echo         ^$placeholders = implode^(', ', array_fill^(0, count^(^$keys^), '?'^)^);
echo         ^$results = ^$this-^>db-^>fetchAll^(
echo             "SELECT `key`, value FROM site_contents WHERE `key` IN ({^$placeholders})",
echo             ^$keys
echo         ^);
echo         ^$data = [];
echo         foreach ^(^$results as ^$row^) {
echo             ^$data[^$row['key']] = ^$row['value'];
echo         }
echo         return ^$data;
echo     }
echo     
echo     public function getAll^(^) {
echo         ^$results = ^$this-^>db-^>fetchAll^("SELECT `key`, value FROM site_contents"^);
echo         ^$data = [];
echo         foreach ^(^$results as ^$row^) {
echo             ^$data[^$row['key']] = ^$row['value'];
echo         }
echo         return ^$data;
echo     }
echo     
echo     public function set^(^$key, ^$value^) {
echo         ^$exists = ^$this-^>db-^>fetchColumn^(
echo             "SELECT COUNT(*) FROM site_contents WHERE `key` = ?",
echo             [^$key]
echo         ^);
echo         if ^(^$exists^) {
echo             return ^$this-^>db-^>update^(
echo                 'site_contents',
echo                 ['value' =^> ^$value],
echo                 '`key` = ?',
echo                 [^$key]
echo             ^);
echo         } else {
echo             return ^$this-^>db-^>insert^('site_contents', [
echo                 'key' =^> ^$key,
echo                 'value' =^> ^$value
echo             ]^);
echo         }
echo     }
echo     
echo     public function delete^(^$key^) {
echo         return ^$this-^>db-^>delete^('site_contents', '`key` = ?', [^$key]^);
echo     }
echo     
echo     public function setMultiple^(^$data^) {
echo         ^$this-^>db-^>beginTransaction^(^);
echo         try {
echo             foreach ^(^$data as ^$key =^> ^$value^) {
echo                 ^$this-^>set^(^$key, ^$value^);
echo             }
echo             ^$this-^>db-^>commit^(^);
echo             return true;
echo         } catch ^(Exception ^$e^) {
echo             ^$this-^>db-^>rollback^(^);
echo             log_error^('Failed to set multiple content', ^$e-^>getMessage^(^)^);
echo             return false;
echo         }
echo     }
echo }
echo ?^>
) > models\SiteContent.php
echo [OK] models/SiteContent.php created.

REM ============================================
REM 6. فایل models/GalleryImage.php
REM ============================================
echo Creating models/GalleryImage.php ...
(
echo ^<?php
echo // models/GalleryImage.php
echo // مدل تصاویر گالری
echo.
echo class GalleryImage {
echo     private ^$db;
echo     
echo     public function __construct^(^) {
echo         ^$this-^>db = db^(^);
echo     }
echo     
echo     public function getAll^(^$limit = null^) {
echo         ^$sql = "SELECT * FROM gallery_images ORDER BY `order` ASC, created_at DESC";
echo         if ^(^$limit !== null^) {
echo             ^$sql .= " LIMIT " . intval^(^$limit^);
echo         }
echo         return ^$this-^>db-^>fetchAll^(^$sql^);
echo     }
echo     
echo     public function getByCategory^(^$category, ^$limit = null^) {
echo         ^$sql = "SELECT * FROM gallery_images WHERE category = ? ORDER BY `order` ASC, created_at DESC";
echo         if ^(^$limit !== null^) {
echo             ^$sql .= " LIMIT " . intval^(^$limit^);
echo         }
echo         return ^$this-^>db-^>fetchAll^(^$sql, [^$category]^);
echo     }
echo     
echo     public function getById^(^$id^) {
echo         return ^$this-^>db-^>fetchOne^(
echo             "SELECT * FROM gallery_images WHERE id = ?",
echo             [^$id]
echo         ^);
echo     }
echo     
echo     public function create^(^$data^) {
echo         ^$data['id'] = generate_uuid^(^);
echo         return ^$this-^>db-^>insert^('gallery_images', ^$data^);
echo     }
echo     
echo     public function update^(^$id, ^$data^) {
echo         return ^$this-^>db-^>update^(
echo             'gallery_images',
echo             ^$data,
echo             'id = ?',
echo             [^$id]
echo         ^);
echo     }
echo     
echo     public function delete^(^$id^) {
echo         return ^$this-^>db-^>delete^('gallery_images', 'id = ?', [^$id]^);
echo     }
echo     
echo     public function getFeatured^(^$limit = 4^) {
echo         ^$sql = "SELECT * FROM gallery_images WHERE category != 'hidden' ORDER BY `order` ASC, created_at DESC LIMIT ?";
echo         return ^$this-^>db-^>fetchAll^(^$sql, [^$limit]^);
echo     }
echo     
echo     public function getCategories^(^) {
echo         ^$results = ^$this-^>db-^>fetchAll^(
echo             "SELECT DISTINCT category FROM gallery_images WHERE category != 'hidden' ORDER BY category"
echo         ^);
echo         return array_column^(^$results, 'category'^);
echo     }
echo     
echo     public function updateOrder^(^$id, ^$order^) {
echo         return ^$this-^>db-^>update^(
echo             'gallery_images',
echo             ['order' =^> ^$order],
echo             'id = ?',
echo             [^$id]
echo         ^);
echo     }
echo }
echo ?^>
) > models\GalleryImage.php
echo [OK] models/GalleryImage.php created.

REM ============================================
REM 7. فایل models/Booking.php
REM ============================================
echo Creating models/Booking.php ...
(
echo ^<?php
echo // models/Booking.php
echo // مدل رزرو
echo.
echo class Booking {
echo     private ^$db;
echo     
echo     public function __construct^(^) {
echo         ^$this-^>db = db^(^);
echo     }
echo     
echo     public function getAll^(^$limit = null, ^$offset = 0^) {
echo         ^$sql = "SELECT * FROM bookings ORDER BY created_at DESC";
echo         if ^(^$limit !== null^) {
echo             ^$sql .= " LIMIT " . intval^(^$offset^) . ", " . intval^(^$limit^);
echo         }
echo         return ^$this-^>db-^>fetchAll^(^$sql^);
echo     }
echo     
echo     public function getById^(^$id^) {
echo         return ^$this-^>db-^>fetchOne^(
echo             "SELECT * FROM bookings WHERE id = ?",
echo             [^$id]
echo         ^);
echo     }
echo     
echo     public function getByStatus^(^$status, ^$limit = null^) {
echo         ^$sql = "SELECT * FROM bookings WHERE status = ? ORDER BY created_at DESC";
echo         if ^(^$limit !== null^) {
echo             ^$sql .= " LIMIT " . intval^(^$limit^);
echo         }
echo         return ^$this-^>db-^>fetchAll^(^$sql, [^$status]^);
echo     }
echo     
echo     public function getByDate^(^$date, ^$limit = null^) {
echo         ^$sql = "SELECT * FROM bookings WHERE gregorian_date = ? ORDER BY time ASC";
echo         if ^(^$limit !== null^) {
echo             ^$sql .= " LIMIT " . intval^(^$limit^);
echo         }
echo         return ^$this-^>db-^>fetchAll^(^$sql, [^$date]^);
echo     }
echo     
echo     public function create^(^$data^) {
echo         ^$data['id'] = generate_uuid^(^);
echo         ^$data['status'] = 'PENDING';
echo         ^$data['created_at'] = date^('Y-m-d H:i:s'^);
echo         return ^$this-^>db-^>insert^('bookings', ^$data^);
echo     }
echo     
echo     public function update^(^$id, ^$data^) {
echo         return ^$this-^>db-^>update^(
echo             'bookings',
echo             ^$data,
echo             'id = ?',
echo             [^$id]
echo         ^);
echo     }
echo     
echo     public function updateStatus^(^$id, ^$status^) {
echo         return ^$this-^>db-^>update^(
echo             'bookings',
echo             ['status' =^> ^$status],
echo             'id = ?',
echo             [^$id]
echo         ^);
echo     }
echo     
echo     public function delete^(^$id^) {
echo         return ^$this-^>db-^>delete^('bookings', 'id = ?', [^$id]^);
echo     }
echo     
echo     public function count^(^) {
echo         return ^$this-^>db-^>fetchColumn^("SELECT COUNT(*) FROM bookings"^);
echo     }
echo     
echo     public function countByStatus^(^$status^) {
echo         return ^$this-^>db-^>fetchColumn^(
echo             "SELECT COUNT(*) FROM bookings WHERE status = ?",
echo             [^$status]
echo         ^);
echo     }
echo     
echo     public function getAvailableTimes^(^$date, ^$packageId = null^) {
echo         // دریافت زمان‌های رزرو شده در یک تاریخ
echo         ^$booked = ^$this-^>db-^>fetchAll^(
echo             "SELECT time FROM bookings WHERE gregorian_date = ? AND status != 'CANCELLED'",
echo             [^$date]
echo         ^);
echo         ^$bookedTimes = array_column^(^$booked, 'time'^);
echo         
echo         // زمان‌های موجود (مثلاً ۹:۰۰ تا ۲۰:۰۰ با فواصل ۳۰ دقیقه)
echo         ^$available = [];
echo         for ^(^$i = 9; ^$i <= 20; ^$i++^) {
echo             for ^(^$j = 0; ^$j < 60; ^$j += 30^) {
echo                 ^$time = sprintf^('%02d:%02d', ^$i, ^$j^);
echo                 if ^(!in_array^(^$time, ^$bookedTimes^)^) {
echo                     ^$available[] = ^$time;
echo                 }
echo             }
echo         }
echo         return ^$available;
echo     }
echo }
echo ?^>
) > models\Booking.php
echo [OK] models/Booking.php created.

REM ============================================
REM 8. فایل views/partials/header.php
REM ============================================
echo Creating views/partials/header.php ...
(
echo ^<!DOCTYPE html^>
echo ^<html lang="en" dir="ltr"^>
echo ^<head^>
echo     ^<meta charset="UTF-8"^>
echo     ^<meta name="viewport" content="width=device-width, initial-scale=1.0"^>
echo     ^<title^><?php echo isset^(^$page_title^) ? h^(^$page_title^) . ' | ' . SITE_NAME : SITE_NAME; ?^>^</title^>
echo     ^<meta name="description" content="<?php echo isset^(^$page_description^) ? h^(^$page_description^) : SITE_DESCRIPTION; ?^>"^>
echo     ^<link rel="preconnect" href="https://fonts.googleapis.com"^>
echo     ^<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin^>
echo     ^<link href="https://fonts.googleapis.com/css2?family=Vazirmatn:wght@100..900&display=swap" rel="stylesheet"^>
echo     ^<link href="https://fonts.googleapis.com/css2?family=JetBrains+Mono:wght@100..800&display=swap" rel="stylesheet"^>
echo     ^<link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:wght@300;400;500;600&display=swap" rel="stylesheet"^>
echo     ^<link href="https://fonts.googleapis.com/css2?family=Inter:wght@100..900&display=swap" rel="stylesheet"^>
echo     ^<link rel="stylesheet" href="<?php echo asset^('css/style.css'^); ?^>"^>
echo     ^<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css"^>
echo     ^<?php if ^(isset^(^$extra_css^)^): ?^>
echo         ^<?php foreach ^(^$extra_css as ^$css^): ?^>
echo             ^<link rel="stylesheet" href="<?php echo asset^('css/' . ^$css^); ?^>"^>
echo         ^<?php endforeach; ?^>
echo     ^<?php endif; ?^>
echo ^</head^>
echo ^<body class="min-h-screen flex flex-col antialiased"^>
) > views\partials\header.php
echo [OK] views/partials/header.php created.

REM ============================================
REM 9. فایل views/partials/footer.php
REM ============================================
echo Creating views/partials/footer.php ...
(
echo     ^<footer class="bg-(--color-noir) border-t border-(--color-champagne)/20 py-12"^>
echo         ^<div class="container mx-auto px-6"^>
echo             ^<div class="flex flex-col md:flex-row justify-between items-center"^>
echo                 ^<div class="mb-4 md:mb-0"^>
echo                     ^<p class="text-(--color-muted) text-sm"^>
echo                         ^&copy;^ <?php echo date^('Y'^); ?^> ^<?php echo SITE_NAME; ?^> — based on Earth.
echo                     ^</p^>
echo                 ^</div^>
echo                 ^<div class="flex space-x-6"^>
echo                     ^<a href="#" class="text-(--color-muted) hover:text-(--color-champagne) transition-colors"^>
echo                         ^<i class="fab fa-instagram"^>^</i^>
echo                     ^</a^>
echo                     ^<a href="#" class="text-(--color-muted) hover:text-(--color-champagne) transition-colors"^>
echo                         ^<i class="fab fa-youtube"^>^</i^>
echo                     ^</a^>
echo                     ^<a href="#" class="text-(--color-muted) hover:text-(--color-champagne) transition-colors"^>
echo                         ^<i class="fab fa-vimeo-v"^>^</i^>
echo                     ^</a^>
echo                 ^</div^>
echo             ^</div^>
echo         ^</div^>
echo     ^</footer^>
echo     ^<div id="toaster" class="fixed bottom-4 left-1/2 transform -translate-x-1/2 z-50 hidden"^>
echo         ^<div id="toast-message" class="bg-[#151413] text-[#f4f1ea] border border-[rgba(200,168,98,0.3)] rounded-lg px-6 py-3 shadow-lg max-w-md text-center"^>
echo         ^</div^>
echo     ^</div^>
echo     ^<script src="<?php echo asset^('js/main.js'^); ?^>"^>^</script^>
echo     ^<?php if ^(isset^(^$extra_js^)^): ?^>
echo         ^<?php foreach ^(^$extra_js as ^$js^): ?^>
echo             ^<script src="<?php echo asset^('js/' . ^$js^); ?^>"^>^</script^>
echo         ^<?php endforeach; ?^>
echo     ^<?php endif; ?^>
echo     ^<?php if ^(isset^(^$page_js^)^): ?^>
echo         ^<script^><?php echo ^$page_js; ?^>^</script^>
echo     ^<?php endif; ?^>
echo ^</body^>
echo ^</html^>
) > views\partials\footer.php
echo [OK] views/partials/footer.php created.

REM ============================================
REM 10. فایل views/layout.php
REM ============================================
echo Creating views/layout.php ...
(
echo ^<?php
echo // views/layout.php
echo // فایل اصلی Layout
echo.
echo set_security_headers^(^);
echo if ^(session_status^(^) === PHP_SESSION_NONE^) {
echo     session_start^(^);
echo }
echo if ^(!isset^(^$page_title^)^) ^$page_title = SITE_NAME;
echo if ^(!isset^(^$page_description^)^) ^$page_description = SITE_DESCRIPTION;
echo if ^(!isset^(^$body_class^)^) ^$body_class = '';
echo ob_start^(^);
echo ?^>
echo ^<!DOCTYPE html^>
echo ^<html lang="en" dir="ltr" 
echo       class="font-vazir font-mono font-cormorant font-inter"^>
echo ^<head^>
echo     ^<meta charset="UTF-8"^>
echo     ^<meta name="viewport" content="width=device-width, initial-scale=1.0"^>
echo     ^<title^><?php echo h^(^$page_title^); ?^>^</title^>
echo     ^<meta name="description" content="<?php echo h^(^$page_description^); ?^>"^>
echo     ^<link rel="preconnect" href="https://fonts.googleapis.com"^>
echo     ^<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin^>
echo     ^<link href="https://fonts.googleapis.com/css2?family=Vazirmatn:wght@100..900&display=swap" rel="stylesheet"^>
echo     ^<link href="https://fonts.googleapis.com/css2?family=JetBrains+Mono:wght@100..800&display=swap" rel="stylesheet"^>
echo     ^<link href="https://fonts.googleapis.com/css2?family=Cormorant+Garamond:wght@300;400;500;600&display=swap" rel="stylesheet"^>
echo     ^<link href="https://fonts.googleapis.com/css2?family=Inter:wght@100..900&display=swap" rel="stylesheet"^>
echo     ^<link rel="stylesheet" href="<?php echo asset^('css/style.css'^); ?^>"^>
echo     ^<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css"^>
echo     ^<?php if ^(isset^(^$extra_css^)^): ?^>
echo         ^<?php foreach ^(^$extra_css as ^$css^): ?^>
echo             ^<link rel="stylesheet" href="<?php echo asset^('css/' . ^$css^); ?^>"^>
echo         ^<?php endforeach; ?^>
echo     ^<?php endif; ?^>
echo ^</head^>
echo ^<body class="min-h-screen flex flex-col antialiased <?php echo h^(^$body_class^); ?^>"^>
echo     ^<?php echo render_partial^('navbar', ['current_page' =^> ^$current_page ^?? '']^); ?^>
echo     ^<main class="flex-1"^>
echo         ^<?php echo ^$content ^?? ''; ?^>
echo     ^</main^>
echo     ^<?php echo render_partial^('footer'^); ?^>
echo     ^<div id="toaster" class="fixed bottom-4 left-1/2 transform -translate-x-1/2 z-50 hidden"^>
echo         ^<div id="toast-message" class="bg-[#151413] text-[#f4f1ea] border border-[rgba(200,168,98,0.3)] rounded-lg px-6 py-3 shadow-lg max-w-md text-center"^>
echo         ^</div^>
echo     ^</div^>
echo     ^<script src="<?php echo asset^('js/main.js'^); ?^>"^>^</script^>
echo     ^<?php if ^(isset^(^$extra_js^)^): ?^>
echo         ^<?php foreach ^(^$extra_js as ^$js^): ?^>
echo             ^<script src="<?php echo asset^('js/' . ^$js^); ?^>"^>^</script^>
echo         ^<?php endforeach; ?^>
echo     ^<?php endif; ?^>
echo     ^<?php if ^(isset^(^$page_js^)^): ?^>
echo         ^<script^><?php echo ^$page_js; ?^>^</script^>
echo     ^<?php endif; ?^>
echo ^</body^>
echo ^</html^>
) > views\layout.php
echo [OK] views/layout.php created.

REM ============================================
REM 11. فایل index.php (ورودی اصلی)
REM ============================================
echo Creating index.php ...
(
echo ^<?php
echo // index.php
echo // نقطه ورود اصلی پروژه
echo.
echo require_once __DIR__ . '/config/config.php';
echo require_once __DIR__ . '/includes/security.php';
echo require_once __DIR__ . '/includes/functions.php';
echo require_once __DIR__ . '/config/database.php';
echo.
echo // بارگذاری اتوماتیک مدل‌ها
echo spl_autoload_register^(function ^(^$className^) {
echo     ^$file = MODELS_PATH . '/' . ^$className . '.php';
echo     if ^(file_exists^(^$file^)^) {
echo         require_once ^$file;
echo     }
echo }^);
echo.
echo // مسیریابی ساده
echo ^$path = parse_url^(^$_SERVER['REQUEST_URI'], PHP_URL_PATH^);
echo ^$path = trim^(^$path, '/'^);
echo.
echo switch ^(^$path^) {
echo     case '':
echo     case 'home':
echo         require_once CONTROLLERS_PATH . '/HomeController.php';
echo         ^$controller = new HomeController^(^);
echo         ^$controller-^>index^(^);
echo         break;
echo     case 'booking':
echo         require_once CONTROLLERS_PATH . '/BookingController.php';
echo         ^$controller = new BookingController^(^);
echo         ^$controller-^>index^(^);
echo         break;
echo     case 'gallery':
echo         require_once CONTROLLERS_PATH . '/GalleryController.php';
echo         ^$controller = new GalleryController^(^);
echo         ^$controller-^>index^(^);
echo         break;
echo     case 'admin':
echo         require_once CONTROLLERS_PATH . '/AdminController.php';
echo         ^$controller = new AdminController^(^);
echo         ^$controller-^>index^(^);
echo         break;
echo     default:
echo         http_response_code^(404^);
echo         echo '404 - Page not found';
echo         break;
echo }
echo ?^>
) > index.php
echo [OK] index.php created.

REM ============================================
REM 12. فایل .htaccess
REM ============================================
echo Creating .htaccess ...
(
echo RewriteEngine On
echo.
echo # Redirect trailing slashes
echo RewriteCond %%{REQUEST_FILENAME} !-d
echo RewriteRule ^(.*)/$ /^$1 [L,R=301]
echo.
echo # Route all requests through index.php
echo RewriteCond %%{REQUEST_FILENAME} !-f
echo RewriteCond %%{REQUEST_FILENAME} !-d
echo RewriteRule ^(.*)$ index.php [QSA,L]
echo.
echo # Security headers
echo Header set X-Frame-Options "DENY"
echo Header set X-Content-Type-Options "nosniff"
echo Header set X-XSS-Protection "1; mode=block"
echo.
echo # Disable directory browsing
echo Options -Indexes
echo.
echo # Protect sensitive files
echo ^<FilesMatch "\.(env|json|config.js|md|gitignore|gitattributes|lock)$"^>
echo     Order allow,deny
echo     Deny from all
echo ^</FilesMatch^>
echo.
echo # Protect .htaccess itself
echo ^<Files ".ht*"^>
echo     Require all denied
echo ^</Files^>
) > .htaccess
echo [OK] .htaccess created.

REM ============================================
REM 13. فایل assets/css/style.css (اولیه)
REM ============================================
echo Creating assets/css/style.css ...
(
echo /* ========================================
echo    Lowfuzion - Custom Styles
echo    ======================================== */
echo.
echo :root {
echo     --color-noir: #0a0a0a;
echo     --color-champagne: #c8a862;
echo     --color-ivory: #f4f1ea;
echo     --color-muted: #a0a0a0;
echo     --color-gold: #b8952e;
echo     --font-vazir: 'Vazirmatn', sans-serif;
echo     --font-mono: 'JetBrains Mono', monospace;
echo     --font-cormorant: 'Cormorant Garamond', serif;
echo     --font-inter: 'Inter', sans-serif;
echo }
echo.
echo /* Reset & Base */
echo * {
echo     margin: 0;
echo     padding: 0;
echo     box-sizing: border-box;
echo }
echo.
echo html {
echo     scroll-behavior: smooth;
echo }
echo.
echo body {
echo     background-color: var(--color-noir);
echo     color: var(--color-ivory);
echo     font-family: var(--font-inter);
echo     line-height: 1.6;
echo }
echo.
echo /* Utility Classes */
echo .font-serif {
echo     font-family: var(--font-cormorant);
echo }
echo .font-mono {
echo     font-family: var(--font-mono);
echo }
echo .label-mono {
echo     font-family: var(--font-mono);
echo     font-size: 0.7rem;
echo     letter-spacing: 0.15em;
echo     text-transform: uppercase;
echo     color: var(--color-muted);
echo }
echo.
echo .gold-divider {
echo     width: 40px;
echo     height: 1px;
echo     background: var(--color-champagne);
echo     margin: 0 auto;
echo }
echo.
echo /* Container */
echo .container {
echo     max-width: 1280px;
echo     margin: 0 auto;
echo }
echo.
echo /* Navbar */
echo .navbar {
echo     position: fixed;
echo     top: 0;
echo     left: 0;
echo     right: 0;
echo     z-index: 50;
echo     padding: 1rem 1.5rem;
echo     background: rgba^(10, 10, 10, 0.85^);
echo     backdrop-filter: blur^(12px^);
echo     border-bottom: 1px solid rgba^(200, 168, 98, 0.15^);
echo     transition: all 0.3s ease;
echo }
echo.
echo .navbar-scrolled {
echo     background: rgba^(10, 10, 10, 0.95^);
echo }
echo.
echo .navbar .container {
echo     display: flex;
echo     justify-content: space-between;
echo     align-items: center;
echo }
echo.
echo .navbar .logo {
echo     font-family: var(--font-cormorant);
echo     font-size: 1.5rem;
echo     font-weight: 300;
echo     color: var(--color-ivory);
echo     text-decoration: none;
echo     letter-spacing: 0.1em;
echo }
echo.
echo .navbar .logo span {
echo     color: var(--color-champagne);
echo }
echo.
echo .navbar .nav-links {
echo     display: flex;
echo     gap: 2rem;
echo     list-style: none;
echo }
echo.
echo .navbar .nav-links a {
echo     color: var(--color-muted);
echo     text-decoration: none;
echo     font-size: 0.8rem;
echo     letter-spacing: 0.1em;
echo     text-transform: uppercase;
echo     transition: color 0.3s ease;
echo }
echo.
echo .navbar .nav-links a:hover,
echo .navbar .nav-links a.active {
echo     color: var(--color-ivory);
echo }
echo.
echo /* Hero Section */
echo .hero {
echo     position: relative;
echo     height: 100vh;
echo     overflow: hidden;
echo     background: var(--color-noir);
echo }
echo.
echo .hero-video {
echo     position: absolute;
echo     inset: 0;
echo     width: 100%;
echo     height: 100%;
echo     object-fit: cover;
echo }
echo.
echo .hero-overlay {
echo     position: absolute;
echo     inset: 0;
echo     background: linear-gradient^(to bottom, rgba^(10,10,10,0.4^), rgba^(10,10,10,0.7^)^);
echo }
echo.
echo .hero-content {
echo     position: relative;
echo     z-index: 10;
echo     display: flex;
echo     flex-direction: column;
echo     align-items: center;
echo     justify-content: center;
echo     height: 100%;
echo     text-align: center;
echo     padding: 0 1.5rem;
echo }
echo.
echo .hero-content h1 {
echo     font-family: var(--font-cormorant);
echo     font-size: 3rem;
echo     font-weight: 300;
echo     line-height: 1.15;
echo     max-width: 56rem;
echo     margin-top: 1rem;
echo }
echo.
echo @media ^(min-width: 640px^) {
echo     .hero-content h1 {
echo         font-size: 4rem;
echo     }
echo }
echo.
echo @media ^(min-width: 1024px^) {
echo     .hero-content h1 {
echo         font-size: 4.5rem;
echo     }
echo }
echo.
echo .hero-content h1 span {
echo     color: var(--color-champagne);
echo }
echo.
echo .hero-content .subtitle {
echo     margin-top: 1.5rem;
echo     color: var(--color-muted);
echo     max-width: 28rem;
echo }
echo.
echo .hero-content .cta-button {
echo     margin-top: 2.5rem;
echo     font-family: var(--font-mono);
echo     font-size: 0.7rem;
echo     letter-spacing: 0.15em;
echo     text-transform: uppercase;
echo     border: 1px solid var(--color-champagne);
echo     border-radius: 9999px;
echo     padding: 0.75rem 2rem;
echo     color: var(--color-ivory);
echo     text-decoration: none;
echo     transition: all 0.3s ease;
echo }
echo.
echo .hero-content .cta-button:hover {
echo     background: var(--color-champagne);
echo     color: var(--color-noir);
echo }
echo.
echo /* Aperture Preloader */
echo .aperture-preloader {
echo     position: fixed;
echo     inset: 0;
echo     z-index: 9999;
echo     background: var(--color-noir);
echo     display: flex;
echo     align-items: center;
echo     justify-content: center;
echo     transition: opacity 1s ease, visibility 1s ease;
echo }
echo.
echo .aperture-preloader.hidden {
echo     opacity: 0;
echo     visibility: hidden;
echo }
echo.
echo .aperture-blades {
echo     width: 80px;
echo     height: 80px;
echo     position: relative;
echo     animation: aperture-spin 2s ease-in-out infinite;
echo }
echo.
echo .aperture-blade {
echo     position: absolute;
echo     inset: 0;
echo     width: 100%;
echo     height: 100%;
echo     border: 2px solid var(--color-champagne);
echo     border-radius: 50%;
echo     clip-path: polygon^(50% 50%, 0 0, 100% 0^);
echo     transform-origin: center;
echo     opacity: 0.3;
echo     animation: blade-fade 2s ease-in-out infinite;
echo }
echo.
echo .aperture-blade:nth-child^(1^) { transform: rotate^(0deg^); animation-delay: 0s; }
echo .aperture-blade:nth-child^(2^) { transform: rotate^(45deg^); animation-delay: 0.15s; }
echo .aperture-blade:nth-child^(3^) { transform: rotate^(90deg^); animation-delay: 0.3s; }
echo .aperture-blade:nth-child^(4^) { transform: rotate^(135deg^); animation-delay: 0.45s; }
echo .aperture-blade:nth-child^(5^) { transform: rotate^(180deg^); animation-delay: 0.6s; }
echo .aperture-blade:nth-child^(6^) { transform: rotate^(225deg^); animation-delay: 0.75s; }
echo .aperture-blade:nth-child^(7^) { transform: rotate^(270deg^); animation-delay: 0.9s; }
echo .aperture-blade:nth-child^(8^) { transform: rotate^(315deg^); animation-delay: 1.05s; }
echo.
echo @keyframes aperture-spin {
echo     0%% { transform: rotate^(0deg^) scale^(1^); }
echo     50%% { transform: rotate^(180deg^) scale^(1.1^); }
echo     100%% { transform: rotate^(360deg^) scale^(1^); }
echo }
echo.
echo @keyframes blade-fade {
echo     0%%, 100%% { opacity: 0.2; }
echo     50%% { opacity: 0.8; }
echo }
echo.
echo /* Cards - Glass Effect */
echo .glass-card {
echo     background: rgba^(255, 255, 255, 0.05^);
echo     backdrop-filter: blur^(8px^);
echo     border: 1px solid rgba^(255, 255, 255, 0.1^);
echo     border-radius: 1rem;
echo     padding: 1.5rem;
echo     transition: all 0.4s ease;
echo }
echo.
echo .glass-card:hover {
echo     background: rgba^(255, 255, 255, 0.08^);
echo     border-color: rgba^(200, 168, 98, 0.3^);
echo     transform: translateY^(-4px^);
echo     box-shadow: 0 20px 40px rgba^(0,0,0,0.3^);
echo }
echo.
echo /* Grid */
echo .grid {
echo     display: grid;
echo     gap: 1.5rem;
echo }
echo.
echo .grid-cols-2 {
echo     grid-template-columns: repeat^(2, 1fr^);
echo }
echo.
echo .grid-cols-3 {
echo     grid-template-columns: repeat^(3, 1fr^);
echo }
echo.
echo .grid-cols-4 {
echo     grid-template-columns: repeat^(4, 1fr^);
echo }
echo.
echo @media ^(min-width: 640px^) {
echo     .sm\:grid-cols-2 { grid-template-columns: repeat^(2, 1fr^); }
echo     .sm\:grid-cols-3 { grid-template-columns: repeat^(3, 1fr^); }
echo     .sm\:grid-cols-4 { grid-template-columns: repeat^(4, 1fr^); }
echo }
echo.
echo /* Gallery Image */
echo .gallery-image {
echo     position: relative;
echo     aspect-ratio: 3/4;
echo     overflow: hidden;
echo     border-radius: 0.75rem;
echo     background: var(--color-noir);
echo }
echo.
echo .gallery-image img {
echo     width: 100%;
echo     height: 100%;
echo     object-fit: cover;
echo     transition: transform 0.7s ease;
echo }
echo.
echo .gallery-image:hover img {
echo     transform: scale^(1.05^);
echo }
echo.
echo /* Reveal Animation */
echo .reveal {
echo     opacity: 0;
echo     transform: translateY^(30px^);
echo     transition: opacity 0.8s ease, transform 0.8s ease;
echo }
echo.
echo .reveal.visible {
echo     opacity: 1;
echo     transform: translateY^(0^);
echo }
echo.
echo /* Responsive */
echo @media ^(max-width: 768px^) {
echo     .navbar .nav-links {
echo         gap: 1rem;
echo     }
echo     .navbar .nav-links a {
echo         font-size: 0.7rem;
echo     }
echo     .grid-cols-4 {
echo         grid-template-columns: repeat^(2, 1fr^);
echo     }
echo     .sm\:grid-cols-4 {
echo         grid-template-columns: repeat^(2, 1fr^);
echo     }
echo }
echo.
echo @media ^(max-width: 480px^) {
echo     .navbar {
echo         padding: 0.75rem 1rem;
echo     }
echo     .navbar .logo {
echo         font-size: 1.2rem;
echo     }
echo     .hero-content h1 {
echo         font-size: 2.5rem;
echo     }
echo }
) > assets\css\style.css
echo [OK] assets/css/style.css created.

REM ============================================
REM 14. فایل assets/js/main.js
REM ============================================
echo Creating assets/js/main.js ...
(
echo // ========================================
echo // Lowfuzion - Main JavaScript
echo // ========================================
echo.
echo document.addEventListener^('DOMContentLoaded', function^(^) {
echo     // ========================================
echo     // Navbar Scroll Effect
echo     // ========================================
echo     const navbar = document.querySelector^('.navbar'^);
echo     if ^(navbar^) {
echo         window.addEventListener^('scroll', function^(^) {
echo             if ^(window.scrollY ^> 50^) {
echo                 navbar.classList.add^('navbar-scrolled'^);
echo             } else {
echo                 navbar.classList.remove^('navbar-scrolled'^);
echo             }
echo         }^);
echo     }
echo.
echo     // ========================================
echo     // Reveal Animations (Intersection Observer)
echo     // ========================================
echo     const revealElements = document.querySelectorAll^('.reveal'^);
echo     if ^(revealElements.length ^> 0^) {
echo         const revealObserver = new IntersectionObserver^(function^(entries^) {
echo             entries.forEach^(function^(entry^) {
echo                 if ^(entry.isIntersecting^) {
echo                     const delay = parseFloat^(entry.target.dataset.delay^) ^|| 0;
echo                     setTimeout^(function^(^) {
echo                         entry.target.classList.add^('visible'^);
echo                     }, delay * 1000^);
echo                 }
echo             }^);
echo         }, {
echo             threshold: 0.15,
echo             rootMargin: '0px 0px -50px 0px'
echo         }^);
echo         revealElements.forEach^(function^(el^) {
echo             revealObserver.observe^(el^);
echo         }^);
echo     }
echo.
echo     // ========================================
echo     // Aperture Preloader
echo     // ========================================
echo     const preloader = document.querySelector^('.aperture-preloader'^);
echo     if ^(preloader^) {
echo         setTimeout^(function^(^) {
echo             preloader.classList.add^('hidden'^);
echo         }, 2500^);
echo     }
echo.
echo     // ========================================
echo     // Toaster (معادل React Hot Toast)
echo     // ========================================
echo     window.showToast = function^(message, duration = 3000^) {
echo         const toaster = document.getElementById^('toaster'^);
echo         const toastMessage = document.getElementById^('toast-message'^);
echo         if ^(toaster ^&^& toastMessage^) {
echo             toastMessage.textContent = message;
echo             toaster.classList.remove^('hidden'^);
echo             setTimeout^(function^(^) {
echo                 toaster.classList.add^('hidden'^);
echo             }, duration^);
echo         }
echo     };
echo.
echo     // ========================================
echo     // GSAP-like animations (vanilla fallback)
echo     // ========================================
echo     const animateElements = document.querySelectorAll^('[data-animate]'^);
echo     if ^(animateElements.length ^> 0^) {
echo         const animationObserver = new IntersectionObserver^(function^(entries^) {
echo             entries.forEach^(function^(entry^) {
echo                 if ^(entry.isIntersecting^) {
echo                     const el = entry.target;
echo                     const animation = el.dataset.animate;
echo                     const delay = parseFloat^(el.dataset.delay^) ^|| 0;
echo                     setTimeout^(function^(^) {
echo                         el.style.opacity = '1';
echo                         el.style.transform = 'translateY(0)';
echo                     }, delay * 1000^);
echo                     animationObserver.unobserve^(el^);
echo                 }
echo             }^);
echo         }, { threshold: 0.1 }^);
echo         animateElements.forEach^(function^(el^) {
echo             el.style.opacity = '0';
echo             el.style.transform = 'translateY(30px)';
echo             el.style.transition = 'opacity 0.8s ease, transform 0.8s ease';
echo             animationObserver.observe^(el^);
echo         }^);
echo     }
echo.
echo     // ========================================
echo     // Mobile Menu Toggle
echo     // ========================================
echo     const menuToggle = document.querySelector^('.menu-toggle'^);
echo     const navLinks = document.querySelector^('.nav-links'^);
echo     if ^(menuToggle ^&^& navLinks^) {
echo         menuToggle.addEventListener^('click', function^(^) {
echo             navLinks.classList.toggle^('active'^);
echo         }^);
echo     }
echo }^);
echo.
echo // ========================================
echo // Export for use in other scripts
echo // ========================================
echo if ^(typeof module !== 'undefined' ^&^& module.exports^) {
echo     module.exports = { showToast };
echo }
) > assets\js\main.js
echo [OK] assets/js/main.js created.

REM ============================================
REM 15. فایل controllers/HomeController.php
REM ============================================
echo Creating controllers/HomeController.php ...
(
echo ^<?php
echo // controllers/HomeController.php
echo // کنترلر صفحه اصلی
echo.
echo class HomeController {
echo     private ^$galleryModel;
echo     private ^$contentModel;
echo     
echo     public function __construct^(^) {
echo         ^$this-^>galleryModel = new GalleryImage^(^);
echo         ^$this-^>contentModel = new SiteContent^(^);
echo     }
echo     
echo     public function index^(^) {
echo         // دریافت داده‌ها
echo         ^$gallery = ^$this-^>galleryModel-^>getFeatured^(4^);
echo         ^$content = ^$this-^>contentModel-^>getMultiple^([
echo             'home.eyebrow',
echo             'home.title_line1',
echo             'home.title_line2',
echo             'home.subtitle',
echo             'home.cta_button',
echo             'home.packages_eyebrow',
echo             'home.packages_title',
echo             'home.gallery_title'
echo         ]^);
echo         
echo         // پکیج‌ها (داده‌های استاتیک)
echo         ^$packages = [
echo             [
echo                 'id' =^> 'portrait',
echo                 'eyebrow' =^> 'PORTRAIT',
echo                 'titleEn' =^> 'Portrait Session',
echo                 'durationEn' =^> '1 Hour',
echo                 'descriptionEn' =^> 'A focused session dedicated to capturing your essence.',
echo                 'priceEn' =^> 'From $350'
echo             ],
echo             [
echo                 'id' =^> 'brand',
echo                 'eyebrow' =^> 'BRAND',
echo                 'titleEn' =^> 'Brand Session',
echo                 'durationEn' =^> '2 Hours',
echo                 'descriptionEn' =^> 'Showcase your business with professional imagery.',
echo                 'priceEn' =^> 'From $600'
echo             ],
echo             [
echo                 'id' =^> 'editorial',
echo                 'eyebrow' =^> 'EDITORIAL',
echo                 'titleEn' =^> 'Editorial Session',
echo                 'durationEn' =^> '3+ Hours',
echo                 'descriptionEn' =^> 'A full editorial experience with multiple looks.',
echo                 'priceEn' =^> 'From $1200'
echo             ]
echo         ];
echo         
echo         // تنظیم داده‌ها برای ویو
echo         ^$data = [
echo             'page_title' =^> 'Home',
echo             'page_description' =^> SITE_DESCRIPTION,
echo             'current_page' =^> 'home',
echo             'gallery' =^> ^$gallery,
echo             'content' =^> ^$content,
echo             'packages' =^> ^$packages
echo         ];
echo         
echo         // رندر صفحه اصلی
echo         ^$content = render^('home', ^$data^);
echo         echo render^('layout', array_merge^(^$data, ['content' =^> ^$content]^)^);
echo     }
echo }
echo ?^>
) > controllers\HomeController.php
echo [OK] controllers/HomeController.php created.

REM ============================================
REM 16. فایل views/home.php
REM ============================================
echo Creating views/home.php ...
(
echo ^<?php
echo // views/home.php
echo // صفحه اصلی
echo.
echo // استفاده از داده‌های ارسال شده از کنترلر
echo ^$content = ^$content ?? [];
echo ^$packages = ^$packages ?? [];
echo ^$gallery = ^$gallery ?? [];
echo ?^>
echo.
echo ^<!-- Hero Section --^>
echo ^<section class="hero"^>
echo     ^<video class="hero-video" autoplay muted loop playsinline^>
echo         ^<source src="<?php echo asset^('images/hero.mp4'^); ?^>" type="video/mp4"^>
echo     ^</video^>
echo     ^<div class="hero-overlay"^>^</div^>
echo.
echo     ^<!-- Aperture Preloader --^>
echo     ^<div class="aperture-preloader"^>
echo         ^<div class="aperture-blades"^>
echo             ^<div class="aperture-blade"^>^</div^>
echo             ^<div class="aperture-blade"^>^</div^>
echo             ^<div class="aperture-blade"^>^</div^>
echo             ^<div class="aperture-blade"^>^</div^>
echo             ^<div class="aperture-blade"^>^</div^>
echo             ^<div class="aperture-blade"^>^</div^>
echo             ^<div class="aperture-blade"^>^</div^>
echo             ^<div class="aperture-blade"^>^</div^>
echo         ^</div^>
echo     ^</div^>
echo.
echo     ^<div class="hero-content"^>
echo         ^<p class="label-mono mb-6"^>
echo             ^<?php echo h^(^$content['home.eyebrow'] ^?? 'BASED ON EARTH'^); ?^>
echo         ^</p^>
echo         ^<h1^>
echo             ^<?php echo h^(^$content['home.title_line1'] ^?? 'Capturing the'^); ?^>
echo             ^<br^>
echo             ^<span^>^<?php echo h^(^$content['home.title_line2'] ^?? 'Unseen'^); ?^>^</span^>
echo         ^</h1^>
echo         ^<p class="subtitle"^>
echo             ^<?php echo h^(^$content['home.subtitle'] ^?? 'Book portrait and brand photography sessions.'^); ?^>
echo         ^</p^>
echo         ^<a href="<?php echo url^('booking'^); ?^>" class="cta-button"^>
echo             ^<?php echo h^(^$content['home.cta_button'] ^?? 'Book a Session'^); ?^>
echo         ^</a^>
echo     ^</div^>
echo ^</section^>
echo.
echo ^<!-- Packages Section --^>
echo ^<section class="container px-6 py-28"^>
echo     ^<div class="reveal"^>
echo         ^<p class="label-mono mb-3"^>
echo             ^<?php echo h^(^$content['home.packages_eyebrow'] ^?? 'PACKAGES'^); ?^>
echo         ^</p^>
echo         ^<h2 class="text-3xl sm:text-4xl font-serif font-light mb-14 max-w-xl"^>
echo             ^<?php echo h^(^$content['home.packages_title'] ^?? 'Choose your experience'^); ?^>
echo         ^</h2^>
echo     ^</div^>
echo.
echo     ^<div class="grid sm:grid-cols-3 gap-6"^>
echo         ^<?php foreach ^(^$packages as ^$index =^> ^$pkg^): ?^>
echo             ^<div class="reveal glass-card h-full flex flex-col" data-delay="<?php echo ^$index * 0.1; ?^>"^>
echo                 ^<p class="label-mono mb-4"^>^<?php echo h^(^$pkg['eyebrow']^); ?^>^</p^>
echo                 ^<h3 class="text-2xl font-serif mb-1"^>^<?php echo h^(^$pkg['titleEn']^); ?^>^</h3^>
echo                 ^<p class="text-sm text-(--color-muted) mb-4"^>^<?php echo h^(^$pkg['durationEn']^); ?^>^</p^>
echo                 ^<p class="text-sm text-(--color-muted) flex-1"^>^<?php echo h^(^$pkg['descriptionEn']^); ?^>^</p^>
echo                 ^<div class="gold-divider my-6"^>^</div^>
echo                 ^<p class="text-(--color-champagne) mb-6"^>^<?php echo h^(^$pkg['priceEn']^); ?^>^</p^>
echo                 ^<a href="<?php echo url^('booking?package=' . ^$pkg['id']^); ?^>" 
echo                    class="label-mono text-(--color-ivory) hover:text-(--color-champagne)"^>
echo                     Book this package →
echo                 ^</a^>
echo             ^</div^>
echo         ^<?php endforeach; ?^>
echo     ^</div^>
echo ^</section^>
echo.
echo ^<!-- Gallery Teaser --^>
echo ^<section class="container px-6 py-12 pb-28"^>
echo     ^<div class="reveal"^>
echo         ^<div class="flex items-end justify-between mb-10"^>
echo             ^<h2 class="text-3xl sm:text-4xl font-serif font-light"^>
echo                 ^<?php echo h^(^$content['home.gallery_title'] ^?? 'Recent work'^); ?^>
echo             ^</h2^>
echo             ^<a href="<?php echo url^('gallery'^); ?^>" class="label-mono hover:text-(--color-champagne)"^>
echo                 View full gallery →
echo             ^</a^>
echo         ^</div^>
echo     ^</div^>
echo.
echo     ^<?php if ^(!empty^(^$gallery^)^): ?^>
echo         ^<div class="grid grid-cols-2 sm:grid-cols-4 gap-4"^>
echo             ^<?php foreach ^(^$gallery as ^$index =^> ^$item^): ?^>
echo                 ^<div class="reveal gallery-image" data-delay="<?php echo ^$index * 0.08; ?^>"^>
echo                     ^<img src="<?php echo h^(^$item['src']^); ?^>" alt="<?php echo h^(^$item['alt']^); ?^>" loading="lazy"^>
echo                 ^</div^>
echo             ^<?php endforeach; ?^>
echo         ^</div^>
echo     ^<?php else: ?^>
echo         ^<p class="text-(--color-muted) text-center py-12"^>No gallery images available.</p^>
echo     ^<?php endif; ?^>
echo ^</section^>
) > views\home.php
echo [OK] views/home.php created.

REM ============================================
REM 17. فایل database/schema.sql
REM ============================================
echo Creating database/schema.sql ...
(
echo -- ========================================
echo -- Lowfuzion Database Schema (MySQL)
echo -- ========================================
echo.
echo CREATE DATABASE IF NOT EXISTS lowfuzion_db
echo     CHARACTER SET utf8mb4
echo     COLLATE utf8mb4_unicode_ci;
echo.
echo USE lowfuzion_db;
echo.
echo -- ========================================
echo -- Table: bookings
echo -- ========================================
echo CREATE TABLE IF NOT EXISTS bookings (
echo     id VARCHAR^(36^) PRIMARY KEY,
echo     full_name VARCHAR^(255^) NOT NULL,
echo     phone VARCHAR^(20^) NOT NULL,
echo     package_id VARCHAR^(50^) NOT NULL,
echo     jalali_date VARCHAR^(20^) NOT NULL,
echo     gregorian_date DATE NOT NULL,
echo     time VARCHAR^(10^) NOT NULL,
echo     note TEXT,
echo     status VARCHAR^(20^) DEFAULT 'PENDING',
echo     created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
echo     INDEX idx_gregorian_date ^(gregorian_date^),
echo     INDEX idx_status ^(status^)
echo ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
echo.
echo -- ========================================
echo -- Table: gallery_images
echo -- ========================================
echo CREATE TABLE IF NOT EXISTS gallery_images (
echo     id VARCHAR^(36^) PRIMARY KEY,
echo     src VARCHAR^(500^) NOT NULL,
echo     alt VARCHAR^(255^) NOT NULL,
echo     category VARCHAR^(50^) DEFAULT 'general',
echo     ratio VARCHAR^(20^) DEFAULT '3:4',
echo     `order` INT DEFAULT 0,
echo     created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
echo     INDEX idx_order ^(`order`^)
echo ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
echo.
echo -- ========================================
echo -- Table: working_hours
echo -- ========================================
echo CREATE TABLE IF NOT EXISTS working_hours (
echo     id VARCHAR^(36^) PRIMARY KEY,
echo     day_of_week INT NOT NULL,
echo     time VARCHAR^(10^) NOT NULL,
echo     UNIQUE KEY unique_day_time ^(day_of_week, time^),
echo     INDEX idx_day_of_week ^(day_of_week^)
echo ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
echo.
echo -- ========================================
echo -- Table: date_exceptions
echo -- ========================================
echo CREATE TABLE IF NOT EXISTS date_exceptions (
echo     id VARCHAR^(36^) PRIMARY KEY,
echo     date DATE NOT NULL UNIQUE,
echo     times JSON NOT NULL,
echo     INDEX idx_date ^(date^)
echo ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
echo.
echo -- ========================================
echo -- Table: site_contents
echo -- ========================================
echo CREATE TABLE IF NOT EXISTS site_contents (
echo     `key` VARCHAR^(100^) PRIMARY KEY,
echo     value TEXT NOT NULL
echo ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
echo.
echo -- ========================================
echo -- Insert sample data
echo -- ========================================
echo INSERT INTO site_contents ^(`key`, value^) VALUES
echo     ('home.eyebrow', 'BASED ON EARTH'),
echo     ('home.title_line1', 'Capturing the'),
echo     ('home.title_line2', 'Unseen'),
echo     ('home.subtitle', 'Book portrait and brand photography sessions.'),
echo     ('home.cta_button', 'Book a Session'),
echo     ('home.packages_eyebrow', 'PACKAGES'),
echo     ('home.packages_title', 'Choose your experience'),
echo     ('home.gallery_title', 'Recent work')
echo ON DUPLICATE KEY UPDATE value = VALUES^(value^);
echo.
echo -- Insert sample working hours
echo INSERT INTO working_hours ^(id, day_of_week, time^) VALUES
echo     ^(UUID^(^), 0, '09:00'^),
echo     ^(UUID^(^), 0, '10:00'^),
echo     ^(UUID^(^), 0, '11:00'^),
echo     ^(UUID^(^), 0, '14:00'^),
echo     ^(UUID^(^), 0, '15:00'^),
echo     ^(UUID^(^), 0, '16:00'^),
echo     ^(UUID^(^), 1, '09:00'^),
echo     ^(UUID^(^), 1, '10:00'^),
echo     ^(UUID^(^), 1, '11:00'^),
echo     ^(UUID^(^), 1, '14:00'^),
echo     ^(UUID^(^), 1, '15:00'^),
echo     ^(UUID^(^), 1, '16:00'^)
echo ON DUPLICATE KEY UPDATE time = VALUES^(time^);
echo.
echo -- Insert sample gallery images
echo INSERT INTO gallery_images ^(id, src, alt, category, `order`^) VALUES
echo     ^(UUID^(^), '/assets/images/gallery/1.jpg', 'Portrait 1', 'portrait', 1^),
echo     ^(UUID^(^), '/assets/images/gallery/2.jpg', 'Portrait 2', 'portrait', 2^),
echo     ^(UUID^(^), '/assets/images/gallery/3.jpg', 'Brand 1', 'brand', 3^),
echo     ^(UUID^(^), '/assets/images/gallery/4.jpg', 'Brand 2', 'brand', 4^)
echo ON DUPLICATE KEY UPDATE src = VALUES^(src^);
) > database\schema.sql
echo [OK] database/schema.sql created.

REM ============================================
REM 18. فایل .env (نمونه)
REM ============================================
echo Creating .env ...
(
echo # ========================================
echo # Environment Variables
echo # ========================================
echo.
echo # Database
echo DB_HOST=localhost
echo DB_NAME=lowfuzion_db
echo DB_USER=root
echo DB_PASS=
echo DB_CHARSET=utf8mb4
echo.
echo # Site
echo SITE_URL=http://localhost/lowfuzion
echo SITE_NAME=Lowfuzion
echo.
echo # Email (for future use)
echo SMTP_HOST=smtp.gmail.com
echo SMTP_PORT=587
echo SMTP_USER=your-email@gmail.com
echo SMTP_PASS=your-app-password
echo SMTP_FROM=your-email@gmail.com
echo.
echo # Security
echo ENCRYPTION_KEY=your-secret-key-here
echo CSRF_TOKEN_SALT=your-csrf-salt-here
echo.
echo # Upload
echo UPLOAD_MAX_SIZE=5242880
echo ALLOWED_EXTENSIONS=jpg,jpeg,png,gif,webp,mp4,webm
) > .env
echo [OK] .env created.

REM ============================================
REM 19. فایل .gitignore
REM ============================================
echo Creating .gitignore ...
(
echo # Logs
echo logs/*.log
echo !logs/.gitkeep
echo.
echo # Uploads
echo uploads/*
echo !uploads/.gitkeep
echo.
echo # Database
echo *.db
echo *.sqlite
echo *.sqlite3
echo.
echo # Environment
echo .env
echo .env.local
echo .env.*.local
echo.
echo # IDE
echo .vscode/
echo .idea/
echo *.iml
echo.
echo # OS
echo .DS_Store
echo Thumbs.db
echo.
echo # Temp
echo tmp/
echo temp/
echo *.tmp
) > .gitignore
echo [OK] .gitignore created.

REM ============================================
REM 20. فایل README.md
REM ============================================
echo Creating README.md ...
(
echo # Lowfuzion - Photography Studio Website
echo.
echo ## PHP Native Version
echo.
echo This is a complete rewrite of the Lowfuzion Next.js project in Native PHP.
echo.
echo ### Requirements
echo - PHP 7.4 or higher
echo - MySQL 5.7 or higher
echo - Apache / Nginx with mod_rewrite
echo.
echo ### Installation
echo.
echo 1. Clone the repository
echo 2. Import database/schema.sql into your MySQL database
echo 3. Copy .env.example to .env and update database credentials
echo 4. Make sure the project is served from the root directory
echo.
echo ### Features
echo - ✅ Native PHP MVC Architecture
echo - ✅ PDO with Prepared Statements
echo - ✅ CSRF Protection
echo - ✅ XSS Prevention
echo - ✅ Rate Limiting
echo - ✅ Secure Session Management
echo - ✅ Responsive Design
echo - ✅ SEO-friendly
echo.
echo ### Project Structure
echo.
echo ^```
echo /
echo ├── assets/          # CSS, JS, Images
echo ├── config/          # Configuration files
echo ├── controllers/     # Controllers
echo ├── database/        # Database schema
echo ├── includes/        # Helper functions
echo ├── logs/           # Error logs
echo ├── models/         # Models
echo ├── routes/         # Route definitions
echo ├── uploads/        # Uploaded files
echo ├── views/          # View templates
echo ├── index.php       # Entry point
echo └── .htaccess       # Apache configuration
echo ^```
echo.
echo ### Security
echo - All inputs are sanitized
echo - SQL injection prevented via Prepared Statements
echo - CSRF tokens on all forms
echo - XSS protection via htmlspecialchars
echo - Secure session configuration
echo - Rate limiting on sensitive endpoints
echo.
echo ### License
echo Proprietary
) > README.md
echo [OK] README.md created.

echo.
echo ========================================
echo  Project setup complete!
echo ========================================
echo.
echo Next steps:
echo 1. Update config/config.php with your database credentials
echo 2. Import database/schema.sql into your MySQL database
echo 3. Make sure .htaccess is enabled in Apache
echo 4. Access the site via your localhost URL
echo.
echo Project Structure:
echo /config/         - Configuration files
echo /controllers/    - Controllers
echo /includes/       - Helper functions
echo /models/         - Database models
echo /views/          - View templates
echo /assets/         - CSS, JS, Images
echo /database/       - Database schema
echo /uploads/        - Uploaded files
echo.
echo Press any key to exit...
pause >nul