<?php

namespace App\Controllers\Api;

use App\Models\TicketModel;

class TicketController extends BaseApiController
{
    protected TicketModel $ticketModel;

    public function initController(
        \CodeIgniter\HTTP\RequestInterface $request,
        \CodeIgniter\HTTP\ResponseInterface $response,
        \Psr\Log\LoggerInterface $logger
    ) {
        parent::initController($request, $response, $logger);
        $this->ticketModel = new TicketModel();
    }

    /**
     * GET /api/tickets
     * Customer gets their own tickets; Admin gets all tickets with customer details.
     */
    public function index()
    {
        $user = $this->resolveUser();
        $userId = null;

        // If regular customer, only show their tickets
        if ($user && ($user['role'] ?? '') !== 'admin') {
            $userId = (int) $user['id'];
        } else {
            // Admin can optionally filter by user_id
            $paramUser = $this->request->getGet('user_id');
            if ($paramUser) {
                $userId = (int) $paramUser;
            }
        }

        $tickets = $this->ticketModel->getTicketsWithUser($userId);
        return $this->success(['tickets' => $tickets]);
    }

    /**
     * POST /api/tickets
     * Submit disturbance / support ticket.
     */
    public function create()
    {
        $user = $this->resolveUser();
        $payload = $this->getPayload();

        $category = trim($payload['category'] ?? '');
        $description = trim($payload['description'] ?? '');

        if ($category === '' || $description === '') {
            return $this->fail('Kategori dan keterangan kendala wajib diisi.', 422);
        }

        $userId = $user ? (int)$user['id'] : 2; // Fallback to demo user

        $ticketId = $this->ticketModel->insert([
            'user_id'     => $userId,
            'category'    => $category,
            'description' => $description,
            'status'      => 'open',
        ]);

        return $this->success([
            'ticketId' => $ticketId,
        ], 'Laporan gangguan berhasil dikirim. Tim teknisi akan segera menindaklanjuti.');
    }

    /**
     * POST /api/tickets/{id}/reply
     * Admin reply with message/explanation and update status.
     */
    public function reply($id = null)
    {
        $payload = $this->getPayload();
        $adminReply = trim($payload['admin_reply'] ?? $payload['reply'] ?? '');
        $status = $payload['status'] ?? 'in_progress';

        if ($adminReply === '') {
            return $this->fail('Keterangan balasan admin wajib diisi.', 422);
        }

        $ticket = $this->ticketModel->find($id);
        if (!$ticket) {
            return $this->fail('Tiket gangguan tidak ditemukan.', 404);
        }

        $this->ticketModel->update($id, [
            'admin_reply' => $adminReply,
            'replied_at'  => date('Y-m-d H:i:s'),
            'status'      => $status,
        ]);

        return $this->success([
            'ticket' => $this->ticketModel->find($id),
        ], 'Balasan berhasil dikirim ke pelanggan.');
    }

    /**
     * POST /api/tickets/{id}/status
     */
    public function updateStatus($id = null)
    {
        $payload = $this->getPayload();
        $status = $payload['status'] ?? 'in_progress';
        $adminReply = isset($payload['admin_reply']) ? trim($payload['admin_reply']) : null;

        $updateData = ['status' => $status];
        if ($adminReply !== null && $adminReply !== '') {
            $updateData['admin_reply'] = $adminReply;
            $updateData['replied_at'] = date('Y-m-d H:i:s');
        }

        $this->ticketModel->update($id, $updateData);

        return $this->success([], 'Status laporan berhasil diperbarui.');
    }

    /**
     * POST /api/tickets/{id}/delete
     * DELETE /api/tickets/{id}
     */
    public function deleteTicket($id = null)
    {
        $ticket = $this->ticketModel->find($id);
        if (!$ticket) {
            return $this->fail('Tiket gangguan tidak ditemukan.', 404);
        }

        $this->ticketModel->delete($id);
        return $this->success([], 'Laporan kendala berhasil dihapus.');
    }
}
