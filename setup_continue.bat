@echo off
echo ========================================
echo  Creating Additional Lowfuzion PHP Files
echo ========================================
echo.

REM ============================================
REM 1. فایل controllers/BookingController.php
REM ============================================
echo Creating controllers/BookingController.php ...
(
echo ^<?php
echo // controllers/BookingController.php
echo // کنترلر رزرو
echo.
echo class BookingController {
echo     private ^$bookingModel;
echo     private ^$contentModel;
echo     
echo     public function __construct^(^) {
echo         ^$this-^>bookingModel = new Booking^(^);
echo         ^$this-^>contentModel = new SiteContent^(^);
echo     }
echo     
echo     public function index^(^) {
echo         ^$packageId = ^$_GET['package'] ^?? null;
echo         ^$content = ^$this-^>contentModel-^>getMultiple^([
echo             'booking.title',
echo             'booking.subtitle',
echo             'booking.form_name',
echo             'booking.form_phone',
echo             'booking.form_package',
echo             'booking.form_date',
echo             'booking.form_time',
echo             'booking.form_note',
echo             'booking.form_submit',
echo             'booking.success_message'
echo         ]^);
echo         
echo         ^$packages = ^$this-^>getPackages^(^);
echo         
echo         ^$data = [
echo             'page_title' =^> 'Booking',
echo             'page_description' =^> 'Book your photography session with Lowfuzion',
echo             'current_page' =^> 'booking',
echo             'content' =^> ^$content,
echo             'packages' =^> ^$packages,
echo             'selected_package' =^> ^$packageId,
echo             'csrf_token' =^> generate_csrf_token^(^)
echo         ];
echo         
echo         ^$content = render^('booking', ^$data^);
echo         echo render^('layout', array_merge^(^$data, ['content' =^> ^$content]^)^);
echo     }
echo     
echo     public function submit^(^) {
echo         if ^(!isset^(^$_POST['csrf_token']^) ^|| !verify_csrf_token^(^$_POST['csrf_token']^)^) {
echo             json_response^(['success' =^> false, 'message' =^> 'Invalid security token'], 403^);
echo         }
echo         
echo         ^$ip = get_client_ip^(^);
echo         if ^(!rate_limit^('booking_' . ^$ip, 5, 3600^)^) {
echo             json_response^(['success' =^> false, 'message' =^> 'Too many requests. Please try again later.'], 429^);
echo         }
echo         
echo         ^$fullName = sanitize_input^(^$_POST['full_name'] ^?? ''^);
echo         ^$phone = sanitize_input^(^$_POST['phone'] ^?? ''^);
echo         ^$packageId = sanitize_input^(^$_POST['package_id'] ^?? ''^);
echo         ^$jalaliDate = sanitize_input^(^$_POST['jalali_date'] ^?? ''^);
echo         ^$gregorianDate = sanitize_input^(^$_POST['gregorian_date'] ^?? ''^);
echo         ^$time = sanitize_input^(^$_POST['time'] ^?? ''^);
echo         ^$note = sanitize_input^(^$_POST['note'] ^?? ''^);
echo         
echo         ^$errors = [];
echo         
echo         if ^(empty^(^$fullName^) ^|| strlen^(^$fullName^) ^< 3^) {
echo             ^$errors['full_name'] = 'Full name is required and must be at least 3 characters.';
echo         }
echo         
echo         if ^(empty^(^$phone^) ^|| !validate_phone^(^$phone^)^) {
echo             ^$errors['phone'] = 'Valid phone number is required (format: 09xxxxxxxxx).';
echo         }
echo         
echo         if ^(empty^(^$packageId^)^) {
echo             ^$errors['package_id'] = 'Please select a package.';
echo         }
echo         
echo         if ^(empty^(^$jalaliDate^) ^|| empty^(^$gregorianDate^)^) {
echo             ^$errors['date'] = 'Please select a valid date.';
echo         }
echo         
echo         if ^(empty^(^$time^)^) {
echo             ^$errors['time'] = 'Please select a time.';
echo         }
echo         
echo         if ^(empty^(^$errors^)^) {
echo             ^$availableTimes = ^$this-^>bookingModel-^>getAvailableTimes^(^$gregorianDate, ^$packageId^);
echo             if ^(!in_array^(^$time, ^$availableTimes^)^) {
echo                 ^$errors['time'] = 'This time slot is not available. Please select another time.';
echo             }
echo         }
echo         
echo         if ^(!empty^(^$errors^)^) {
echo             json_response^(['success' =^> false, 'errors' =^> ^$errors], 400^);
echo         }
echo         
echo         try {
echo             ^$data = [
echo                 'full_name' =^> ^$fullName,
echo                 'phone' =^> ^$phone,
echo                 'package_id' =^> ^$packageId,
echo                 'jalali_date' =^> ^$jalaliDate,
echo                 'gregorian_date' =^> ^$gregorianDate,
echo                 'time' =^> ^$time,
echo                 'note' =^> ^$note,
echo                 'status' =^> 'PENDING'
echo             ];
echo             
echo             ^$bookingId = ^$this-^>bookingModel-^>create^(^$data^);
echo             
echo             json_response^([
echo                 'success' =^> true,
echo                 'message' =^> 'Your booking has been submitted successfully!',
echo                 'booking_id' =^> ^$bookingId
echo             ]^);
echo             
echo         } catch ^(Exception ^$e^) {
echo             log_error^('Booking submission failed', ['error' =^> ^$e-^>getMessage^(^), 'data' =^> ^$_POST]^);
echo             json_response^([
echo                 'success' =^> false,
echo                 'message' =^> 'An error occurred while submitting your booking. Please try again.'
echo             ], 500^);
echo         }
echo     }
echo     
echo     public function getAvailableTimes^(^) {
echo         ^$date = ^$_GET['date'] ^?? '';
echo         ^$packageId = ^$_GET['package_id'] ^?? null;
echo         
echo         if ^(empty^(^$date^)^) {
echo             json_response^(['success' =^> false, 'message' =^> 'Date is required'], 400^);
echo         }
echo         
echo         ^$times = ^$this-^>bookingModel-^>getAvailableTimes^(^$date, ^$packageId^);
echo         json_response^(['success' =^> true, 'times' =^> ^$times]^);
echo     }
echo     
echo     private function getPackages^(^) {
echo         return [
echo             [
echo                 'id' =^> 'portrait',
echo                 'name' =^> 'Portrait Session',
echo                 'duration' =^> '1 Hour',
echo                 'description' =^> 'A focused session dedicated to capturing your essence.',
echo                 'price' =^> 'From ^$350'
echo             ],
echo             [
echo                 'id' =^> 'brand',
echo                 'name' =^> 'Brand Session',
echo                 'duration' =^> '2 Hours',
echo                 'description' =^> 'Showcase your business with professional imagery.',
echo                 'price' =^> 'From ^$600'
echo             ],
echo             [
echo                 'id' =^> 'editorial',
echo                 'name' =^> 'Editorial Session',
echo                 'duration' =^> '3+ Hours',
echo                 'description' =^> 'A full editorial experience with multiple looks.',
echo                 'price' =^> 'From ^$1200'
echo             ]
echo         ];
echo     }
echo }
echo ?^>
) > controllers\BookingController.php
echo [OK] controllers/BookingController.php created.

