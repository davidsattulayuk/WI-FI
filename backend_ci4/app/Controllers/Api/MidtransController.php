<?php

namespace App\Controllers\Api;

use App\Models\InvoiceModel;

class MidtransController extends BaseApiController
{
    protected InvoiceModel $invoiceModel;

    public function initController(
        \CodeIgniter\HTTP\RequestInterface $request,
        \CodeIgniter\HTTP\ResponseInterface $response,
        \Psr\Log\LoggerInterface $logger
    ) {
        parent::initController($request, $response, $logger);
        $this->invoiceModel = new InvoiceModel();
    }

    private function getServerKey(): string
    {
        return (string) env('MIDTRANS_SERVER_KEY', 'SB-Mid-server-ozbeMMIR_bxegpZBI0H56eZR');
    }

    private function getClientKey(): string
    {
        return (string) env('MIDTRANS_CLIENT_KEY', 'Mid-client-MN3NYHvw70ItnNlu');
    }

    private function isProduction(): bool
    {
        return filter_var(env('MIDTRANS_IS_PRODUCTION', false), FILTER_VALIDATE_BOOLEAN);
    }

    private function getCoreBaseUrl(): string
    {
        return $this->isProduction() ? 'https://api.midtrans.com' : 'https://api.sandbox.midtrans.com';
    }

    private function getSnapBaseUrl(): string
    {
        return $this->isProduction() ? 'https://app.midtrans.com' : 'https://app.sandbox.midtrans.com';
    }

    private function midtransCurl(string $url, string $method = 'GET', ?array $payload = null): array
    {
        $ch = curl_init($url);
        $headers = [
            'Accept: application/json',
            'Content-Type: application/json',
            'Authorization: Basic ' . base64_encode($this->getServerKey() . ':'),
        ];

        $opts = [
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_TIMEOUT        => 20,
            CURLOPT_CONNECTTIMEOUT => 10,
            CURLOPT_SSL_VERIFYPEER => false,
            CURLOPT_HTTPHEADER     => $headers,
        ];

        if ($method === 'POST') {
            $opts[CURLOPT_POST] = true;
            $opts[CURLOPT_POSTFIELDS] = json_encode($payload ?? []);
        }

        curl_setopt_array($ch, $opts);
        $raw = curl_exec($ch);
        $httpCode = (int) curl_getinfo($ch, CURLINFO_HTTP_CODE);
        $curlError = curl_error($ch);
        curl_close($ch);

        $decoded = is_string($raw) ? json_decode($raw, true) : null;

        return [
            'http_code' => $httpCode,
            'raw'       => $raw,
            'json'      => is_array($decoded) ? $decoded : null,
            'error'     => $curlError,
        ];
    }

