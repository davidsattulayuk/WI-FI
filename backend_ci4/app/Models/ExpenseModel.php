<?php

namespace App\Models;

use CodeIgniter\Model;

class ExpenseModel extends Model
{
    protected $table            = 'expenses';
    protected $primaryKey       = 'id';
    protected $useAutoIncrement = true;
    protected $returnType       = 'array';
    protected $protectFields    = true;
    protected $allowedFields    = [
        'expense_code',
        'title',
        'category',
        'amount',
        'incurred_at',
        'note',
    ];

    protected $useTimestamps = true;
    protected $dateFormat    = 'datetime';
    protected $createdField  = 'created_at';
    protected $updatedField  = 'updated_at';

    public function formatExpenseView(array $expense): array
    {
        return [
            'id'         => $expense['expense_code'] ?? (string) $expense['id'],
            'numericId'  => (int) $expense['id'],
            'title'      => $expense['title'],
            'category'   => $expense['category'],
            'amount'     => (int) $expense['amount'],
            'incurredAt' => date('c', strtotime($expense['incurred_at'])),
            'note'       => $expense['note'] ?? '',
        ];
    }
}
