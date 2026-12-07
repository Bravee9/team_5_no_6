<?php
declare(strict_types=1);

require_once __DIR__ . '/../common/api.php';
require_once __DIR__ . '/../common/db.php';
require_once __DIR__ . '/../common/auth.php';
require_once __DIR__ . '/../model/user.php';

/**
 * Unified Login / Logout / Session Status Controller (No1 - Checkpoint T2)
 * Maintainer: Role A (Bui Quang Chien - 23001837)
 */
class AuthController
{
    private UserModel $users;

    public function __construct(UserModel $users)
    {
        $this->users = $users;
    }

    public function me(): void
    {
        $admin = current_admin();
        $user = current_user();
        $csrf = get_csrf_token();

        if ($admin !== null) {
            json_response(true, 'Đã đăng nhập quản trị viên.', [
                'authenticated' => true,
                'role' => 'admin',
                'account' => $admin,
                'csrf_token' => $csrf,
            ]);
        }

        if ($user !== null) {
            json_response(true, 'Đã đăng nhập khách hàng.', [
                'authenticated' => true,
                'role' => 'user',
                'account' => $user,
                'csrf_token' => $csrf,
            ]);
        }

        json_response(true, 'Chưa đăng nhập.', [
            'authenticated' => false,
            'role' => null,
            'account' => null,
            'csrf_token' => $csrf,
        ]);
    }

    public function login(array $input): void
    {
        $errors = [];

        $rawLogin = $input['login_id'] ?? '';
        $loginId = is_string($rawLogin) ? trim($rawLogin) : '';
        if ($loginId === '') {
            $errors['login_id'] = 'Hãy nhập login id';
        } elseif (mb_strlen($loginId, 'UTF-8') < 4) {
            $errors['login_id'] = 'Hãy nhập login id tối thiểu 4 ký tự';
        }

        $rawPassword = $input['password'] ?? '';
        $password = is_string($rawPassword) ? $rawPassword : '';
        if ($password === '') {
            $errors['password'] = 'Hãy nhập password';
        } elseif (mb_strlen($password, 'UTF-8') < 6) {
            $errors['password'] = 'Hãy nhập mật khẩu tối thiểu 6 ký tự';
        }

        if ($errors !== []) {
            throw new ApiException(422, 'Vui lòng kiểm tra thông tin đăng nhập.', $errors);
        }

        start_api_session();

        // Step 1: Always check `users` table first by email
        $user = $this->users->findUserByEmail($loginId);
        if ($user !== null) {
            if (!password_verify($password, (string) $user['password'])) {
                // Do not fall back to admins table when user email exists with wrong password
                throw new ApiException(401, 'Tài khoản hoặc mật khẩu không đúng.');
            }

            $status = (int) $user['status'];
            if ($status === 0) {
                throw new ApiException(403, 'Tài khoản chưa được kích hoạt. Vui lòng kiểm tra email.');
            }
            if ($status === 2) {
                throw new ApiException(403, 'Tài khoản đã bị khóa. Vui lòng liên hệ quản trị viên.');
            }

            session_regenerate_id(true);
            unset($_SESSION['admin']);

            $loginAt = date('Y-m-d H:i');
            $this->users->updateUserLastLogin((int) $user['id']);

            $_SESSION['user'] = [
                'id' => (int) $user['id'],
                'email' => (string) $user['email'],
                'name' => (string) $user['name'],
                'avatar' => (string) $user['avatar'],
                'role' => 'user',
                'login_at' => $loginAt,
            ];
            $csrf = rotate_csrf_token();

            json_response(true, 'Đăng nhập thành công.', [
                'role' => 'user',
                'account' => $_SESSION['user'],
                'csrf_token' => $csrf,
            ]);
        }

        // Step 2: Check `admins` table (only active admins: actived_flag = 1)
        $admin = $this->users->findActiveAdminByLoginId($loginId);
        if ($admin !== null && password_verify($password, (string) $admin['password'])) {
            session_regenerate_id(true);
            unset($_SESSION['user']);

            $loginAt = date('Y-m-d H:i');
            $_SESSION['admin'] = [
                'id' => (int) $admin['id'],
                'login_id' => (string) $admin['login_id'],
                'role' => 'admin',
                'login_at' => $loginAt,
            ];
            $csrf = rotate_csrf_token();

            json_response(true, 'Đăng nhập quản trị viên thành công.', [
                'role' => 'admin',
                'account' => $_SESSION['admin'],
                'csrf_token' => $csrf,
            ]);
        }

        // Never leak whether the account belongs to users or admins
        throw new ApiException(401, 'Tài khoản hoặc mật khẩu không đúng.');
    }

    public function logout(): void
    {
        require_csrf();
        start_api_session();

        unset($_SESSION['admin'], $_SESSION['user']);
        session_regenerate_id(true);
        $csrf = rotate_csrf_token();

        json_response(true, 'Đăng xuất thành công.', [
            'csrf_token' => $csrf,
        ]);
    }
}

if (realpath($_SERVER['SCRIPT_FILENAME'] ?? '') === realpath(__FILE__)) {
    api_init();
    $method = require_method(['GET', 'POST']);
    $action = (string) ($_GET['action'] ?? ($method === 'GET' ? 'me' : 'login'));
    $controller = new AuthController(new UserModel(db()));

    if ($method === 'GET' && $action === 'me') {
        $controller->me();
    } elseif ($method === 'POST' && $action === 'login') {
        $controller->login(read_json_body());
    } elseif ($method === 'POST' && $action === 'logout') {
        $controller->logout();
    } else {
        throw new ApiException(400, 'Hành động xác thực không hợp lệ.');
    }
}