    /**
     * POST /api/midtrans/charge
     * Initiates a Midtrans Sandbox Core API transaction (with Snap fallback if Core API 503).
     */
    public function charge()
    {
        $user = $this->resolveUser();
        if (!$user) {
            return $this->fail('Sesi pelanggan tidak valid.', 401);
        }
        if ($user['role'] !== 'customer') {
            return $this->fail('Hanya pelanggan yang dapat melakukan pembayaran tagihan.', 403);
        }

        $payload = $this->getPayload();
        $method = strtoupper(trim((string) ($payload['method'] ?? 'QRIS')));
        $period = trim((string) ($payload['period'] ?? 'Oktober 2026'));
        $invoiceId = $payload['invoice_id'] ?? null;

        // Locate invoice
        $invoice = null;
        if ($invoiceId) {
            $invoice = $this->invoiceModel
                ->where('id', (int) $invoiceId)
                ->where('user_id', (int) $user['id'])
                ->first();
        }
        if (!$invoice) {
            // Find unpaid invoice matching period first
            $invoice = $this->invoiceModel
                ->where('user_id', (int) $user['id'])
                ->where('period', $period)
                ->first();
        }
        if (!$invoice) {
            // Find latest unpaid invoice
            $invoice = $this->invoiceModel
                ->where('user_id', (int) $user['id'])
                ->where('status', 'unpaid')
                ->orderBy('id', 'DESC')
                ->first();
        }
        if (!$invoice) {
            // Create fallback unpaid invoice if none exists
            $newInv = [
                'invoice_number' => 'INV-' . date('dmY') . '-' . strtoupper(substr(md5(uniqid()), 0, 5)),
                'user_id'        => (int) $user['id'],
                'period'         => $period,
                'package_name'   => $user['package_name'] ?? 'Paket Fiber 20 Mbps',
                'amount'         => (int) ($user['subscription_fee'] ?? 150000),
                'issued_date'    => date('Y-m-d'),
                'due_date'       => date('Y-m-d', strtotime('+7 days')),
                'status'         => 'unpaid',
            ];
            $insertedId = $this->invoiceModel->insert($newInv);
            $invoice = $this->invoiceModel->find($insertedId);
        }

        if ($invoice['status'] === 'paid') {
            return $this->fail('Tagihan ini sudah berstatus lunas.', 400);
        }

        $grossAmount = (int) $invoice['amount'];
        $orderId = 'WIFI-' . $invoice['id'] . '-' . time();

        $customerDetails = [
            'first_name' => $user['name'] ?? 'Pelanggan WIFI.net',
            'phone'      => $user['phone'] ?? '081234567890',
            'email'      => ($user['username'] ?? 'user') . '@wifinet.local',
        ];

        $itemDetails = [
            [
                'id'       => 'PKG-' . $invoice['id'],
                'price'    => $grossAmount,
                'quantity' => 1,
                'name'     => mb_substr(($invoice['package_name'] ?? 'Langganan WiFi') . ' (' . $invoice['period'] . ')', 0, 50),
            ],
        ];

        // 1. Build Core API charge payload based on selected method
        $corePayload = [
            'transaction_details' => [
                'order_id'     => $orderId,
                'gross_amount' => $grossAmount,
            ],
            'customer_details' => $customerDetails,
            'item_details'     => $itemDetails,
        ];

        $paymentLabel = $method;
        switch ($method) {
            case 'BCA':
                $corePayload['payment_type'] = 'bank_transfer';
                $corePayload['bank_transfer'] = ['bank' => 'bca'];
                $paymentLabel = 'BCA Virtual Account';
                break;
            case 'BRI':
                $corePayload['payment_type'] = 'bank_transfer';
                $corePayload['bank_transfer'] = ['bank' => 'bri'];
                $paymentLabel = 'BRI Virtual Account';
                break;
            case 'BNI':
                $corePayload['payment_type'] = 'bank_transfer';
                $corePayload['bank_transfer'] = ['bank' => 'bni'];
                $paymentLabel = 'BNI Virtual Account';
                break;
            case 'PERMATA':
                $corePayload['payment_type'] = 'bank_transfer';
                $corePayload['bank_transfer'] = ['bank' => 'permata'];
                $paymentLabel = 'Permata Virtual Account';
                break;
            case 'MANDIRI':
                $corePayload['payment_type'] = 'echannel';
                $corePayload['echannel'] = [
                    'bill_info1' => 'Pembayaran WiFi:',
                    'bill_info2' => mb_substr($invoice['period'], 0, 20),
                ];
                $paymentLabel = 'Mandiri Bill Payment';
                break;
            case 'GOPAY':
                $corePayload['payment_type'] = 'gopay';
                $paymentLabel = 'GoPay / QRIS';
                break;
            case 'QRIS':
            default:
                $corePayload['payment_type'] = 'qris';
                $corePayload['qris'] = ['acquirer' => 'gopay'];
                $paymentLabel = 'QRIS';
                break;
        }

        // Call Midtrans Core API
        $coreRes = $this->midtransCurl($this->getCoreBaseUrl() . '/v2/charge', 'POST', $corePayload);
        $coreJson = $coreRes['json'];
        $coreStatusCode = (string) ($coreJson['status_code'] ?? $coreRes['http_code']);

        $vaNumber = null;
        $billerCode = null;
        $billKey = null;
        $qrUrl = null;
        $qrString = null;
        $expiryTime = $coreJson['expiry_time'] ?? null;
        $txId = $coreJson['transaction_id'] ?? null;
        $txStatus = $coreJson['transaction_status'] ?? 'pending';
        $snapToken = null;
        $redirectUrl = null;
        $mode = 'core_api';
        $notice = null;

        if ($coreRes['http_code'] >= 200 && $coreRes['http_code'] < 300 && in_array($coreStatusCode, ['200', '201'], true)) {
            // Core API succeeded! Extract VA / QR details
            if (!empty($coreJson['va_numbers'][0]['va_number'])) {
                $vaNumber = $coreJson['va_numbers'][0]['va_number'];
            } elseif (!empty($coreJson['permata_va_number'])) {
                $vaNumber = $coreJson['permata_va_number'];
            } elseif (!empty($coreJson['bill_key']) && !empty($coreJson['biller_code'])) {
                $billerCode = $coreJson['biller_code'];
                $billKey = $coreJson['bill_key'];
                $vaNumber = $billerCode . ' / ' . $billKey;
            }

            if (!empty($coreJson['actions']) && is_array($coreJson['actions'])) {
                foreach ($coreJson['actions'] as $action) {
                    if (($action['name'] ?? '') === 'generate-qr-code' && !empty($action['url'])) {
                        $qrUrl = $action['url'];
                        break;
                    }
                }
            }
            if (!empty($coreJson['qr_string'])) {
                $qrString = $coreJson['qr_string'];
            }
        } else {
            // Core API failed (e.g. Midtrans Sandbox 503 no healthy upstream, or channel temporarily down)
            // Fall back cleanly to Midtrans Snap Transaction API with the same order_id!
            $mode = 'snap_fallback';
            $coreErrorMsg = $coreJson['status_message'] ?? $coreRes['raw'] ?: $coreRes['error'];
            $notice = ($coreRes['http_code'] === 503)
                ? 'Core API Sandbox Midtrans (api.sandbox.midtrans.com) sedang mengalami gangguan HTTP 503 sementara. Transaksi dialihkan otomatis ke Midtrans Snap.'
                : 'Core API merespons HTTP ' . $coreRes['http_code'] . ($coreErrorMsg ? " ($coreErrorMsg)" : '') . '. Transaksi dialihkan ke Midtrans Snap.';

            $snapPayload = [
                'transaction_details' => [
                    'order_id'     => $orderId,
                    'gross_amount' => $grossAmount,
                ],
                'customer_details' => $customerDetails,
                'item_details'     => $itemDetails,
            ];
            $snapRes = $this->midtransCurl($this->getSnapBaseUrl() . '/snap/v1/transactions', 'POST', $snapPayload);
            if ($snapRes['http_code'] >= 200 && $snapRes['http_code'] < 300 && !empty($snapRes['json']['token'])) {
                $snapToken = $snapRes['json']['token'];
                $redirectUrl = $snapRes['json']['redirect_url'] ?? null;
                $txStatus = 'pending_snap';
            } else {
                return $this->fail('Gagal terhubung ke API Midtrans Sandbox (Core & Snap). Silakan coba lagi.', 502, [
                    'core_http' => $coreRes['http_code'],
                    'snap_http' => $snapRes['http_code'],
                ]);
            }
        }

        // Save Midtrans details onto invoice
        $this->invoiceModel->update($invoice['id'], [
            'midtrans_order_id'       => $orderId,
            'midtrans_transaction_id' => $txId,
            'midtrans_status'         => $txStatus,
            'midtrans_payment_type'   => $method,
            'midtrans_va_number'      => $vaNumber,
            'midtrans_qr_url'         => $qrUrl,
            'midtrans_snap_token'     => $snapToken,
            'midtrans_redirect_url'   => $redirectUrl,
            'midtrans_expiry_time'    => $expiryTime,
        ]);

        return $this->success([
            'mode'                => $mode,
            'invoice_id'          => (int) $invoice['id'],
            'invoice_number'      => $invoice['invoice_number'],
            'order_id'            => $orderId,
            'gross_amount'        => $grossAmount,
            'method'              => $method,
            'payment_label'       => $paymentLabel,
            'va_number'           => $vaNumber,
            'biller_code'         => $billerCode,
            'bill_key'            => $billKey,
            'qr_url'              => $qrUrl,
            'qr_string'           => $qrString,
            'snap_token'          => $snapToken,
            'redirect_url'        => $redirectUrl,
            'expiry_time'         => $expiryTime,
            'transaction_status'  => $txStatus,
            'core_http_code'      => $coreRes['http_code'],
            'notice'              => $notice,
            'client_key'          => $this->getClientKey(),
        ], 'Tagihan Midtrans Sandbox berhasil dibuat.');
    }