REM ============================================
REM 2. فایل controllers/GalleryController.php
REM ============================================
echo Creating controllers/GalleryController.php ...
(
echo ^<?php
echo // controllers/GalleryController.php
echo // کنترلر گالری
echo.
echo class GalleryController {
echo     private ^$galleryModel;
echo     
echo     public function __construct^(^) {
echo         ^$this-^>galleryModel = new GalleryImage^(^);
echo     }
echo     
echo     public function index^(^) {
echo         ^$category = ^$_GET['category'] ^?? null;
echo         ^$page = max^(1, intval^(^$_GET['page'] ^?? 1^)^);
echo         ^$perPage = 12;
echo         ^$offset = ^(^$page - 1^) * ^$perPage;
echo         
echo         if ^(^$category ^&^& ^$category !== 'all'^) {
echo             ^$images = ^$this-^>galleryModel-^>getByCategory^(^$category, ^$perPage^);
echo             ^$images = array_slice^(^$images, ^$offset, ^$perPage^);
echo         } else {
echo             ^$images = ^$this-^>galleryModel-^>getAll^(^$perPage^);
echo             ^$allImages = ^$this-^>galleryModel-^>getAll^(^);
echo             ^$images = array_slice^(^$allImages, ^$offset, ^$perPage^);
echo         }
echo         
echo         ^$categories = ^$this-^>galleryModel-^>getCategories^(^);
echo         array_unshift^(^$categories, 'all'^);
echo         
echo         ^$data = [
echo             'page_title' =^> 'Gallery',
echo             'page_description' =^> 'Explore our photography portfolio',
echo             'current_page' =^> 'gallery',
echo             'images' =^> ^$images,
echo             'categories' =^> ^$categories,
echo             'selected_category' =^> ^$category ?: 'all',
echo             'current_page_num' =^> ^$page,
echo             'total_pages' =^> ceil^(count^(^$this-^>galleryModel-^>getAll^(^)^) / ^$perPage^)
echo         ];
echo         
echo         ^$content = render^('gallery', ^$data^);
echo         echo render^('layout', array_merge^(^$data, ['content' =^> ^$content]^)^);
echo     }
echo     
echo     public function loadMore^(^) {
echo         ^$page = intval^(^$_GET['page'] ^?? 1^);
echo         ^$category = ^$_GET['category'] ^?? null;
echo         ^$perPage = 12;
echo         ^$offset = ^(^$page - 1^) * ^$perPage;
echo         
echo         if ^(^$category ^&^& ^$category !== 'all'^) {
echo             ^$images = ^$this-^>galleryModel-^>getByCategory^(^$category^);
echo             ^$images = array_slice^(^$images, ^$offset, ^$perPage^);
echo         } else {
echo             ^$images = ^$this-^>galleryModel-^>getAll^(^);
echo             ^$images = array_slice^(^$images, ^$offset, ^$perPage^);
echo         }
echo         
echo         json_response^([
echo             'success' =^> true,
echo             'images' =^> ^$images,
echo             'has_more' =^> count^(^$images^) === ^$perPage
echo         ]^);
echo     }
echo }
echo ?^>
) > controllers\GalleryController.php
echo [OK] controllers/GalleryController.php created.

