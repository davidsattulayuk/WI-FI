<?php

namespace App\Controllers\Api;

use App\Models\InvoiceModel;
use App\Models\PaymentMethodModel;

class CustomerController extends BaseApiController
{
    protected InvoiceModel $invoiceModel;
    protected PaymentMethodModel $paymentMethodModel;

    public function initController(
        \CodeIgniter\HTTP\RequestInterface $request,
        \CodeIgniter\HTTP\ResponseInterface $response,
        \Psr\Log\LoggerInterface $logger
    ) {
        parent::initController($request, $response, $logger);
        $this->invoiceModel = new InvoiceModel();
        $this->paymentMethodModel = new PaymentMethodModel();
    }

    /**
     * GET /api/customer/dashboard
     */
    public function dashboard()
    {
        $user = $this->resolveUser();
        if (!$user) {
            return $this->fail('Sesi pengguna tidak valid.', 401);
        }

        $invoices = $this->invoiceModel->getInvoicesByUserId((int) $user['id']);
        $latestInvoice = $invoices[0] ?? null;

        return $this->success([
            'account'       => $this->userModel->formatAccountView($user),
            'settled'       => ($user['payment_status'] === 'paid'),
            'latestInvoice' => $latestInvoice,
            'dueInfo'       => [
                'period'  => 'Oktober 2026',
                'dueDate' => '27/10/2026',
                'amount'  => (int) $user['subscription_fee'],
            ],
        ]);
    }

    /**
     * GET /api/customer/billing
     */
    public function billing()
    {
        $user = $this->resolveUser();
        if (!$user) {
            return $this->fail('Sesi pengguna tidak valid.', 401);
        }

        $invoices = $this->invoiceModel->getInvoicesByUserId((int) $user['id']);

        return $this->success([
            'account'  => $this->userModel->formatAccountView($user),
            'settled'  => ($user['payment_status'] === 'paid'),
            'invoices' => $invoices,
        ]);
    }

    /**
     * POST /api/customer/pay
     * Simulate or complete payment for current subscription bill.
     */
    public function pay()
    {
        $user = $this->resolveUser();
        if (!$user) {
            return $this->fail('Sesi pelanggan diperlukan untuk menyelesaikan pembayaran.', 401);
        }

        if ($user['role'] !== 'customer') {
            return $this->fail('Hanya pelanggan yang dapat menyelesaikan pembayaran.');
        }

        $payload = $this->getPayload();
        $method = $payload['method'] ?? 'QRIS';
        $period = $payload['period'] ?? 'Oktober 2026';

        // 1. Update user payment_status to 'paid'
        $this->userModel->update($user['id'], [
            'payment_status' => 'paid',
        ]);

        // 2. Update invoice status for this period
        $invoice = $this->invoiceModel->getInvoiceByPeriod((int) $user['id'], $period);
        if ($invoice) {
            $this->invoiceModel->update($invoice['id'], [
                'status'   => 'paid',
                'paid_at'  => date('Y-m-d H:i:s'),
                'paid_via' => strtoupper($method),
            ]);
        }

        $updatedUser = $this->userModel->find($user['id']);

        return $this->success([
            'account' => $this->userModel->formatAccountView($updatedUser),
        ], 'Pembayaran berhasil dikonfirmasi.');
    }

    /**
     * GET /api/customer/invoice
     */
    public function invoice()
    {
        $user = $this->resolveUser();
        if (!$user) {
            return $this->fail('Sesi pengguna tidak valid.', 401);
        }

        $period = $this->request->getGet('period') ?? 'Oktober 2026';
        $invoice = $this->invoiceModel->getInvoiceByPeriod((int) $user['id'], $period);

        if (!$invoice) {
            // Create fallback record if not exists
            $invoice = [
                'invoice_number' => 'INV' . date('dmY') . strtoupper(substr(md5(uniqid()), 0, 6)),
                'user_id'        => $user['id'],
                'period'         => $period,
                'package_name'   => $user['package_name'],
                'amount'         => (int) $user['subscription_fee'],
                'issued_date'    => '2026-10-01',
                'due_date'       => '2026-10-27',
                'status'         => $user['payment_status'],
                'paid_at'        => ($user['payment_status'] === 'paid') ? date('Y-m-d H:i:s') : null,
                'paid_via'       => ($user['payment_status'] === 'paid') ? 'QRIS' : null,
            ];
            $id = $this->invoiceModel->insert($invoice);
            $invoice['id'] = $id;
        }

        return $this->success([
            'account' => $this->userModel->formatAccountView($user),
            'invoice' => $invoice,
            'methods' => $this->paymentMethodModel->getActiveMethods(),
        ]);
    }

    /**
     * POST /api/customer/notification
     */
    public function updateNotification()
    {
        $user = $this->resolveUser();
        if (!$user || $user['role'] !== 'customer') {
            return $this->fail('Sesi pelanggan diperlukan.', 401);
        }

        $payload = $this->getPayload();
        $enabled = (bool) ($payload['enabled'] ?? true);

        $this->userModel->update($user['id'], [
            'notifications_enabled' => $enabled ? 1 : 0,
        ]);

        $updatedUser = $this->userModel->find($user['id']);

        return $this->success([
            'account' => $this->userModel->formatAccountView($updatedUser),
        ], $enabled ? 'Notifikasi tagihan telah diaktifkan.' : 'Notifikasi tagihan dinonaktifkan.');
    }

    /**
     * GET /api/customer/payment-methods
     */
    public function paymentMethods()
    {
        $methods = $this->paymentMethodModel->getActiveMethods();
        return $this->success(['methods' => $methods]);
    }
}
