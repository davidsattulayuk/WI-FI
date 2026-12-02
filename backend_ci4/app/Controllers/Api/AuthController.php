<?php

namespace App\Controllers\Api;

use App\Models\ExpenseModel;

class AuthController extends BaseApiController
{
    /**
     * POST /api/auth/login
     * Supports customer login (via name/phone/customerId) and admin login.
     */
    public function login()
    {
        $payload = $this->getPayload();
        $username = trim($payload['username'] ?? $payload['adminId'] ?? '');
        $password = (string) ($payload['password'] ?? $payload['adminPassword'] ?? '');

        if ($username === '' || $password === '') {
            return $this->fail('Nama / ID dan kata sandi wajib diisi.', 422);
        }

        // 1. Check for Admin Login
        if (strtolower($username) === 'admin') {
            $admin = $this->userModel->where('role', 'admin')->first();
            $valid = false;
            if ($admin) {
                $valid = ($password === 'admin123' || password_verify($password, $admin['password']));
            }

            if ($valid && $admin) {
                session()->set('logged_user_code', $admin['account_code']);

                $custRows = $this->userModel->where('role', 'customer')->findAll();
                $formattedCustomers = array_map([$this->userModel, 'formatAccountView'], $custRows);

                $expenseModel = new ExpenseModel();
                $expRows = $expenseModel->orderBy('incurred_at', 'DESC')->findAll();
                $formattedExpenses = array_map([$expenseModel, 'formatExpenseView'], $expRows);

                return $this->success([
                    'account'   => $this->userModel->formatAccountView($admin),
                    'customer'  => $formattedCustomers[0] ?? null,
                    'customers' => $formattedCustomers,
                    'expenses'  => $formattedExpenses,
                ], 'Login admin berhasil.');
            }

            return $this->fail('Password admin tidak sesuai.');
        }

        // 2. Check for Customer Login
        $customer = $this->userModel->findByLoginIdentifier($username);

        if (!$customer || $customer['role'] !== 'customer') {
            return $this->fail('Nama, nomor telepon/ID, atau kata sandi tidak sesuai.');
        }

        // Check password ('wifi123' demo or password_verify)
        $passwordMatches = ($password === 'wifi123' || password_verify($password, $customer['password']));
        if (!$passwordMatches) {
            return $this->fail('Nama, nomor telepon/ID, atau kata sandi tidak sesuai.');
        }

        // Check if service is disabled
        if ($customer['service_status'] === 'inactive') {
            return $this->fail('Akun ini dinonaktifkan. Hubungi admin WIFI.net.', 403);
        }

        session()->set('logged_user_code', $customer['account_code']);

        return $this->success([
            'account' => $this->userModel->formatAccountView($customer),
        ], 'Login pelanggan berhasil.');
    }

    /**
     * POST /api/auth/logout
     */
    public function logout()
    {
        session()->remove('logged_user_code');
        session()->destroy();
        return $this->success([], 'Berhasil keluar.');
    }

    /**
     * GET /api/auth/me
     */
    public function me()
    {
        $user = $this->resolveUser();
        if (!$user) {
            return $this->fail('Sesi Anda telah berakhir atau ID pengguna tidak ditemukan.', 401);
        }

        return $this->success([
            'account' => $this->userModel->formatAccountView($user),
        ]);
    }

    /**
     * POST /api/auth/change-password
     */
    public function changePassword()
    {
        $user = $this->resolveUser();
        if (!$user) {
            return $this->fail('Sesi Anda telah berakhir.', 401);
        }

        $payload = $this->getPayload();
        $newPassword = trim($payload['newPassword'] ?? '');
        $otp = trim($payload['otp'] ?? '');
        $currentPassword = (string) ($payload['currentPassword'] ?? '');

        if (strlen($newPassword) < 6) {
            return $this->fail('Kata sandi baru minimal 6 karakter.', 422);
        }

        if ($user['role'] === 'customer') {
            // Customer requires OTP (123456)
            if ($otp !== '123456') {
                return $this->fail('Kode OTP tidak sesuai atau sudah kedaluwarsa.', 422);
            }
        } else {
            // Admin requires currentPassword ('admin123' or password_verify)
            $isCorrect = ($currentPassword === 'admin123' || password_verify($currentPassword, $user['password']));
            if (!$isCorrect) {
                return $this->fail('Kata sandi admin saat ini tidak sesuai.', 422);
            }
        }

        // Update password
        $this->userModel->update($user['id'], [
            'password' => password_hash($newPassword, PASSWORD_BCRYPT),
        ]);

        return $this->success([], 'Kata sandi berhasil diperbarui.');
    }
}