    /**
     * GET /api/midtrans/status/{orderId}
     * Checks live transaction status from Midtrans Sandbox and marks invoice paid if settled.
     */
    public function checkStatus(string $orderId = '')
    {
        $orderId = trim($orderId);
        if ($orderId === '') {
            return $this->fail('Order ID wajib disertakan.', 422);
        }

        $invoice = $this->invoiceModel->findByOrderId($orderId);
        if (!$invoice) {
            return $this->fail('Transaksi dengan Order ID tersebut tidak ditemukan.', 404);
        }

        // If already settled locally, return immediately
        if ($invoice['status'] === 'paid') {
            $user = $this->userModel->find($invoice['user_id']);
            return $this->success([
                'settled'            => true,
                'transaction_status' => 'settlement',
                'invoice'            => $invoice,
                'account'            => $user ? $this->userModel->formatAccountView($user) : null,
            ], 'Pembayaran sudah terkonfirmasi lunas.');
        }

        // Query live Midtrans Sandbox Status API
        $res = $this->midtransCurl($this->getCoreBaseUrl() . '/v2/' . urlencode($orderId) . '/status', 'GET');

        if ($res['http_code'] === 503) {
            return $this->success([
                'settled'             => false,
                'service_unavailable' => true,
                'http_code'           => 503,
                'transaction_status'  => $invoice['midtrans_status'] ?? 'pending',
            ], 'Server status Midtrans Sandbox sedang sibuk/gangguan (HTTP 503).');
        }

        if ($res['http_code'] === 404) {
            return $this->success([
                'settled'            => false,
                'transaction_status' => 'unselected',
            ], 'Pelanggan belum memilih metode bayar / menyelesaikan pembayaran di Midtrans.');
        }

        $json = $res['json'];
        if (!is_array($json)) {
            return $this->fail('Respon Midtrans tidak valid (HTTP ' . $res['http_code'] . ').', 502);
        }

        $txStatus = $json['transaction_status'] ?? 'pending';
        $fraudStatus = $json['fraud_status'] ?? 'accept';
        $paymentType = strtoupper((string) ($json['payment_type'] ?? $invoice['midtrans_payment_type'] ?? 'MIDTRANS'));

        $isSettled = ($txStatus === 'settlement') || ($txStatus === 'capture' && $fraudStatus === 'accept');

        if ($isSettled) {
            $this->markInvoiceSettled($invoice, $txStatus, $paymentType, $json['transaction_id'] ?? null);
            $updatedInvoice = $this->invoiceModel->find($invoice['id']);
            $user = $this->userModel->find($invoice['user_id']);

            return $this->success([
                'settled'            => true,
                'transaction_status' => $txStatus,
                'invoice'            => $updatedInvoice,
                'account'            => $user ? $this->userModel->formatAccountView($user) : null,
            ], 'Pembayaran berhasil diverifikasi oleh Midtrans Sandbox!');
        }

        // Update current status (pending, expire, cancel, deny)
        $this->invoiceModel->update($invoice['id'], [
            'midtrans_status' => $txStatus,
        ]);

        return $this->success([
            'settled'            => false,
            'transaction_status' => $txStatus,
            'midtrans_message'   => $json['status_message'] ?? '',
        ], 'Status saat ini di Midtrans: ' . strtoupper($txStatus) . '. Silakan selesaikan pembayaran di Simulator.');
    }

