<?php
declare(strict_types=1);

require_once __DIR__ . '/api.php';
require_once __DIR__ . '/db.php';

/**
 * Shared Session, RBAC, and CSRF Helpers
 * Maintainer: Role A (Bui Quang Chien - 23001837)
 *
 * Enforces strict separation between $_SESSION['admin'] and $_SESSION['user']
 * and re-verifies account status against MySQL on every request.
 */
function start_api_session(): void
{
    if (session_status() === PHP_SESSION_ACTIVE) {
        return;
    }

    session_set_cookie_params([
        'lifetime' => 0,
        'path' => '/',
        'httponly' => true,
        'samesite' => 'Lax',
        'secure' => !empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off',
    ]);
    ini_set('session.use_strict_mode', '1');
    session_start();
}

function get_csrf_token(): string
{
    start_api_session();
    if (empty($_SESSION['csrf_token']) || !is_string($_SESSION['csrf_token'])) {
        $_SESSION['csrf_token'] = bin2hex(random_bytes(32));
    }
    return $_SESSION['csrf_token'];
}

function rotate_csrf_token(): string
{
    start_api_session();
    $_SESSION['csrf_token'] = bin2hex(random_bytes(32));
    return $_SESSION['csrf_token'];
}

function require_csrf(): void
{
    start_api_session();
    $expected = $_SESSION['csrf_token'] ?? '';
    $provided = $_SERVER['HTTP_X_CSRF_TOKEN'] ?? '';

    if (!is_string($expected) || $expected === '' || !is_string($provided) || !hash_equals($expected, $provided)) {
        throw new ApiException(403, 'Phiên làm việc không hợp lệ (CSRF). Vui lòng tải lại trang.');
    }
}

/**
 * Return validated current admin session (re-checking admins.actived_flag = 1), or null.
 */
function current_admin(?PDO $pdo = null): ?array
{
    start_api_session();
    $sessionAdmin = $_SESSION['admin'] ?? null;
    if (!is_array($sessionAdmin) || empty($sessionAdmin['id'])) {
        return null;
    }

    $conn = $pdo ?? db();
    $stmt = $conn->prepare('SELECT id, login_id, actived_flag FROM admins WHERE id = :id LIMIT 1');
    $stmt->execute(['id' => (int) $sessionAdmin['id']]);
    $row = $stmt->fetch();

    if ($row === false || (int) $row['actived_flag'] !== 1) {
        unset($_SESSION['admin']);
        return null;
    }

    $_SESSION['admin']['login_id'] = (string) $row['login_id'];
    return $_SESSION['admin'];
}

/**
 * Return validated current user session (re-checking users.status = 1), or null.
 */
function current_user(?PDO $pdo = null): ?array
{
    start_api_session();
    $sessionUser = $_SESSION['user'] ?? null;
    if (!is_array($sessionUser) || empty($sessionUser['id'])) {
        return null;
    }

    $conn = $pdo ?? db();
    $stmt = $conn->prepare('SELECT id, email, name, avatar, status FROM users WHERE id = :id LIMIT 1');
    $stmt->execute(['id' => (int) $sessionUser['id']]);
    $row = $stmt->fetch();

    if ($row === false || (int) $row['status'] !== 1) {
        unset($_SESSION['user']);
        return null;
    }

    $_SESSION['user']['email'] = (string) $row['email'];
    $_SESSION['user']['name'] = (string) $row['name'];
    $_SESSION['user']['avatar'] = (string) $row['avatar'];
    return $_SESSION['user'];
}

/**
 * Enforce Admin authentication on server side.
 * Returns 401 when unauthenticated/locked, 403 when authenticated as User.
 */
function require_admin(?PDO $pdo = null): array
{
    $conn = $pdo ?? db();
    $admin = current_admin($conn);
    if ($admin !== null) {
        return $admin;
    }

    if (current_user($conn) !== null) {
        throw new ApiException(403, 'Bạn không có quyền truy cập chức năng quản trị.');
    }

    throw new ApiException(401, 'Bạn cần đăng nhập tài khoản quản trị để truy cập.');
}

/**
 * Enforce User authentication on server side.
 * Returns 401 when unauthenticated/locked, 403 when authenticated as Admin.
 */
function require_user(?PDO $pdo = null): array
{
    $conn = $pdo ?? db();
    $user = current_user($conn);
    if ($user !== null) {
        return $user;
    }

    if (current_admin($conn) !== null) {
        throw new ApiException(403, 'Chức năng này chỉ dành cho tài khoản khách hàng.');
    }

    throw new ApiException(401, 'Vui lòng đăng nhập để tiếp tục.');
}
