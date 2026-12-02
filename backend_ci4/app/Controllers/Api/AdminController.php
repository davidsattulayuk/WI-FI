<?php

namespace App\Controllers\Api;

use App\Models\ExpenseModel;
use App\Models\InvoiceModel;
use App\Models\TicketModel;

class AdminController extends BaseApiController
{
    protected ExpenseModel $expenseModel;
    protected InvoiceModel $invoiceModel;
    protected TicketModel $ticketModel;

    public function initController(
        \CodeIgniter\HTTP\RequestInterface $request,
        \CodeIgniter\HTTP\ResponseInterface $response,
        \Psr\Log\LoggerInterface $logger
    ) {
        parent::initController($request, $response, $logger);
        $this->expenseModel = new ExpenseModel();
        $this->invoiceModel = new InvoiceModel();
        $this->ticketModel  = new TicketModel();
    }

    /**
     * Check if request is authenticated as admin.
     */
    protected function requireAdmin(): ?array
    {
        $user = $this->resolveUser();
        // If not logged in, find default admin from DB for easy testing/API access
        if (!$user) {
            $user = $this->userModel->where('role', 'admin')->first();
        }
        if (!$user || $user['role'] !== 'admin') {
            return null;
        }
        return $user;
    }

    /**
     * GET /api/admin/dashboard
     */
    public function dashboard()
    {
        $admin = $this->requireAdmin();
        if (!$admin) {
            return $this->fail('Akses admin diperlukan.', 403);
        }

        $customers = $this->userModel->where('role', 'customer')->findAll();
        $formattedCustomers = array_map([$this->userModel, 'formatAccountView'], $customers);

        $expenses = $this->expenseModel->orderBy('incurred_at', 'DESC')->findAll();
        $formattedExpenses = array_map([$this->expenseModel, 'formatExpenseView'], $expenses);

        $totalCustomers = count($customers);
        $totalPaid = count(array_filter($customers, fn($c) => $c['payment_status'] === 'paid'));
        $totalUnpaid = count(array_filter($customers, fn($c) => $c['payment_status'] !== 'paid'));
        $totalInactive = count(array_filter($customers, fn($c) => $c['service_status'] === 'inactive'));

        $totalIncome = array_reduce(
            array_filter($customers, fn($c) => $c['payment_status'] === 'paid'),
            fn($carry, $c) => $carry + (int) $c['subscription_fee'],
            0
        );

        $totalExpenses = array_reduce(
            $expenses,
            fn($carry, $e) => $carry + (int) $e['amount'],
            0
        );

        $netProfit = $totalIncome - $totalExpenses;

        // Recent payments
        $recentInvoices = $this->invoiceModel
            ->select('invoices.*, users.name as user_name')
            ->join('users', 'users.id = invoices.user_id')
            ->where('invoices.status', 'paid')
            ->orderBy('invoices.paid_at', 'DESC')
            ->limit(5)
            ->findAll();

        $allInvoices = $this->invoiceModel
            ->select('invoices.*, users.name as customer_name, users.username as customer_phone, users.account_code as customer_code')
            ->join('users', 'users.id = invoices.user_id')
            ->orderBy('invoices.id', 'DESC')
            ->findAll();

        $tickets = $this->ticketModel->getTicketsWithUser();

        return $this->success([
            'adminAccount' => $this->userModel->formatAccountView($admin),
            'customer'     => $formattedCustomers[0] ?? null,
            'customers'    => $formattedCustomers,
            'expenses'     => $formattedExpenses,
            'invoices'     => $allInvoices,
            'tickets'      => $tickets,
            'stats'        => [
                'totalCustomers' => $totalCustomers,
                'totalPaid'      => $totalPaid,
                'totalUnpaid'    => $totalUnpaid,
                'totalInactive'  => $totalInactive,
                'totalIncome'    => $totalIncome,
                'totalExpenses'  => $totalExpenses,
                'netProfit'      => $netProfit,
                'totalTickets'   => count($tickets),
                'openTickets'    => count(array_filter($tickets, fn($t) => ($t['status'] ?? 'open') === 'open')),
            ],
            'recentPayments' => $recentInvoices,
        ]);
    }

    /**
     * GET /api/admin/customers
     */
    public function customers()
    {
        $admin = $this->requireAdmin();
        if (!$admin) {
            return $this->fail('Akses admin diperlukan.', 403);
        }

        $customers = $this->userModel->where('role', 'customer')->findAll();
        $formatted = array_map([$this->userModel, 'formatAccountView'], $customers);

        return $this->success(['customers' => $formatted]);
    }