    /**
     * GET /api/midtrans/qr-image/{orderId}
     * Proxies the Midtrans QRIS PNG image with CORS headers so Flutter Web renders it without CORS errors.
     */
    public function qrImage(string $orderId = '')
    {
        $invoice = $this->invoiceModel->findByOrderId(trim($orderId));
        if (!$invoice || empty($invoice['midtrans_qr_url'])) {
            return $this->response->setStatusCode(404)->setBody('QR not found');
        }

        $ch = curl_init($invoice['midtrans_qr_url']);
        curl_setopt_array($ch, [
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_FOLLOWLOCATION => true,
            CURLOPT_TIMEOUT        => 15,
            CURLOPT_SSL_VERIFYPEER => false,
            CURLOPT_HTTPHEADER     => [
                'Authorization: Basic ' . base64_encode($this->getServerKey() . ':'),
            ],
        ]);
        $imgData = curl_exec($ch);
        $contentType = curl_getinfo($ch, CURLINFO_CONTENT_TYPE) ?: 'image/png';
        $httpCode = (int) curl_getinfo($ch, CURLINFO_HTTP_CODE);
        curl_close($ch);

        if ($httpCode !== 200 || !$imgData) {
            return $this->response->setStatusCode(502)->setBody('Failed to load QR');
        }

        return $this->response
            ->setStatusCode(200)
            ->setHeader('Access-Control-Allow-Origin', '*')
            ->setContentType('image/png', '')
            ->setBody($imgData);
    }

