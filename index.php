<?php

// index.php - نقطه ورود اصلی

require_once __DIR__ . '/config/config.php';
require_once __DIR__ . '/includes/security.php';
require_once __DIR__ . '/includes/functions.php';
require_once __DIR__ . '/config/database.php';

spl_autoload_register(function ($className) {
    $file = MODELS_PATH . '/' . $className . '.php';
    if (file_exists($file)) {
        require_once $file;
    }
});

$path = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);
$path = trim($path, '/');

$basePath = trim(dirname($_SERVER['SCRIPT_NAME']), '/');
if (!empty($basePath) && strpos($path, $basePath) === 0) {
    $path = trim(substr($path, strlen($basePath)), '/');
}

// ============================================================
// API Routes
// ============================================================
if (strpos($path, 'admin/api/') === 0) {
    $apiPath = substr($path, 9);

    // ===== مسیرهای عمومی (بدون لاگین) =====
    $publicApiRoutes = ['booking-submit', 'available-times'];

    if (in_array($apiPath, $publicApiRoutes, true)) {
        require_once CONTROLLERS_PATH . '/BookingController.php';
        $bookingController = new BookingController();

        switch ($apiPath) {
            case 'booking-submit':
                $bookingController->submit();
                break;
            case 'available-times':
                $bookingController->getAvailableTimes();
                break;
        }
        exit;
    }

    // ===== مسیرهای ادمین (نیاز به لاگین) =====
    require_once CONTROLLERS_PATH . '/AdminController.php';
    $controller = new AdminController();

    switch ($apiPath) {
        case 'update-booking-status':
            $controller->updateBookingStatus();
            break;
        case 'upload-gallery':
            $controller->uploadGalleryImage();
            break;
        case 'delete-gallery':
            $controller->deleteGalleryImage();
            break;
        case 'update-content':
            $controller->updateContent();
            break;
        case 'upload-media':
            $controller->uploadMedia();
            break;
        case 'update-hours':
            $controller->updateHours();
            break;
        case 'update-exceptions':
            $controller->updateExceptions();
            break;
        default:
            http_response_code(404);
            echo json_encode(['success' => false, 'message' => 'API not found: ' . $apiPath]);
            break;
    }
    exit;
}

// ============================================================
// Page Routes
// ============================================================
try {
    switch ($path) {
        case '':
        case 'home':
        case 'index':
            require_once CONTROLLERS_PATH . '/HomeController.php';
            (new HomeController())->index();
            break;

        case 'booking':
            require_once CONTROLLERS_PATH . '/BookingController.php';
            $ctrl = new BookingController();
            if ($_SERVER['REQUEST_METHOD'] === 'POST') {
                $ctrl->submit();
            } else {
                $ctrl->index();
            }
            break;

        case 'gallery':
            require_once CONTROLLERS_PATH . '/GalleryController.php';
            (new GalleryController())->index();
            break;

        case 'about':
            require_once CONTROLLERS_PATH . '/HomeController.php';
            (new HomeController())->about();
            break;

        case 'admin':
            require_once CONTROLLERS_PATH . '/AdminController.php';
            (new AdminController())->index();
            break;

        case 'admin/bookings':
            require_once CONTROLLERS_PATH . '/AdminController.php';
            (new AdminController())->bookings();
            break;

        case 'admin/gallery':
            require_once CONTROLLERS_PATH . '/AdminController.php';
            (new AdminController())->gallery();
            break;

        case 'admin/content':
            require_once CONTROLLERS_PATH . '/AdminController.php';
            (new AdminController())->content();
            break;

        case 'admin/media':
            require_once CONTROLLERS_PATH . '/AdminController.php';
            (new AdminController())->media();
            break;

        case 'admin/hours':
            require_once CONTROLLERS_PATH . '/AdminController.php';
            (new AdminController())->hours();
            break;

        case 'admin/login':
            require_once CONTROLLERS_PATH . '/AdminController.php';
            (new AdminController())->login();
            break;

        case 'admin/login-submit':
            require_once CONTROLLERS_PATH . '/AdminController.php';
            (new AdminController())->loginSubmit();
            break;

        case 'admin/logout':
            require_once CONTROLLERS_PATH . '/AdminController.php';
            (new AdminController())->logout();
            break;

        default:
            http_response_code(404);
            echo '<h1 style="color:#f4f1ea;text-align:center;padding:5rem;font-family:Cormorant Garamond,serif;">صفحه پیدا نشد</h1>';
            break;
    }
} catch (Exception $e) {

    error_log('Routing error: ' . $e->getMessage());

    echo '
    <div style="
        direction:ltr;
        background:#111;
        color:#fff;
        padding:30px;
        margin:30px;
        border-radius:10px;
        font-family:monospace;
        white-space:pre-wrap;
    ">
    <h2 style="color:#c8a862;">SERVER ERROR</h2>
    ';

    echo htmlspecialchars($e->getMessage());

    echo '

    <hr style="margin:20px 0;border-color:#333;">

    ';

    echo htmlspecialchars($e->getTraceAsString());

    echo '
    </div>
    ';

    exit;
}

?>