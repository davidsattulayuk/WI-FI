<?php

namespace App\Models;

use CodeIgniter\Model;

class InvoiceModel extends Model
{
    protected $table            = 'invoices';
    protected $primaryKey       = 'id';
    protected $useAutoIncrement = true;
    protected $returnType       = 'array';
    protected $protectFields    = true;
    protected $allowedFields    = [
        'invoice_number',
        'user_id',
        'period',
        'package_name',
        'amount',
        'issued_date',
        'due_date',
        'status',
        'paid_at',
        'paid_via',
        'midtrans_order_id',
        'midtrans_transaction_id',
        'midtrans_status',
        'midtrans_payment_type',
        'midtrans_va_number',
        'midtrans_qr_url',
        'midtrans_snap_token',
        'midtrans_redirect_url',
        'midtrans_expiry_time',
    ];

    protected $useTimestamps = true;
    protected $dateFormat    = 'datetime';
    protected $createdField  = 'created_at';
    protected $updatedField  = 'updated_at';

    public function getInvoicesByUserId(int $userId): array
    {
        return $this->where('user_id', $userId)
            ->orderBy('id', 'DESC')
            ->findAll();
    }

    public function getInvoiceByPeriod(int $userId, string $period)
    {
        return $this->where('user_id', $userId)
            ->where('period', $period)
            ->first();
    }

    public function findByOrderId(string $orderId)
    {
        return $this->where('midtrans_order_id', $orderId)->first();
    }
}