REM ============================================
REM 3. فایل controllers/AdminController.php
REM ============================================
echo Creating controllers/AdminController.php ...
(
echo ^<?php
echo // controllers/AdminController.php
echo // کنترلر ادمین
echo.
echo class AdminController {
echo     private ^$bookingModel;
echo     private ^$galleryModel;
echo     private ^$contentModel;
echo     
echo     public function __construct^(^) {
echo         ^$this-^>bookingModel = new Booking^(^);
echo         ^$this-^>galleryModel = new GalleryImage^(^);
echo         ^$this-^>contentModel = new SiteContent^(^);
echo         ^$this-^>checkAuth^(^);
echo     }
echo     
echo     private function checkAuth^(^) {
echo         if ^(!is_logged_in^(^)^) {
echo             if ^(!is_ajax^(^)^) {
echo                 ^$_SESSION['redirect_after_login'] = ^$_SERVER['REQUEST_URI'];
echo                 redirect^('admin/login'^);
echo             } else {
echo                 json_response^(['success' =^> false, 'message' =^> 'Unauthorized'], 401^);
echo             }
echo         }
echo     }
echo     
echo     public function index^(^) {
echo         ^$stats = [
echo             'total_bookings' =^> ^$this-^>bookingModel-^>count^(^),
echo             'pending_bookings' =^> ^$this-^>bookingModel-^>countByStatus^('PENDING'^),
echo             'confirmed_bookings' =^> ^$this-^>bookingModel-^>countByStatus^('CONFIRMED'^),
echo             'cancelled_bookings' =^> ^$this-^>bookingModel-^>countByStatus^('CANCELLED'^),
echo             'total_gallery' =^> count^(^$this-^>galleryModel-^>getAll^(^)^)
echo         ];
echo         
echo         ^$recentBookings = ^$this-^>bookingModel-^>getAll^(5^);
echo         
echo         ^$data = [
echo             'page_title' =^> 'Admin Dashboard',
echo             'page_description' =^> 'Manage your photography studio',
echo             'current_page' =^> 'admin',
echo             'stats' =^> ^$stats,
echo             'recent_bookings' =^> ^$recentBookings,
echo             'csrf_token' =^> generate_csrf_token^(^)
echo         ];
echo         
echo         ^$content = render^('admin/index', ^$data^);
echo         echo render^('layout', array_merge^(^$data, ['content' =^> ^$content]^)^);
echo     }
echo     
echo     public function bookings^(^) {
echo         ^$status = ^$_GET['status'] ^?? null;
echo         ^$page = max^(1, intval^(^$_GET['page'] ^?? 1^)^);
echo         ^$perPage = 20;
echo         ^$offset = ^(^$page - 1^) * ^$perPage;
echo         
echo         if ^(^$status^) {
echo             ^$bookings = ^$this-^>bookingModel-^>getByStatus^(^$status, ^$perPage^);
echo             ^$total = ^$this-^>bookingModel-^>countByStatus^(^$status^);
echo         } else {
echo             ^$bookings = ^$this-^>bookingModel-^>getAll^(^$perPage, ^$offset^);
echo             ^$total = ^$this-^>bookingModel-^>count^(^);
echo         }
echo         
echo         ^$data = [
echo             'page_title' =^> 'Manage Bookings',
echo             'page_description' =^> 'View and manage all bookings',
echo             'current_page' =^> 'admin-bookings',
echo             'bookings' =^> ^$bookings,
echo             'status_filter' =^> ^$status,
echo             'current_page_num' =^> ^$page,
echo             'total_pages' =^> ceil^(^$total / ^$perPage^),
echo             'total_bookings' =^> ^$total,
echo             'csrf_token' =^> generate_csrf_token^(^)
echo         ];
echo         
echo         ^$content = render^('admin/bookings', ^$data^);
echo         echo render^('layout', array_merge^(^$data, ['content' =^> ^$content]^)^);
echo     }
echo     
echo     public function updateBookingStatus^(^) {
echo         if ^(!is_ajax^(^)^) {
echo             redirect^('admin/bookings'^);
echo         }
echo         
echo         if ^(!isset^(^$_POST['csrf_token']^) ^|| !verify_csrf_token^(^$_POST['csrf_token']^)^) {
echo             json_response^(['success' =^> false, 'message' =^> 'Invalid security token'], 403^);
echo         }
echo         
echo         ^$bookingId = ^$_POST['booking_id'] ^?? '';
echo         ^$status = ^$_POST['status'] ^?? '';
echo         
echo         if ^(empty^(^$bookingId^) ^|| empty^(^$status^)^) {
echo             json_response^(['success' =^> false, 'message' =^> 'Missing required fields'], 400^);
echo         }
echo         
echo         ^$validStatuses = ['PENDING', 'CONFIRMED', 'CANCELLED', 'COMPLETED'];
echo         if ^(!in_array^(^$status, ^$validStatuses^)^) {
echo             json_response^(['success' =^> false, 'message' =^> 'Invalid status'], 400^);
echo         }
echo         
echo         try {
echo             ^$this-^>bookingModel-^>updateStatus^(^$bookingId, ^$status^);
echo             json_response^(['success' =^> true, 'message' =^> 'Booking status updated successfully']^);
echo         } catch ^(Exception ^$e^) {
echo             log_error^('Failed to update booking status', ['booking_id' =^> ^$bookingId, 'status' =^> ^$status]^);
echo             json_response^(['success' =^> false, 'message' =^> 'Failed to update status'], 500^);
echo         }
echo     }
echo     
echo     public function gallery^(^) {
echo         ^$images = ^$this-^>galleryModel-^>getAll^(^);
echo         
echo         ^$data = [
echo             'page_title' =^> 'Manage Gallery',
echo             'page_description' =^> 'Manage gallery images',
echo             'current_page' =^> 'admin-gallery',
echo             'images' =^> ^$images,
echo             'csrf_token' =^> generate_csrf_token^(^)
echo         ];
echo         
echo         ^$content = render^('admin/gallery', ^$data^);
echo         echo render^('layout', array_merge^(^$data, ['content' =^> ^$content]^)^);
echo     }
echo     
echo     public function uploadGalleryImage^(^) {
echo         if ^(!is_ajax^(^)^) {
echo             json_response^(['success' =^> false, 'message' =^> 'Invalid request'], 400^);
echo         }
echo         
echo         if ^(!isset^(^$_POST['csrf_token']^) ^|| !verify_csrf_token^(^$_POST['csrf_token']^)^) {
echo             json_response^(['success' =^> false, 'message' =^> 'Invalid security token'], 403^);
echo         }
echo         
echo         if ^(!isset^(^$_FILES['image']^) ^|| ^$_FILES['image']['error'] !== UPLOAD_ERR_OK^) {
echo             json_response^(['success' =^> false, 'message' =^> 'File upload failed'], 400^);
echo         }
echo         
echo         ^$file = ^$_FILES['image'];
echo         ^$alt = sanitize_input^(^$_POST['alt'] ^?? ''^);
echo         ^$category = sanitize_input^(^$_POST['category'] ^?? 'general'^);
echo         
echo         ^$allowedTypes = ['image/jpeg', 'image/png', 'image/gif', 'image/webp'];
echo         if ^(!in_array^(^$file['type'], ^$allowedTypes^)^) {
echo             json_response^(['success' =^> false, 'message' =^> 'Invalid file type. Only JPG, PNG, GIF, and WebP are allowed.'], 400^);
echo         }
echo         
echo         ^$maxSize = 5 * 1024 * 1024;
echo         if ^(^$file['size'] ^> ^$maxSize^) {
echo             json_response^(['success' =^> false, 'message' =^> 'File size exceeds 5MB limit.'], 400^);
echo         }
echo         
echo         try {
echo             ^$extension = pathinfo^(^$file['name'], PATHINFO_EXTENSION^);
echo             ^$filename = generate_uuid^(^) . '.' . ^$extension;
echo             ^$uploadPath = UPLOADS_PATH . '/gallery/' . ^$filename;
echo             
echo             if ^(!is_dir^(dirname^(^$uploadPath^)^)^) {
echo                 mkdir^(dirname^(^$uploadPath^), 0755, true^);
echo             }
echo             
echo             if ^(!move_uploaded_file^(^$file['tmp_name'], ^$uploadPath^)^) {
echo                 throw new Exception^('Failed to move uploaded file'^);
echo             }
echo             
echo             ^$data = [
echo                 'src' =^> '/uploads/gallery/' . ^$filename,
echo                 'alt' =^> ^$alt ?: 'Gallery image',
echo                 'category' =^> ^$category,
echo                 'ratio' =^> '3:4',
echo                 'order' =^> count^(^$this-^>galleryModel-^>getAll^(^)^) + 1
echo             ];
echo             
echo             ^$this-^>galleryModel-^>create^(^$data^);
echo             
echo             json_response^([
echo                 'success' =^> true,
echo                 'message' =^> 'Image uploaded successfully',
echo                 'image' =^> ^$data
echo             ]^);
echo             
echo         } catch ^(Exception ^$e^) {
echo             log_error^('Gallery upload failed', ^$e-^>getMessage^(^)^);
echo             json_response^(['success' =^> false, 'message' =^> 'Upload failed: ' . ^$e-^>getMessage^(^)], 500^);
echo         }
echo     }
echo     
echo     public function deleteGalleryImage^(^) {
echo         if ^(!is_ajax^(^)^) {
echo             json_response^(['success' =^> false, 'message' =^> 'Invalid request'], 400^);
echo         }
echo         
echo         if ^(!isset^(^$_POST['csrf_token']^) ^|| !verify_csrf_token^(^$_POST['csrf_token']^)^) {
echo             json_response^(['success' =^> false, 'message' =^> 'Invalid security token'], 403^);
echo         }
echo         
echo         ^$imageId = ^$_POST['image_id'] ^?? '';
echo         
echo         if ^(empty^(^$imageId^)^) {
echo             json_response^(['success' =^> false, 'message' =^> 'Image ID is required'], 400^);
echo         }
echo         
echo         try {
echo             ^$image = ^$this-^>galleryModel-^>getById^(^$imageId^);
echo             if ^(!^$image^) {
echo                 json_response^(['success' =^> false, 'message' =^> 'Image not found'], 404^);
echo             }
echo             
echo             ^$filePath = BASE_PATH . ^$image['src'];
echo             if ^(file_exists^(^$filePath^)^) {
echo                 unlink^(^$filePath^);
echo             }
echo             
echo             ^$this-^>galleryModel-^>delete^(^$imageId^);
echo             
echo             json_response^(['success' =^> true, 'message' =^> 'Image deleted successfully']^);
echo             
echo         } catch ^(Exception ^$e^) {
echo             log_error^('Gallery delete failed', ^$e-^>getMessage^(^)^);
echo             json_response^(['success' =^> false, 'message' =^> 'Delete failed: ' . ^$e-^>getMessage^(^)], 500^);
echo         }
echo     }
echo     
echo     public function content^(^) {
echo         ^$contents = ^$this-^>contentModel-^>getAll^(^);
echo         
echo         ^$data = [
echo             'page_title' =^> 'Manage Content',
echo             'page_description' =^> 'Manage website content',
echo             'current_page' =^> 'admin-content',
echo             'contents' =^> ^$contents,
echo             'csrf_token' =^> generate_csrf_token^(^)
echo         ];
echo         
echo         ^$content = render^('admin/content', ^$data^);
echo         echo render^('layout', array_merge^(^$data, ['content' =^> ^$content]^)^);
echo     }
echo     
echo     public function updateContent^(^) {
echo         if ^(!is_ajax^(^)^) {
echo             json_response^(['success' =^> false, 'message' =^> 'Invalid request'], 400^);
echo         }
echo         
echo         if ^(!isset^(^$_POST['csrf_token']^) ^|| !verify_csrf_token^(^$_POST['csrf_token']^)^) {
echo             json_response^(['success' =^> false, 'message' =^> 'Invalid security token'], 403^);
echo         }
echo         
echo         ^$key = ^$_POST['key'] ^?? '';
echo         ^$value = ^$_POST['value'] ^?? '';
echo         
echo         if ^(empty^(^$key^)^) {
echo             json_response^(['success' =^> false, 'message' =^> 'Content key is required'], 400^);
echo         }
echo         
echo         try {
echo             ^$this-^>contentModel-^>set^(^$key, ^$value^);
echo             json_response^(['success' =^> true, 'message' =^> 'Content updated successfully']^);
echo         } catch ^(Exception ^$e^) {
echo             log_error^('Content update failed', ['key' =^> ^$key, 'error' =^> ^$e-^>getMessage^(^)]^);
echo             json_response^(['success' =^> false, 'message' =^> 'Update failed: ' . ^$e-^>getMessage^(^)], 500^);
echo         }
echo     }
echo     
echo     public function login^(^) {
echo         if ^(is_logged_in^(^)^) {
echo             redirect^('admin'^);
echo         }
echo         
echo         ^$data = [
echo             'page_title' =^> 'Admin Login',
echo             'page_description' =^> 'Login to admin panel',
echo             'current_page' =^> 'admin-login',
echo             'csrf_token' =^> generate_csrf_token^(^)
echo         ];
echo         
echo         ^$content = render^('admin/login', ^$data^);
echo         echo render^('layout', array_merge^(^$data, ['content' =^> ^$content]^)^);
echo     }
echo     
echo     public function loginSubmit^(^) {
echo         if ^(!isset^(^$_POST['csrf_token']^) ^|| !verify_csrf_token^(^$_POST['csrf_token']^)^) {
echo             flash_message^('error', 'Invalid security token'^);
echo             redirect^('admin/login'^);
echo         }
echo         
echo         ^$username = sanitize_input^(^$_POST['username'] ^?? ''^);
echo         ^$password = ^$_POST['password'] ^?? '';
echo         
echo         ^$adminUser = 'admin';
echo         ^$adminPass = '^$2y^$10^$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi';
echo         
echo         if ^(^$username === ^$adminUser ^&^& verify_password^(^$password, ^$adminPass^)^) {
echo             ^$_SESSION['user_id'] = 1;
echo             ^$_SESSION['username'] = 'admin';
echo             ^$_SESSION['email'] = 'admin@lowfuzion.com';
echo             ^$_SESSION['role'] = 'admin';
echo             
echo             ^$redirect = ^$_SESSION['redirect_after_login'] ^?? 'admin';
echo             unset^(^$_SESSION['redirect_after_login']^);
echo             redirect^(^$redirect^);
echo         } else {
echo             flash_message^('error', 'Invalid username or password'^);
echo             redirect^('admin/login'^);
echo         }
echo     }
echo     
echo     public function logout^(^) {
echo         session_destroy^(^);
echo         session_start^(^);
echo         flash_message^('success', 'You have been logged out'^);
echo         redirect^('admin/login'^);
echo     }
echo }
echo ?^>
) > controllers\AdminController.php
echo [OK] controllers/AdminController.php created.