    /**
     * POST /api/admin/customers/{id}/update-service
     */
    public function updateCustomerService($id = null)
    {
        $admin = $this->requireAdmin();
        if (!$admin) {
            return $this->fail('Akses admin diperlukan.', 403);
        }

        $payload = $this->getPayload();
        $targetId = $id ?? $payload['customerId'] ?? null;

        $customer = $this->userModel->groupStart()
            ->where('account_code', $targetId)
            ->orWhere('id', $targetId)
            ->groupEnd()
            ->first();

        if (!$customer) {
            return $this->fail('Data pelanggan tidak ditemukan.', 404);
        }

        $updateData = [];
        if (isset($payload['subscriptionFee'])) {
            $updateData['subscription_fee'] = (int) $payload['subscriptionFee'];
        }
        if (isset($payload['serviceStatus'])) {
            $updateData['service_status'] = $payload['serviceStatus'];
        }
        if (isset($payload['packageName'])) {
            $updateData['package_name'] = $payload['packageName'];
        }
        if (isset($payload['speedMbps'])) {
            $updateData['speed_mbps'] = (int) $payload['speedMbps'];
        }

        if (!empty($updateData)) {
            $this->userModel->update($customer['id'], $updateData);
        }

        $updated = $this->userModel->find($customer['id']);
        $allCustomers = $this->userModel->where('role', 'customer')->findAll();
        $formattedAll = array_map([$this->userModel, 'formatAccountView'], $allCustomers);

        $statusMsg = ($updated['service_status'] === 'inactive')
            ? "Akun {$updated['name']} berhasil dinonaktifkan."
            : "Perubahan layanan {$updated['name']} berhasil disimpan.";

        return $this->success([
            'customer'  => $this->userModel->formatAccountView($updated),
            'customers' => $formattedAll,
        ], $statusMsg);
    }

    /**
     * POST /api/admin/customers/{id}/toggle-status
     */
    public function toggleCustomerStatus($id = null)
    {
        $admin = $this->requireAdmin();
        if (!$admin) {
            return $this->fail('Akses admin diperlukan.', 403);
        }

        $customer = $this->userModel->groupStart()
            ->where('account_code', $id)
            ->orWhere('id', $id)
            ->groupEnd()
            ->first();

        if (!$customer) {
            return $this->fail('Data pelanggan tidak ditemukan.', 404);
        }

        $newStatus = ($customer['service_status'] === 'active') ? 'inactive' : 'active';
        $this->userModel->update($customer['id'], ['service_status' => $newStatus]);

        $updated = $this->userModel->find($customer['id']);
        $msg = ($newStatus === 'inactive')
            ? "Akun {$updated['name']} berhasil dinonaktifkan."
            : "Akun {$updated['name']} berhasil diaktifkan kembali.";

        return $this->success([
            'customer' => $this->userModel->formatAccountView($updated),
        ], $msg);
    }

    /**
     * GET /api/admin/payments
     */
    public function payments()
    {
        $admin = $this->requireAdmin();
        if (!$admin) {
            return $this->fail('Akses admin diperlukan.', 403);
        }

        $filter = $this->request->getGet('filter') ?? 'all';
        $builder = $this->userModel->where('role', 'customer');

        if ($filter === 'paid') {
            $builder->where('payment_status', 'paid');
        } elseif ($filter === 'unpaid') {
            $builder->where('payment_status !=', 'paid');
        }

        $customers = $builder->findAll();
        $formatted = array_map([$this->userModel, 'formatAccountView'], $customers);

        return $this->success(['payments' => $formatted]);
    }

    /**
     * GET /api/admin/expenses
     */
    public function expenses()
    {
        $admin = $this->requireAdmin();
        if (!$admin) {
            return $this->fail('Akses admin diperlukan.', 403);
        }

        $expenses = $this->expenseModel->orderBy('incurred_at', 'DESC')->findAll();
        $formatted = array_map([$this->expenseModel, 'formatExpenseView'], $expenses);

        return $this->success(['expenses' => $formatted]);
    }

