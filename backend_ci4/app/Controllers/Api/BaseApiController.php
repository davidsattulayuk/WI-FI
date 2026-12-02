<?php

namespace App\Controllers\Api;

use App\Controllers\BaseController;
use App\Models\UserModel;
use CodeIgniter\HTTP\ResponseInterface;

class BaseApiController extends BaseController
{
    protected UserModel $userModel;

    public function initController(
        \CodeIgniter\HTTP\RequestInterface $request,
        \CodeIgniter\HTTP\ResponseInterface $response,
        \Psr\Log\LoggerInterface $logger
    ) {
        parent::initController($request, $response, $logger);
        $this->userModel = new UserModel();
    }

    /**
     * Get JSON body or POST parameters as associative array.
     */
    protected function getPayload(): array
    {
        $json = $this->request->getJSON(true);
        if (is_array($json)) {
            return $json;
        }
        return $this->request->getPost() ?? [];
    }

    /**
     * Return JSON success response matching Action format.
     */
    protected function success(array $data = [], string $message = '', int $statusCode = 200): ResponseInterface
    {
        $payload = array_merge(['ok' => true], $data);
        if ($message !== '') {
            $payload['message'] = $message;
        }

        return $this->response
            ->setStatusCode($statusCode)
            ->setContentType('application/json')
            ->setJSON($payload);
    }

    /**
     * Return JSON error response matching Action format.
     */
    protected function fail(string $errorMessage, int $statusCode = 400, array $extra = []): ResponseInterface
    {
        $payload = array_merge([
            'ok'    => false,
            'error' => $errorMessage,
        ], $extra);

        return $this->response
            ->setStatusCode($statusCode)
            ->setContentType('application/json')
            ->setJSON($payload);
    }

    /**
     * Resolve the current user from session or X-User-Id header or query param.
     */
    protected function resolveUser(): ?array
    {
        $session = session();
        $userCode = $session->get('logged_user_code');

        if (!$userCode) {
            $userCode = $this->request->getHeaderLine('X-User-Id');
        }

        if (!$userCode) {
            $userCode = $this->request->getGet('user_id');
        }

        if (!$userCode) {
            return null;
        }

        return $this->userModel
            ->where('account_code', $userCode)
            ->orWhere('id', $userCode)
            ->first();
    }
}