REM ============================================
REM 4. فایل views/partials/navbar.php
REM ============================================
echo Creating views/partials/navbar.php ...
(
echo ^<?php
echo // views/partials/navbar.php
echo // نوار ناوبری
echo.
echo ^$current_page = ^$current_page ^?? '';
echo ^$isLoggedIn = is_logged_in^(^);
echo ?^>
echo.
echo ^<nav class="navbar"^>
echo     ^<div class="container"^>
echo         ^<a href="<?php echo url^(''^); ?^>" class="logo"^>
echo             Low^<span^>fuzion^</span^>
echo         ^</a^>
echo         
echo         ^<ul class="nav-links"^>
echo             ^<li^>
echo                 ^<a href="<?php echo url^(''^); ?^>" class="<?php echo ^$current_page === 'home' ? 'active' : ''; ?^>"^>
echo                     Home
echo                 ^</a^>
echo             ^</li^>
echo             ^<li^>
echo                 ^<a href="<?php echo url^('gallery'^); ?^>" class="<?php echo ^$current_page === 'gallery' ? 'active' : ''; ?^>"^>
echo                     Gallery
echo                 ^</a^>
echo             ^</li^>
echo             ^<li^>
echo                 ^<a href="<?php echo url^('booking'^); ?^>" class="<?php echo ^$current_page === 'booking' ? 'active' : ''; ?^>"^>
echo                     Book
echo                 ^</a^>
echo             ^</li^>
echo             ^<?php if ^(^$isLoggedIn^): ?^>
echo                 ^<li^>
echo                     ^<a href="<?php echo url^('admin'^); ?^>" class="<?php echo strpos^(^$current_page, 'admin'^) !== false ? 'active' : ''; ?^>"^>
echo                         Dashboard
echo                     ^</a^>
echo                 ^</li^>
echo                 ^<li^>
echo                     ^<a href="<?php echo url^('admin/logout'^); ?^>"^>
echo                         Logout
echo                     ^</a^>
echo                 ^</li^>
echo             ^<?php else: ?^>
echo                 ^<li^>
echo                     ^<a href="<?php echo url^('admin/login'^); ?^>"^>
echo                         Admin
echo                     ^</a^>
echo                 ^</li^>
echo             ^<?php endif; ?^>
echo         ^</ul^>
echo         
echo         ^<button class="menu-toggle md:hidden" aria-label="Toggle menu"^>
echo             ^<i class="fas fa-bars"^>^</i^>
echo         ^</button^>
echo     ^</div^>
echo ^</nav^>
echo.
echo ^<div id="mobile-menu" class="hidden md:hidden fixed inset-0 z-40 bg-(--color-noir) pt-20 px-6"^>
echo     ^<ul class="flex flex-col space-y-6 text-center"^>
echo         ^<li^>
echo             ^<a href="<?php echo url^(''^); ?^>" class="text-2xl font-serif hover:text-(--color-champagne) transition-colors"^>
echo                 Home
echo             ^</a^>
echo         ^</li^>
echo         ^<li^>
echo             ^<a href="<?php echo url^('gallery'^); ?^>" class="text-2xl font-serif hover:text-(--color-champagne) transition-colors"^>
echo                 Gallery
echo             ^</a^>
echo         ^</li^>
echo         ^<li^>
echo             ^<a href="<?php echo url^('booking'^); ?^>" class="text-2xl font-serif hover:text-(--color-champagne) transition-colors"^>
echo                 Book
echo             ^</a^>
echo         ^</li^>
echo         ^<?php if ^(^$isLoggedIn^): ?^>
echo             ^<li^>
echo                 ^<a href="<?php echo url^('admin'^); ?^>" class="text-2xl font-serif hover:text-(--color-champagne) transition-colors"^>
echo                     Dashboard
echo                 ^</a^>
echo             ^</li^>
echo             ^<li^>
echo                 ^<a href="<?php echo url^('admin/logout'^); ?^>" class="text-2xl font-serif hover:text-(--color-champagne) transition-colors"^>
echo                     Logout
echo                 ^</a^>
echo             ^</li^>
echo         ^<?php else: ?^>
echo             ^<li^>
echo                 ^<a href="<?php echo url^('admin/login'^); ?^>" class="text-2xl font-serif hover:text-(--color-champagne) transition-colors"^>
echo                     Admin
echo                 ^</a^>
echo             ^</li^>
echo         ^<?php endif; ?^>
echo     ^</ul^>
echo ^</div^>
) > views\partials\navbar.php
echo [OK] views/partials/navbar.php created.