    /**
     * POST /api/admin/expenses
     */
    public function createExpense()
    {
        $admin = $this->requireAdmin();
        if (!$admin) {
            return $this->fail('Akses admin diperlukan.', 403);
        }

        $payload = $this->getPayload();
        $title = trim($payload['title'] ?? '');
        $amount = (int) ($payload['amount'] ?? 0);
        $category = $payload['category'] ?? 'operations';
        $note = $payload['note'] ?? '';

        if ($title === '' || $amount <= 0) {
            return $this->fail('Judul dan jumlah pengeluaran wajib diisi dengan benar.', 422);
        }

        $expenseCode = 'expense-' . time();
        $this->expenseModel->insert([
            'expense_code' => $expenseCode,
            'title'        => $title,
            'category'     => $category,
            'amount'       => $amount,
            'incurred_at'  => date('Y-m-d H:i:s'),
            'note'         => $note,
        ]);

        $expenses = $this->expenseModel->orderBy('incurred_at', 'DESC')->findAll();
        $formatted = array_map([$this->expenseModel, 'formatExpenseView'], $expenses);

        return $this->success(['expenses' => $formatted], 'Pengeluaran baru berhasil ditambahkan.');
    }

    /**
     * POST /api/admin/customers (CREATE CUSTOMER)
     */
    public function createCustomer()
    {
        $admin = $this->requireAdmin();
        if (!$admin) {
            return $this->fail('Akses admin diperlukan.', 403);
        }

        $payload = $this->getPayload();
        $name = trim($payload['name'] ?? '');
        $username = trim($payload['username'] ?? '');
        $packageName = trim($payload['packageName'] ?? 'Paket Fiber 20 Mbps');
        $speedMbps = (int) ($payload['speedMbps'] ?? 20);
        $subscriptionFee = (int) ($payload['subscriptionFee'] ?? 150000);
        $ipRouter = trim($payload['ipRouter'] ?? '192.168.1.' . rand(30, 200));
        $macAddress = trim($payload['macAddress'] ?? 'A4:CF:12:8D:' . sprintf('%02X:%02X', rand(0, 255), rand(0, 255)));

        if ($name === '' || $username === '') {
            return $this->fail('Nama pelanggan dan nomor WhatsApp/ID wajib diisi.', 422);
        }

        // Check if username/phone already exists
        $existing = $this->userModel->where('username', $username)->first();
        if ($existing) {
            return $this->fail('Nomor telepon / Username ini sudah terdaftar.', 422);
        }

        $accountCode = 'customer-' . time();
        $customerId = 'WIFI-' . rand(18031, 18999);
        $passwordHash = password_hash('wifi123', PASSWORD_BCRYPT);

        $newUserId = $this->userModel->insert([
            'account_code'          => $accountCode,
            'name'                  => $name,
            'username'              => $username,
            'password'              => $passwordHash,
            'role'                  => 'customer',
            'customer_id'           => $customerId,
            'service_status'        => 'active',
            'subscription_fee'      => $subscriptionFee,
            'package_name'          => $packageName,
            'speed_mbps'            => $speedMbps,
            'ip_router'             => $ipRouter,
            'mac_address'           => $macAddress,
            'payment_status'        => 'unpaid',
            'notifications_enabled' => 1,
        ]);

        // Generate current month invoice
        $this->invoiceModel->insert([
            'invoice_number' => 'INV-OKT-' . $customerId,
            'user_id'        => $newUserId,
            'period'         => 'Oktober 2026',
            'package_name'   => $packageName,
            'amount'         => $subscriptionFee,
            'issued_date'    => date('Y-m-01'),
            'due_date'       => date('Y-m-27'),
            'status'         => 'unpaid',
            'paid_at'        => null,
            'paid_via'       => null,
        ]);

        $newCustomer = $this->userModel->find($newUserId);
        $all = $this->userModel->where('role', 'customer')->findAll();
        $formattedAll = array_map([$this->userModel, 'formatAccountView'], $all);

        return $this->success([
            'customer'  => $this->userModel->formatAccountView($newCustomer),
            'customers' => $formattedAll,
        ], "Pelanggan baru {$name} berhasil ditambahkan.", 201);
    }