    /**
     * POST /api/midtrans/notification
     * Official Midtrans Payment Notification Webhook handler.
     */
    public function notification()
    {
        $json = $this->getPayload();
        $orderId = (string) ($json['order_id'] ?? '');
        $statusCode = (string) ($json['status_code'] ?? '');
        $grossAmount = (string) ($json['gross_amount'] ?? '');
        $signatureKey = (string) ($json['signature_key'] ?? '');

        if ($orderId === '') {
            return $this->fail('Invalid notification payload.', 400);
        }

        $expectedSig = hash('sha512', $orderId . $statusCode . $grossAmount . $this->getServerKey());
        if (!hash_equals($expectedSig, $signatureKey)) {
            return $this->fail('Invalid Midtrans signature.', 403);
        }

        $invoice = $this->invoiceModel->findByOrderId($orderId);
        if (!$invoice) {
            return $this->fail('Invoice not found.', 404);
        }

        $txStatus = (string) ($json['transaction_status'] ?? 'pending');
        $fraudStatus = (string) ($json['fraud_status'] ?? 'accept');
        $paymentType = strtoupper((string) ($json['payment_type'] ?? 'MIDTRANS'));

        if ($txStatus === 'settlement' || ($txStatus === 'capture' && $fraudStatus === 'accept')) {
            $this->markInvoiceSettled($invoice, $txStatus, $paymentType, $json['transaction_id'] ?? null);
        } else {
            $this->invoiceModel->update($invoice['id'], ['midtrans_status' => $txStatus]);
        }

        return $this->success(['received' => true]);
    }

    private function markInvoiceSettled(array $invoice, string $txStatus, string $paidVia, ?string $txId = null): void
    {
        $viaLabel = 'Midtrans (' . $paidVia . ')';
        if (!empty($invoice['midtrans_payment_type'])) {
            $viaLabel = 'Midtrans ' . strtoupper($invoice['midtrans_payment_type']);
        }

        $this->invoiceModel->update($invoice['id'], [
            'status'                  => 'paid',
            'paid_at'                 => date('Y-m-d H:i:s'),
            'paid_via'                => $viaLabel,
            'midtrans_status'         => $txStatus,
            'midtrans_transaction_id' => $txId ?? $invoice['midtrans_transaction_id'],
        ]);

        // Also update user's overall payment_status to paid if no remaining unpaid invoices (or current invoice paid)
        $remainingUnpaid = $this->invoiceModel
            ->where('user_id', (int) $invoice['user_id'])
            ->where('status', 'unpaid')
            ->countAllResults();

        if ($remainingUnpaid === 0) {
            $this->userModel->update($invoice['user_id'], [
                'payment_status' => 'paid',
            ]);
        } else {
            // Update user payment_status if this is the latest invoice
            $latest = $this->invoiceModel->where('user_id', (int) $invoice['user_id'])->orderBy('id', 'DESC')->first();
            if ($latest && (int) $latest['id'] === (int) $invoice['id']) {
                $this->userModel->update($invoice['user_id'], [
                    'payment_status' => 'paid',
                ]);
            }
        }
    }
}