REM ============================================
REM 5. فایل views/booking.php
REM ============================================
echo Creating views/booking.php ...
(
echo ^<?php
echo // views/booking.php
echo // صفحه رزرو
echo.
echo ^$content = ^$content ^?? [];
echo ^$packages = ^$packages ^?? [];
echo ^$selected_package = ^$selected_package ^?? '';
echo ?^>
echo.
echo ^<section class="container mx-auto px-6 py-28"^>
echo     ^<div class="max-w-2xl mx-auto"^>
echo         ^<h1 class="text-4xl sm:text-5xl font-serif font-light text-center mb-4"^>
echo             ^<?php echo h^(^$content['booking.title'] ^?? 'Book Your Session'^); ?^>
echo         ^</h1^>
echo         ^<p class="text-(--color-muted) text-center mb-12 max-w-md mx-auto"^>
echo             ^<?php echo h^(^$content['booking.subtitle'] ^?? 'Fill in the details below and we''ll get back to you to confirm your session.'^); ?^>
echo         ^</p^>
echo         
echo         ^<div id="booking-form-container"^>
echo             ^<form id="booking-form" class="space-y-6"^>
echo                 ^<?php echo csrf_field^(^); ?^>
echo                 
echo                 ^<div^>
echo                     ^<label for="full_name" class="label-mono block mb-2"^>
echo                         ^<?php echo h^(^$content['booking.form_name'] ^?? 'Full Name'^); ?^>
echo                     ^</label^>
echo                     ^<input type="text" id="full_name" name="full_name" required
echo                            class="w-full bg-(--color-noir)/50 border border-(--color-champagne)/30 rounded-lg px-4 py-3 text-(--color-ivory) focus:outline-none focus:border-(--color-champagne) transition-colors"
echo                            placeholder="John Doe"^>
echo                     ^<div class="error-message text-red-400 text-sm mt-1 hidden" data-for="full_name"^>^</div^>
echo                 ^</div^>
echo                 
echo                 ^<div^>
echo                     ^<label for="phone" class="label-mono block mb-2"^>
echo                         ^<?php echo h^(^$content['booking.form_phone'] ^?? 'Phone Number'^); ?^>
echo                     ^</label^>
echo                     ^<input type="tel" id="phone" name="phone" required
echo                            class="w-full bg-(--color-noir)/50 border border-(--color-champagne)/30 rounded-lg px-4 py-3 text-(--color-ivory) focus:outline-none focus:border-(--color-champagne) transition-colors"
echo                            placeholder="09xxxxxxxxx" dir="ltr"^>
echo                     ^<div class="error-message text-red-400 text-sm mt-1 hidden" data-for="phone"^>^</div^>
echo                 ^</div^>
echo                 
echo                 ^<div^>
echo                     ^<label for="package_id" class="label-mono block mb-2"^>
echo                         ^<?php echo h^(^$content['booking.form_package'] ^?? 'Package'^); ?^>
echo                     ^</label^>
echo                     ^<select id="package_id" name="package_id" required
echo                             class="w-full bg-(--color-noir)/50 border border-(--color-champagne)/30 rounded-lg px-4 py-3 text-(--color-ivory) focus:outline-none focus:border-(--color-champagne) transition-colors"^>
echo                         ^<option value=""^>Select a package^</option^>
echo                         ^<?php foreach ^(^$packages as ^$pkg^): ?^>
echo                             ^<option value="<?php echo h^(^$pkg['id']^); ?^>" 
echo                                     ^<?php echo ^$selected_package === ^$pkg['id'] ? 'selected' : ''; ?^>^>
echo                                 ^<?php echo h^(^$pkg['name']^); ?^> - ^<?php echo h^(^$pkg['price']^); ?^>
echo                             ^</option^>
echo                         ^<?php endforeach; ?^>
echo                     ^</select^>
echo                     ^<div class="error-message text-red-400 text-sm mt-1 hidden" data-for="package_id"^>^</div^>
echo                 ^</div^>
echo                 
echo                 ^<div^>
echo                     ^<label for="jalali_date" class="label-mono block mb-2"^>
echo                         ^<?php echo h^(^$content['booking.form_date'] ^?? 'Date'^); ?^>
echo                     ^</label^>
echo                     ^<input type="date" id="gregorian_date" name="gregorian_date" required
echo                            class="w-full bg-(--color-noir)/50 border border-(--color-champagne)/30 rounded-lg px-4 py-3 text-(--color-ivory) focus:outline-none focus:border-(--color-champagne) transition-colors"
echo                            min="<?php echo date^('Y-m-d'^); ?^>"^>
echo                     ^<input type="hidden" id="jalali_date" name="jalali_date"^>
echo                     ^<div class="error-message text-red-400 text-sm mt-1 hidden" data-for="date"^>^</div^>
echo                 ^</div^>
echo                 
echo                 ^<div^>
echo                     ^<label for="time" class="label-mono block mb-2"^>
echo                         ^<?php echo h^(^$content['booking.form_time'] ^?? 'Time'^); ?^>
echo                     ^</label^>
echo                     ^<select id="time" name="time" required
echo                             class="w-full bg-(--color-noir)/50 border border-(--color-champagne)/30 rounded-lg px-4 py-3 text-(--color-ivory) focus:outline-none focus:border-(--color-champagne) transition-colors"^>
echo                         ^<option value=""^>Select a time^</option^>
echo                     ^</select^>
echo                     ^<div class="error-message text-red-400 text-sm mt-1 hidden" data-for="time"^>^</div^>
echo                 ^</div^>
echo                 
echo                 ^<div^>
echo                     ^<label for="note" class="label-mono block mb-2"^>
echo                         ^<?php echo h^(^$content['booking.form_note'] ^?? 'Note (Optional)'^); ?^>
echo                     ^</label^>
echo                     ^<textarea id="note" name="note" rows="3"
echo                               class="w-full bg-(--color-noir)/50 border border-(--color-champagne)/30 rounded-lg px-4 py-3 text-(--color-ivory) focus:outline-none focus:border-(--color-champagne) transition-colors"
echo                               placeholder="Any special requests?"^>^</textarea^>
echo                     ^<div class="error-message text-red-400 text-sm mt-1 hidden" data-for="note"^>^</div^>
echo                 ^</div^>
echo                 
echo                 ^<button type="submit"
echo                         class="w-full label-mono border border-(--color-champagne) rounded-full px-8 py-3 hover:bg-(--color-champagne) hover:text-(--color-noir) transition-colors"^>
echo                     ^<?php echo h^(^$content['booking.form_submit'] ^?? 'Book Now'^); ?^>
echo                 ^</button^>
echo                 
echo                 ^<div id="form-message" class="text-center hidden"^>^</div^>
echo             ^</form^>
echo         ^</div^>
echo         
echo         ^<div id="success-message" class="hidden text-center py-12"^>
echo             ^<div class="text-6xl mb-6"^>✓^</div^>
echo             ^<h2 class="text-3xl font-serif font-light mb-4"^>Booking Confirmed!^</h2^>
echo             ^<p class="text-(--color-muted)"^>
echo                 ^<?php echo h^(^$content['booking.success_message'] ^?? 'Your booking has been submitted successfully. We''ll be in touch shortly to confirm.'^); ?^>
echo             ^</p^>
echo             ^<a href="<?php echo url^(''^); ?^>" class="inline-block mt-6 label-mono border border-(--color-champagne) rounded-full px-8 py-3 hover:bg-(--color-champagne) hover:text-(--color-noir) transition-colors"^>
echo                 Back to Home
echo             ^</a^>
echo         ^</div^>
echo     ^</div^>
echo ^</section^>
) > views\booking.php
echo [OK] views/booking.php created.

REM ============================================
REM 6. فایل views/gallery.php
REM ============================================
echo Creating views/gallery.php ...
(
echo ^<?php
echo // views/gallery.php
echo // صفحه گالری
echo.
echo ^$images = ^$images ^?? [];
echo ^$categories = ^$categories ^?? [];
echo ^$selected_category = ^$selected_category ^?? 'all';
echo ^$current_page_num = ^$current_page_num ^?? 1;
echo ^$total_pages = ^$total_pages ^?? 1;
echo ?^>
echo.
echo ^<section class="container mx-auto px-6 py-28"^>
echo     ^<h1 class="text-4xl sm:text-5xl font-serif font-light text-center mb-4"^>Gallery^</h1^>
echo     ^<p class="text-(--color-muted) text-center mb-12 max-w-md mx-auto"^>
echo         Explore our photography portfolio
echo     ^</p^>
echo     
echo     ^<!-- Category Filter --^>
echo     ^<div class="flex flex-wrap justify-center gap-3 mb-12"^>
echo         ^<?php foreach ^(^$categories as ^$cat^): ?^>
echo             ^<a href="<?php echo url^('gallery?category=' . ^$cat^); ?^>" 
echo                class="label-mono px-4 py-2 rounded-full border transition-colors 
echo                       ^<?php echo ^$selected_category === ^$cat ? 'border-(--color-champagne) text-(--color-champagne)' : 'border-(--color-muted)/30 text-(--color-muted) hover:border-(--color-champagne) hover:text-(--color-ivory)'; ?^>"^>
echo                 ^<?php echo ucfirst^(^$cat^); ?^>
echo             ^</a^>
echo         ^<?php endforeach; ?^>
echo     ^</div^>
echo     
echo     ^<!-- Gallery Grid --^>
echo     ^<div id="gallery-grid" class="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-4 gap-4"^>
echo         ^<?php if ^(!empty^(^$images^)^): ?^>
echo             ^<?php foreach ^(^$images as ^$index =^> ^$image^): ?^>
echo                 ^<div class="gallery-image reveal" data-delay="<?php echo ^$index * 0.05; ?^>"^>
echo                     ^<img src="<?php echo h^(^$image['src']^); ?^>" 
echo                          alt="<?php echo h^(^$image['alt']^); ?^>" 
echo                          loading="lazy"
echo                          class="w-full h-full object-cover"^>
echo                 ^</div^>
echo             ^<?php endforeach; ?^>
echo         ^<?php else: ?^>
echo             ^<p class="col-span-full text-(--color-muted) text-center py-12"^>
echo                 No images found in this category.
echo             ^</p^>
echo         ^<?php endif; ?^>
echo     ^</div^>
echo     
echo     ^<!-- Pagination --^>
echo     ^<?php if ^(^$total_pages ^> 1^): ?^>
echo         ^<div class="flex justify-center gap-2 mt-12"^>
echo             ^<?php for ^(^$i = 1; ^$i <= ^$total_pages; ^$i++^): ?^>
echo                 ^<a href="<?php echo url^('gallery?page=' . ^$i . '&category=' . ^$selected_category^); ?^>" 
echo                    class="px-4 py-2 rounded-full border transition-colors 
echo                           ^<?php echo ^$i === ^$current_page_num ? 'border-(--color-champagne) text-(--color-champagne)' : 'border-(--color-muted)/30 text-(--color-muted) hover:border-(--color-champagne) hover:text-(--color-ivory)'; ?^>"^>
echo                     ^<?php echo ^$i; ?^>
echo                 ^</a^>
echo             ^<?php endfor; ?^>
echo         ^</div^>
echo     ^<?php endif; ?^>
echo ^</section^>
) > views\gallery.php
echo [OK] views/gallery.php created.

