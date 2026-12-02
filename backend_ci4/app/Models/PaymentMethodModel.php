<?php

namespace App\Models;

use CodeIgniter\Model;

class PaymentMethodModel extends Model
{
    protected $table            = 'payment_methods';
    protected $primaryKey       = 'id';
    protected $useAutoIncrement = true;
    protected $returnType       = 'array';
    protected $protectFields    = true;
    protected $allowedFields    = [
        'code',
        'title',
        'caption',
        'bank',
        'account_number',
        'accent',
        'is_active',
    ];

    public function getActiveMethods(): array
    {
        return $this->where('is_active', 1)->findAll();
    }
}