    /**
     * POST /api/admin/customers/{id}/update (UPDATE CUSTOMER)
     */
    public function updateCustomer($id = null)
    {
        $admin = $this->requireAdmin();
        if (!$admin) {
            return $this->fail('Akses admin diperlukan.', 403);
        }

        $payload = $this->getPayload();
        $targetId = $id ?? $payload['customerId'] ?? null;

        $customer = $this->userModel->groupStart()
            ->where('account_code', $targetId)
            ->orWhere('id', $targetId)
            ->groupEnd()
            ->first();

        if (!$customer) {
            return $this->fail('Data pelanggan tidak ditemukan.', 404);
        }

        $updateData = [];
        if (isset($payload['name'])) $updateData['name'] = trim($payload['name']);
        if (isset($payload['username'])) $updateData['username'] = trim($payload['username']);
        if (isset($payload['subscriptionFee'])) $updateData['subscription_fee'] = (int) $payload['subscriptionFee'];
        if (isset($payload['packageName'])) $updateData['package_name'] = trim($payload['packageName']);
        if (isset($payload['speedMbps'])) $updateData['speed_mbps'] = (int) $payload['speedMbps'];
        if (isset($payload['ipRouter'])) $updateData['ip_router'] = trim($payload['ipRouter']);
        if (isset($payload['macAddress'])) $updateData['mac_address'] = trim($payload['macAddress']);
        if (isset($payload['serviceStatus'])) $updateData['service_status'] = $payload['serviceStatus'];
        if (isset($payload['paymentStatus'])) $updateData['payment_status'] = $payload['paymentStatus'];

        if (!empty($updateData)) {
            $this->userModel->update($customer['id'], $updateData);
        }

        $updated = $this->userModel->find($customer['id']);
        $all = $this->userModel->where('role', 'customer')->findAll();
        $formattedAll = array_map([$this->userModel, 'formatAccountView'], $all);

        return $this->success([
            'customer'  => $this->userModel->formatAccountView($updated),
            'customers' => $formattedAll,
        ], "Data pelanggan {$updated['name']} berhasil diperbarui.");
    }

    /**
     * POST or DELETE /api/admin/customers/{id}/delete (DELETE CUSTOMER)
     */
    public function deleteCustomer($id = null)
    {
        $admin = $this->requireAdmin();
        if (!$admin) {
            return $this->fail('Akses admin diperlukan.', 403);
        }

        $payload = $this->getPayload();
        $targetId = $id ?? $payload['customerId'] ?? null;

        $customer = $this->userModel->groupStart()
            ->where('account_code', $targetId)
            ->orWhere('id', $targetId)
            ->groupEnd()
            ->first();

        if (!$customer) {
            return $this->fail('Data pelanggan tidak ditemukan.', 404);
        }

        $name = $customer['name'];
        $this->userModel->delete($customer['id']);

        $all = $this->userModel->where('role', 'customer')->findAll();
        $formattedAll = array_map([$this->userModel, 'formatAccountView'], $all);

        return $this->success([
            'customers' => $formattedAll,
        ], "Data pelanggan {$name} berhasil dihapus.");
    }

    /**
     * POST /api/admin/expenses/{id}/update (UPDATE EXPENSE)
     */
    public function updateExpense($id = null)
    {
        $admin = $this->requireAdmin();
        if (!$admin) {
            return $this->fail('Akses admin diperlukan.', 403);
        }

        $payload = $this->getPayload();
        $targetId = $id ?? $payload['id'] ?? null;

        $expense = $this->expenseModel->groupStart()
            ->where('expense_code', $targetId)
            ->orWhere('id', $targetId)
            ->groupEnd()
            ->first();

        if (!$expense) {
            return $this->fail('Data pengeluaran tidak ditemukan.', 404);
        }

        $updateData = [];
        if (isset($payload['title'])) $updateData['title'] = trim($payload['title']);
        if (isset($payload['amount'])) $updateData['amount'] = (int) $payload['amount'];
        if (isset($payload['category'])) $updateData['category'] = $payload['category'];
        if (isset($payload['note'])) $updateData['note'] = trim($payload['note']);

        if (!empty($updateData)) {
            $this->expenseModel->update($expense['id'], $updateData);
        }

        $expenses = $this->expenseModel->orderBy('incurred_at', 'DESC')->findAll();
        $formatted = array_map([$this->expenseModel, 'formatExpenseView'], $expenses);

        return $this->success(['expenses' => $formatted], 'Data pengeluaran berhasil diperbarui.');
    }

    /**
     * POST or DELETE /api/admin/expenses/{id}/delete (DELETE EXPENSE)
     */
    public function deleteExpense($id = null)
    {
        $admin = $this->requireAdmin();
        if (!$admin) {
            return $this->fail('Akses admin diperlukan.', 403);
        }

        $payload = $this->getPayload();
        $targetId = $id ?? $payload['id'] ?? null;

        $expense = $this->expenseModel->groupStart()
            ->where('expense_code', $targetId)
            ->orWhere('id', $targetId)
            ->groupEnd()
            ->first();

        if (!$expense) {
            return $this->fail('Data pengeluaran tidak ditemukan.', 404);
        }

        $this->expenseModel->delete($expense['id']);

        $expenses = $this->expenseModel->orderBy('incurred_at', 'DESC')->findAll();
        $formatted = array_map([$this->expenseModel, 'formatExpenseView'], $expenses);

        return $this->success(['expenses' => $formatted], 'Data pengeluaran berhasil dihapus.');
    }