REM ============================================
REM 7. فایل views/admin/index.php
REM ============================================
echo Creating views/admin/index.php ...
mkdir views\admin 2>nul
(
echo ^<?php
echo // views/admin/index.php
echo // داشبورد ادمین
echo.
echo ^$stats = ^$stats ^?? [];
echo ^$recent_bookings = ^$recent_bookings ^?? [];
echo ?^>
echo.
echo ^<div class="container mx-auto px-6 py-28"^>
echo     ^<h1 class="text-3xl font-serif font-light mb-8"^>Admin Dashboard^</h1^>
echo     
echo     ^<!-- Stats --^>
echo     ^<div class="grid grid-cols-2 md:grid-cols-5 gap-4 mb-12"^>
echo         ^<div class="glass-card text-center"^>
echo             ^<p class="text-3xl font-serif"^>^<?php echo ^$stats['total_bookings'] ^?? 0; ?^>^</p^>
echo             ^<p class="label-mono text-xs"^>Total Bookings^</p^>
echo         ^</div^>
echo         ^<div class="glass-card text-center border-yellow-500/30"^>
echo             ^<p class="text-3xl font-serif text-yellow-400"^>^<?php echo ^$stats['pending_bookings'] ^?? 0; ?^>^</p^>
echo             ^<p class="label-mono text-xs"^>Pending^</p^>
echo         ^</div^>
echo         ^<div class="glass-card text-center border-green-500/30"^>
echo             ^<p class="text-3xl font-serif text-green-400"^>^<?php echo ^$stats['confirmed_bookings'] ^?? 0; ?^>^</p^>
echo             ^<p class="label-mono text-xs"^>Confirmed^</p^>
echo         ^</div^>
echo         ^<div class="glass-card text-center border-red-500/30"^>
echo             ^<p class="text-3xl font-serif text-red-400"^>^<?php echo ^$stats['cancelled_bookings'] ^?? 0; ?^>^</p^>
echo             ^<p class="label-mono text-xs"^>Cancelled^</p^>
echo         ^</div^>
echo         ^<div class="glass-card text-center"^>
echo             ^<p class="text-3xl font-serif"^>^<?php echo ^$stats['total_gallery'] ^?? 0; ?^>^</p^>
echo             ^<p class="label-mono text-xs"^>Gallery Images^</p^>
echo         ^</div^>
echo     ^</div^>
echo     
echo     ^<!-- Recent Bookings --^>
echo     ^<div class="glass-card"^>
echo         ^<h2 class="text-xl font-serif font-light mb-4"^>Recent Bookings^</h2^>
echo         ^<?php if ^(!empty^(^$recent_bookings^)^): ?^>
echo             ^<div class="overflow-x-auto"^>
echo                 ^<table class="w-full text-sm"^>
echo                     ^<thead^>
echo                         ^<tr class="border-b border-(--color-champagne)/20"^>
echo                             ^<th class="text-left py-3 px-4 label-mono"^>Name^</th^>
echo                             ^<th class="text-left py-3 px-4 label-mono"^>Package^</th^>
echo                             ^<th class="text-left py-3 px-4 label-mono"^>Date^</th^>
echo                             ^<th class="text-left py-3 px-4 label-mono"^>Status^</th^>
echo                         ^</tr^>
echo                     ^</thead^>
echo                     ^<tbody^>
echo                         ^<?php foreach ^(^$recent_bookings as ^$booking^): ?^>
echo                             ^<tr class="border-b border-(--color-champagne)/10 hover:bg-(--color-champagne)/5"^>
echo                                 ^<td class="py-3 px-4"^>^<?php echo h^(^$booking['full_name']^); ?^>^</td^>
echo                                 ^<td class="py-3 px-4"^>^<?php echo h^(^$booking['package_id']^); ?^>^</td^>
echo                                 ^<td class="py-3 px-4"^>^<?php echo h^(^$booking['jalali_date']^); ?^>^</td^>
echo                                 ^<td class="py-3 px-4"^>
echo                                     ^<span class="px-2 py-1 rounded-full text-xs label-mono
echo                                         ^<?php 
echo                                             ^$status = ^$booking['status'];
echo                                             echo ^$status === 'PENDING' ? 'bg-yellow-500/20 text-yellow-400' : '';
echo                                             echo ^$status === 'CONFIRMED' ? 'bg-green-500/20 text-green-400' : '';
echo                                             echo ^$status === 'CANCELLED' ? 'bg-red-500/20 text-red-400' : '';
echo                                             echo ^$status === 'COMPLETED' ? 'bg-blue-500/20 text-blue-400' : '';
echo                                         ?^>"^>
echo                                         ^<?php echo ^$status; ?^>
echo                                     ^</span^>
echo                                 ^</td^>
echo                             ^</tr^>
echo                         ^<?php endforeach; ?^>
echo                     ^</tbody^>
echo                 ^</table^>
echo             ^</div^>
echo         ^<?php else: ?^>
echo             ^<p class="text-(--color-muted) text-center py-6"^>No bookings yet.^</p^>
echo         ^<?php endif; ?^>
echo     ^</div^>
echo ^</div^>
) > views\admin\index.php
echo [OK] views/admin/index.php created.

