<?php

namespace App\Models;

use CodeIgniter\Model;

class UserModel extends Model
{
    protected $table            = 'users';
    protected $primaryKey       = 'id';
    protected $useAutoIncrement = true;
    protected $returnType       = 'array';
    protected $useSoftDeletes   = false;
    protected $protectFields    = true;
    protected $allowedFields    = [
        'account_code',
        'name',
        'username',
        'password',
        'role',
        'customer_id',
        'service_status',
        'subscription_fee',
        'package_name',
        'speed_mbps',
        'ip_router',
        'mac_address',
        'payment_status',
        'notifications_enabled',
    ];

    // Dates
    protected $useTimestamps = true;
    protected $dateFormat    = 'datetime';
    protected $createdField  = 'created_at';
    protected $updatedField  = 'updated_at';

    /**
     * Format a user record to match the AccountView structure expected by the app.
     */
    public function formatAccountView(array $user): array
    {
        return [
            'id'                   => $user['account_code'] ?? (string) $user['id'],
            'numericId'            => (int) $user['id'],
            'name'                 => $user['name'],
            'username'             => $user['username'],
            'role'                 => $user['role'],
            'customerId'           => $user['customer_id'] ?? null,
            'serviceStatus'        => $user['service_status'],
            'subscriptionFee'      => (int) $user['subscription_fee'],
            'packageName'          => $user['package_name'],
            'speedMbps'            => (int) $user['speed_mbps'],
            'ipRouter'             => $user['ip_router'],
            'macAddress'           => $user['mac_address'],
            'paymentStatus'        => $user['payment_status'],
            'notificationsEnabled' => (bool) $user['notifications_enabled'],
        ];
    }

    /**
     * Find a user by username/phone/name or customerId
     */
    public function findByLoginIdentifier(string $identifier)
    {
        $idLower = strtolower(trim($identifier));
        return $this->groupStart()
            ->where('LOWER(username)', $idLower)
            ->orWhere('LOWER(name)', $idLower)
            ->orWhere('LOWER(customer_id)', $idLower)
            ->orWhere('LOWER(account_code)', $idLower)
            ->groupEnd()
            ->first();
    }
}