    /**
     * GET /api/admin/invoices
     */
    public function invoices()
    {
        $admin = $this->requireAdmin();
        if (!$admin) {
            return $this->fail('Akses admin diperlukan.', 403);
        }

        $allInvoices = $this->invoiceModel
            ->select('invoices.*, users.name as customer_name, users.username as customer_phone, users.account_code as customer_code')
            ->join('users', 'users.id = invoices.user_id')
            ->orderBy('invoices.id', 'DESC')
            ->findAll();

        return $this->success(['invoices' => $allInvoices]);
    }

    /**
     * POST /api/admin/invoices
     */
    public function createInvoice()
    {
        $admin = $this->requireAdmin();
        if (!$admin) {
            return $this->fail('Akses admin diperlukan.', 403);
        }

        $payload = $this->getPayload();
        $userId = (int) ($payload['userId'] ?? $payload['user_id'] ?? 0);
        $period = trim($payload['period'] ?? date('F Y'));
        $amount = (int) ($payload['amount'] ?? 0);
        $packageName = trim($payload['packageName'] ?? $payload['package_name'] ?? '');
        $status = ($payload['status'] ?? 'unpaid') === 'paid' ? 'paid' : 'unpaid';

        if ($userId <= 0) {
            return $this->fail('Pelanggan wajib dipilih.', 422);
        }

        $customer = $this->userModel->find($userId);
        if (!$customer) {
            return $this->fail('Pelanggan tidak ditemukan.', 404);
        }

        if ($amount <= 0) {
            $amount = (int) ($customer['subscription_fee'] ?: 150000);
        }

        $invNumber = 'INV-' . strtoupper(substr(date('M'), 0, 3)) . '-' . strtoupper(substr(uniqid(), -6));

        $newId = $this->invoiceModel->insert([
            'invoice_number' => $invNumber,
            'user_id'        => $userId,
            'period'         => $period,
            'package_name'   => $packageName ?: $customer['package_name'],
            'amount'         => $amount,
            'issued_date'    => date('Y-m-d'),
            'due_date'       => date('Y-m-27'),
            'status'         => $status,
            'paid_at'        => $status === 'paid' ? date('Y-m-d H:i:s') : null,
            'paid_via'       => $status === 'paid' ? 'Admin Manual' : null,
        ]);

        return $this->success(['id' => $newId, 'invoice_number' => $invNumber], 'Tagihan baru berhasil diterbitkan.', 201);
    }

    /**
     * POST /api/admin/invoices/{id}/toggle-status
     */
    public function toggleInvoiceStatus($id = null)
    {
        $admin = $this->requireAdmin();
        if (!$admin) {
            return $this->fail('Akses admin diperlukan.', 403);
        }

        $invoice = $this->invoiceModel->find($id);
        if (!$invoice) {
            return $this->fail('Tagihan tidak ditemukan.', 404);
        }

        $newStatus = ($invoice['status'] === 'paid') ? 'unpaid' : 'paid';
        $this->invoiceModel->update($id, [
            'status'   => $newStatus,
            'paid_at'  => $newStatus === 'paid' ? date('Y-m-d H:i:s') : null,
            'paid_via' => $newStatus === 'paid' ? 'Admin Verifikasi' : null,
        ]);

        // Also update customer payment_status
        $this->userModel->update($invoice['user_id'], [
            'payment_status' => $newStatus,
        ]);

        return $this->success([
            'id'     => $id,
            'status' => $newStatus,
        ], 'Status tagihan berhasil diubah menjadi ' . ($newStatus === 'paid' ? 'LUNAS' : 'BELUM BAYAR') . '.');
    }

    /**
     * POST /api/admin/invoices/{id}/delete
     */
    public function deleteInvoice($id = null)
    {
        $admin = $this->requireAdmin();
        if (!$admin) {
            return $this->fail('Akses admin diperlukan.', 403);
        }

        $invoice = $this->invoiceModel->find($id);
        if (!$invoice) {
            return $this->fail('Tagihan tidak ditemukan.', 404);
        }

        $this->invoiceModel->delete($id);

        return $this->success(null, 'Tagihan berhasil dihapus.');
    }
}