REM ============================================
REM 8. فایل views/admin/bookings.php
REM ============================================
echo Creating views/admin/bookings.php ...
(
echo ^<?php
echo // views/admin/bookings.php
echo // مدیریت رزروها
echo.
echo ^$bookings = ^$bookings ^?? [];
echo ^$status_filter = ^$status_filter ^?? null;
echo ^$current_page_num = ^$current_page_num ^?? 1;
echo ^$total_pages = ^$total_pages ^?? 1;
echo ^$total_bookings = ^$total_bookings ^?? 0;
echo ?^>
echo.
echo ^<div class="container mx-auto px-6 py-28"^>
echo     ^<h1 class="text-3xl font-serif font-light mb-8"^>Manage Bookings ^(^<?php echo ^$total_bookings; ?^>^)^</h1^>
echo     
echo     ^<!-- Status Filter --^>
echo     ^<div class="flex flex-wrap gap-2 mb-6"^>
echo         ^<a href="<?php echo url^('admin/bookings'^); ?^>" 
echo            class="px-4 py-2 rounded-full border transition-colors label-mono text-xs
echo                   ^<?php echo ^$status_filter === null ? 'border-(--color-champagne) text-(--color-champagne)' : 'border-(--color-muted)/30 text-(--color-muted) hover:border-(--color-champagne) hover:text-(--color-ivory)'; ?^>"^>
echo             All
echo         ^</a^>
echo         ^<a href="<?php echo url^('admin/bookings?status=PENDING'^); ?^>" 
echo            class="px-4 py-2 rounded-full border transition-colors label-mono text-xs
echo                   ^<?php echo ^$status_filter === 'PENDING' ? 'border-yellow-400 text-yellow-400' : 'border-(--color-muted)/30 text-(--color-muted) hover:border-yellow-400 hover:text-yellow-400'; ?^>"^>
echo             Pending
echo         ^</a^>
echo         ^<a href="<?php echo url^('admin/bookings?status=CONFIRMED'^); ?^>" 
echo            class="px-4 py-2 rounded-full border transition-colors label-mono text-xs
echo                   ^<?php echo ^$status_filter === 'CONFIRMED' ? 'border-green-400 text-green-400' : 'border-(--color-muted)/30 text-(--color-muted) hover:border-green-400 hover:text-green-400'; ?^>"^>
echo             Confirmed
echo         ^</a^>
echo         ^<a href="<?php echo url^('admin/bookings?status=CANCELLED'^); ?^>" 
echo            class="px-4 py-2 rounded-full border transition-colors label-mono text-xs
echo                   ^<?php echo ^$status_filter === 'CANCELLED' ? 'border-red-400 text-red-400' : 'border-(--color-muted)/30 text-(--color-muted) hover:border-red-400 hover:text-red-400'; ?^>"^>
echo             Cancelled
echo         ^</a^>
echo         ^<a href="<?php echo url^('admin/bookings?status=COMPLETED'^); ?^>" 
echo            class="px-4 py-2 rounded-full border transition-colors label-mono text-xs
echo                   ^<?php echo ^$status_filter === 'COMPLETED' ? 'border-blue-400 text-blue-400' : 'border-(--color-muted)/30 text-(--color-muted) hover:border-blue-400 hover:text-blue-400'; ?^>"^>
echo             Completed
echo         ^</a^>
echo     ^</div^>
echo     
echo     ^<!-- Bookings Table --^>
echo     ^<div class="glass-card overflow-hidden"^>
echo         ^<div class="overflow-x-auto"^>
echo             ^<table class="w-full text-sm"^>
echo                 ^<thead^>
echo                     ^<tr class="border-b border-(--color-champagne)/20"^>
echo                         ^<th class="text-left py-3 px-4 label-mono"^>Name^</th^>
echo                         ^<th class="text-left py-3 px-4 label-mono"^>Phone^</th^>
echo                         ^<th class="text-left py-3 px-4 label-mono"^>Package^</th^>
echo                         ^<th class="text-left py-3 px-4 label-mono"^>Date^</th^>
echo                         ^<th class="text-left py-3 px-4 label-mono"^>Time^</th^>
echo                         ^<th class="text-left py-3 px-4 label-mono"^>Status^</th^>
echo                         ^<th class="text-left py-3 px-4 label-mono"^>Actions^</th^>
echo                     ^</tr^>
echo                 ^</thead^>
echo                 ^<tbody^>
echo                     ^<?php if ^(!empty^(^$bookings^)^): ?^>
echo                         ^<?php foreach ^(^$bookings as ^$booking^): ?^>
echo                             ^<tr class="border-b border-(--color-champagne)/10 hover:bg-(--color-champagne)/5"^>
echo                                 ^<td class="py-3 px-4"^>^<?php echo h^(^$booking['full_name']^); ?^>^</td^>
echo                                 ^<td class="py-3 px-4"^>^<?php echo h^(^$booking['phone']^); ?^>^</td^>
echo                                 ^<td class="py-3 px-4"^>^<?php echo h^(^$booking['package_id']^); ?^>^</td^>
echo                                 ^<td class="py-3 px-4"^>^<?php echo h^(^$booking['jalali_date']^); ?^>^</td^>
echo                                 ^<td class="py-3 px-4"^>^<?php echo h^(^$booking['time']^); ?^>^</td^>
echo                                 ^<td class="py-3 px-4"^>
echo                                     ^<select class="status-select bg-transparent border border-(--color-champagne)/30 rounded px-2 py-1 text-xs"
echo                                             data-id="<?php echo h^(^$booking['id']^); ?^>"^>
echo                                         ^<option value="PENDING" ^<?php echo ^$booking['status'] === 'PENDING' ? 'selected' : ''; ?^>^>Pending^</option^>
echo                                         ^<option value="CONFIRMED" ^<?php echo ^$booking['status'] === 'CONFIRMED' ? 'selected' : ''; ?^>^>Confirmed^</option^>
echo                                         ^<option value="COMPLETED" ^<?php echo ^$booking['status'] === 'COMPLETED' ? 'selected' : ''; ?^>^>Completed^</option^>
echo                                         ^<option value="CANCELLED" ^<?php echo ^$booking['status'] === 'CANCELLED' ? 'selected' : ''; ?^>^>Cancelled^</option^>
echo                                     ^</select^>
echo                                 ^</td^>
echo                                 ^<td class="py-3 px-4"^>
echo                                     ^<button class="delete-booking text-red-400 hover:text-red-300 transition-colors"
echo                                             data-id="<?php echo h^(^$booking['id']^); ?^>"^>
echo                                         ^<i class="fas fa-trash"^>^</i^>
echo                                     ^</button^>
echo                                 ^</td^>
echo                             ^</tr^>
echo                         ^<?php endforeach; ?^>
echo                     ^<?php else: ?^>
echo                         ^<tr^>
echo                             ^<td colspan="7" class="text-center py-8 text-(--color-muted)"^>
echo                                 No bookings found.
echo                             ^</td^>
echo                         ^</tr^>
echo                     ^<?php endif; ?^>
echo                 ^</tbody^>
echo             ^</table^>
echo         ^</div^>
echo     ^</div^>
echo     
echo     ^<!-- Pagination --^>
echo     ^<?php if ^(^$total_pages ^> 1^): ?^>
echo         ^<div class="flex justify-center gap-2 mt-6"^>
echo             ^<?php for ^(^$i = 1; ^$i <= ^$total_pages; ^$i++^): ?^>
echo                 ^<a href="<?php echo url^('admin/bookings?page=' . ^$i . '&status=' . ^$status_filter^); ?^>" 
echo                    class="px-4 py-2 rounded-full border transition-colors
echo                           ^<?php echo ^$i === ^$current_page_num ? 'border-(--color-champagne) text-(--color-champagne)' : 'border-(--color-muted)/30 text-(--color-muted) hover:border-(--color-champagne) hover:text-(--color-ivory)'; ?^>"^>
echo                     ^<?php echo ^$i; ?^>
echo                 ^</a^>
echo             ^<?php endfor; ?^>
echo         ^</div^>
echo     ^<?php endif; ?^>
echo ^</div^>
) > views\admin\bookings.php
echo [OK] views/admin/bookings.php created.

REM ============================================
REM 9. فایل views/admin/content.php
REM ============================================
echo Creating views/admin/content.php ...
(
echo ^<?php
echo // views/admin/content.php
echo // مدیریت محتوا
echo.
echo ^$contents = ^$contents ^?? [];
echo ?^>
echo.
echo ^<div class="container mx-auto px-6 py-28"^>
echo     ^<h1 class="text-3xl font-serif font-light mb-8"^>Manage Content^</h1^>
echo     
echo     ^<div class="glass-card"^>
echo         ^<div class="space-y-4"^>
echo             ^<?php foreach ^(^$contents as ^$key =^> ^$value^): ?^>
echo                 ^<div class="content-item border-b border-(--color-champagne)/10 pb-4"^>
echo                     ^<label class="label-mono block mb-2"^>^<?php echo h^(^$key^); ?^>^</label^>
echo                     ^<textarea class="content-textarea w-full bg-(--color-noir)/50 border border-(--color-champagne)/30 rounded-lg px-4 py-3 text-(--color-ivory) focus:outline-none focus:border-(--color-champagne) transition-colors"
echo                               data-key="<?php echo h^(^$key^); ?^>" 
echo                               rows="2"^>^<?php echo h^(^$value^); ?^>^</textarea^>
echo                     ^<button class="save-content mt-2 label-mono text-xs border border-(--color-champagne) rounded-full px-4 py-1 hover:bg-(--color-champagne) hover:text-(--color-noir) transition-colors"
echo                             data-key="<?php echo h^(^$key^); ?^>"^>
echo                         Save
echo                     ^</button^>
echo                     ^<span class="save-status text-xs text-(--color-muted) ml-2"^>^</span^>
echo                 ^</div^>
echo             ^<?php endforeach; ?^>
echo         ^</div^>
echo     ^</div^>
echo ^</div^>
) > views\admin\content.php
echo [OK] views/admin/content.php created.

REM ============================================
REM 10. فایل views/admin/gallery.php
REM ============================================
echo Creating views/admin/gallery.php ...
(
echo ^<?php
echo // views/admin/gallery.php
echo // مدیریت گالری
echo.
echo ^$images = ^$images ^?? [];
echo ?^>
echo.
echo ^<div class="container mx-auto px-6 py-28"^>
echo     ^<h1 class="text-3xl font-serif font-light mb-8"^>Manage Gallery^</h1^>
echo     
echo     ^<!-- Upload Form --^>
echo     ^<div class="glass-card mb-8"^>
echo         ^<h2 class="text-xl font-serif font-light mb-4"^>Upload New Image^</h2^>
echo         ^<form id="upload-form" enctype="multipart/form-data"^>
echo             ^<?php echo csrf_field^(^); ?^>
echo             ^<div class="grid grid-cols-1 md:grid-cols-2 gap-4"^>
echo                 ^<div^>
echo                     ^<label class="label-mono block mb-2"^>Image File^</label^>
echo                     ^<input type="file" name="image" accept="image/*" required
echo                            class="w-full bg-(--color-noir)/50 border border-(--color-champagne)/30 rounded-lg px-4 py-3 text-(--color-ivory)"^>
echo                 ^</div^>
echo                 ^<div^>
echo                     ^<label class="label-mono block mb-2"^>Alt Text^</label^>
echo                     ^<input type="text" name="alt" placeholder="Image description"
echo                            class="w-full bg-(--color-noir)/50 border border-(--color-champagne)/30 rounded-lg px-4 py-3 text-(--color-ivory) focus:outline-none focus:border-(--color-champagne)"^>
echo                 ^</div^>
echo                 ^<div^>
echo                     ^<label class="label-mono block mb-2"^>Category^</label^>
echo                     ^<input type="text" name="category" placeholder="portrait, brand, etc."
echo                            class="w-full bg-(--color-noir)/50 border border-(--color-champagne)/30 rounded-lg px-4 py-3 text-(--color-ivory) focus:outline-none focus:border-(--color-champagne)"^>
echo                 ^</div^>
echo                 ^<div class="flex items-end"^>
echo                     ^<button type="submit" class="label-mono border border-(--color-champagne) rounded-full px-8 py-3 hover:bg-(--color-champagne) hover:text-(--color-noir) transition-colors"^>
echo                         Upload Image
echo                     ^</button^>
echo                 ^</div^>
echo             ^</div^>
echo             ^<div id="upload-message" class="mt-4 hidden"^>^</div^>
echo         ^</form^>
echo     ^</div^>
echo     
echo     ^<!-- Gallery Grid --^>
echo     ^<div class="grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-4 gap-4"^>
echo         ^<?php foreach ^(^$images as ^$image^): ?^>
echo             ^<div class="gallery-image group relative"^>
echo                 ^<img src="<?php echo h^(^$image['src']^); ?^>" 
echo                      alt="<?php echo h^(^$image['alt']^); ?^>"
echo                      class="w-full h-full object-cover"^>
echo                 ^<div class="absolute inset-0 bg-black/50 opacity-0 group-hover:opacity-100 transition-opacity flex items-center justify-center"^>
echo                     ^<button class="delete-image text-red-400 hover:text-red-300 transition-colors text-2xl"
echo                             data-id="<?php echo h^(^$image['id']^); ?^>"^>
echo                         ^<i class="fas fa-trash"^>^</i^>
echo                     ^</button^>
echo                 ^</div^>
echo                 ^<div class="absolute bottom-0 left-0 right-0 bg-black/70 p-2 text-xs"^>
echo                     ^<span class="label-mono"^>^<?php echo h^(^$image['category']^); ?^>^</span^>
echo                 ^</div^>
echo             ^</div^>
echo         ^<?php endforeach; ?^>
echo     ^</div^>
echo ^</div^>
) > views\admin\gallery.php
echo [OK] views/admin/gallery.php created.

