<?php

namespace App\Models;

use CodeIgniter\Model;

class TicketModel extends Model
{
    protected $table            = 'tickets';
    protected $primaryKey       = 'id';
    protected $useAutoIncrement = true;
    protected $returnType       = 'array';
    protected $protectFields    = true;
    protected $allowedFields    = [
        'user_id',
        'category',
        'description',
        'admin_reply',
        'replied_at',
        'status',
    ];

    protected $useTimestamps = true;
    protected $dateFormat    = 'datetime';
    protected $createdField  = 'created_at';
    protected $updatedField  = 'updated_at';

    public function getTicketsWithUser(?int $userId = null): array
    {
        $builder = $this->select('tickets.*, users.name as user_name, users.username, users.ip_router, users.package_name')
            ->join('users', 'users.id = tickets.user_id', 'left');

        if ($userId !== null) {
            $builder->where('tickets.user_id', $userId);
        }

        return $builder->orderBy('tickets.id', 'DESC')->findAll();
    }
}