REM ============================================
REM 11. فایل views/admin/login.phpREM ============================================
echo Creating views/admin/login.php ...
(
echo ^<?php
echo // views/admin/login.php
echo // صفحه لاگین ادمین
echo.
echo ^$error = flash_message^('error'^);
echo ^$success = flash_message^('success'^);
echo ?^>
echo.
echo ^<div class="container mx-auto px-6 py-28 max-w-md"^>
echo     ^<div class="glass-card"^>
echo         ^<h1 class="text-3xl font-serif font-light text-center mb-6"^>Admin Login^</h1^>
echo         
echo         ^<?php if ^(^$error^): ?^>
echo             ^<div class="bg-red-500/20 border border-red-500/30 text-red-400 px-4 py-3 rounded-lg mb-4"^>
echo                 ^<?php echo h^(^$error^); ?^>
echo             ^</div^>
echo         ^<?php endif; ?^>
echo         
echo         ^<?php if ^(^$success^): ?^>
echo             ^<div class="bg-green-500/20 border border-green-500/30 text-green-400 px-4 py-3 rounded-lg mb-4"^>
echo                 ^<?php echo h^(^$success^); ?^>
echo             ^</div^>
echo         ^<?php endif; ?^>
echo         
echo         ^<form method="POST" action="<?php echo url^('admin/login-submit'^); ?^>"^>
echo             ^<?php echo csrf_field^(^); ?^>
echo             ^<div class="space-y-4"^>
echo                 ^<div^>
echo                     ^<label class="label-mono block mb-2"^>Username^</label^>
echo                     ^<input type="text" name="username" required
echo                            class="w-full bg-(--color-noir)/50 border border-(--color-champagne)/30 rounded-lg px-4 py-3 text-(--color-ivory) focus:outline-none focus:border-(--color-champagne)"^>
echo                 ^</div^>
echo                 ^<div^>
echo                     ^<label class="label-mono block mb-2"^>Password^</label^>
echo                     ^<input type="password" name="password" required
echo                            class="w-full bg-(--color-noir)/50 border border-(--color-champagne)/30 rounded-lg px-4 py-3 text-(--color-ivory) focus:outline-none focus:border-(--color-champagne)"^>
echo                 ^</div^>
echo                 ^<button type="submit" class="w-full label-mono border border-(--color-champagne) rounded-full px-8 py-3 hover:bg-(--color-champagne) hover:text-(--color-noir) transition-colors"^>
echo                     Login
echo                 ^</button^>
echo             ^</div^>
echo         ^</form^>
echo     ^</div^>
echo ^</div^>
) > views\admin\login.php
echo [OK] views/admin/login.php created.

REM ============================================
REM 12. به‌روزرسانی فایل index.php با مسیرهای جدید
REM ============================================
echo Updating index.php with new routes ...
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
echo spl_autoload_register^(function ^(^$className^) {
echo     ^$file = MODELS_PATH . '/' . ^$className . '.php';
echo     if ^(file_exists^(^$file^)^) {
echo         require_once ^$file;
echo     }
echo }^);
echo.
echo ^$path = parse_url^(^$_SERVER['REQUEST_URI'], PHP_URL_PATH^);
echo ^$path = trim^(^$path, '/'^);
echo.
echo // پردازش درخواست‌های AJAX
echo if ^(strpos^(^$path, 'admin/api/'^) === 0^) {
echo     ^$apiPath = substr^(^$path, 9^);
echo     require_once CONTROLLERS_PATH . '/AdminController.php';
echo     ^$controller = new AdminController^(^);
echo     
echo     switch ^(^$apiPath^) {
echo         case 'booking-submit':
echo             ^$controller-^>submit^(^);
echo             break;
echo         case 'available-times':
echo             ^$controller-^>getAvailableTimes^(^);
echo             break;
echo         case 'update-booking-status':
echo             ^$controller-^>updateBookingStatus^(^);
echo             break;
echo         case 'upload-gallery':
echo             ^$controller-^>uploadGalleryImage^(^);
echo             break;
echo         case 'delete-gallery':
echo             ^$controller-^>deleteGalleryImage^(^);
echo             break;
echo         case 'update-content':
echo             ^$controller-^>updateContent^(^);
echo             break;
echo         default:
echo             http_response_code^(404^);
echo             echo 'API endpoint not found';
echo             break;
echo     }
echo     exit;
echo }
echo.
echo // مسیریابی صفحات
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
echo         if ^(^$_SERVER['REQUEST_METHOD'] === 'POST'^) {
echo             ^$controller-^>submit^(^);
echo         } else {
echo             ^$controller-^>index^(^);
echo         }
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
echo     case 'admin/bookings':
echo         require_once CONTROLLERS_PATH . '/AdminController.php';
echo         ^$controller = new AdminController^(^);
echo         ^$controller-^>bookings^(^);
echo         break;
echo     case 'admin/gallery':
echo         require_once CONTROLLERS_PATH . '/AdminController.php';
echo         ^$controller = new AdminController^(^);
echo         ^$controller-^>gallery^(^);
echo         break;
echo     case 'admin/content':
echo         require_once CONTROLLERS_PATH . '/AdminController.php';
echo         ^$controller = new AdminController^(^);
echo         ^$controller-^>content^(^);
echo         break;
echo     case 'admin/login':
echo         require_once CONTROLLERS_PATH . '/AdminController.php';
echo         ^$controller = new AdminController^(^);
echo         ^$controller-^>login^(^);
echo         break;
echo     case 'admin/login-submit':
echo         require_once CONTROLLERS_PATH . '/AdminController.php';
echo         ^$controller = new AdminController^(^);
echo         ^$controller-^>loginSubmit^(^);
echo         break;
echo     case 'admin/logout':
echo         require_once CONTROLLERS_PATH . '/AdminController.php';
echo         ^$controller = new AdminController^(^);
echo         ^$controller-^>logout^(^);
echo         break;
echo     default:
echo         http_response_code^(404^);
echo         echo '404 - Page not found';
echo         break;
echo }
echo ?^>
) > index.php
echo [OK] index.php updated.

echo.
echo ========================================
echo  All additional files created successfully!
echo ========================================
echo.
echo Files created:
echo - controllers/BookingController.php
echo - controllers/GalleryController.php
echo - controllers/AdminController.php
echo - views/partials/navbar.php
echo - views/booking.php
echo - views/gallery.php
echo - views/admin/index.php
echo - views/admin/bookings.php
echo - views/admin/content.php
echo - views/admin/gallery.php
echo - views/admin/login.php
echo - index.php (updated)
echo.
echo Press any key to exit...
pause >nul