<?php

use CodeIgniter\Router\RouteCollection;

/**
 * @var RouteCollection $routes
 */
$routes->get('/', 'Home::index');

// Handle all OPTIONS preflight requests for CORS
$routes->options('(:any)', static function () {
    return response()->setStatusCode(200);
});

// API Group
$routes->group('api', ['namespace' => 'App\Controllers\Api'], static function ($routes) {
    // Auth
    $routes->post('auth/login', 'AuthController::login');
    $routes->post('auth/logout', 'AuthController::logout');
    $routes->get('auth/me', 'AuthController::me');
    $routes->post('auth/change-password', 'AuthController::changePassword');

    // Customer Endpoints
    $routes->get('customer/dashboard', 'CustomerController::dashboard');
    $routes->get('customer/billing', 'CustomerController::billing');
    $routes->post('customer/pay', 'CustomerController::pay');
    $routes->get('customer/invoice', 'CustomerController::invoice');
    $routes->post('customer/notification', 'CustomerController::updateNotification');
    $routes->get('customer/payment-methods', 'CustomerController::paymentMethods');

    // Midtrans Sandbox Payment Gateway Endpoints
    $routes->post('midtrans/charge', 'MidtransController::charge');
    $routes->get('midtrans/status/(:segment)', 'MidtransController::checkStatus/$1');
    $routes->get('midtrans/qr-image/(:segment)', 'MidtransController::qrImage/$1');
    $routes->post('midtrans/notification', 'MidtransController::notification');

    // Admin Endpoints
    $routes->get('admin/dashboard', 'AdminController::dashboard');
    $routes->get('admin/customers', 'AdminController::customers');
    $routes->post('admin/customers', 'AdminController::createCustomer');
    $routes->post('admin/customers/update-service', 'AdminController::updateCustomerService');
    $routes->post('admin/customers/(:any)/update-service', 'AdminController::updateCustomerService/$1');
    $routes->post('admin/customers/(:any)/update', 'AdminController::updateCustomer/$1');
    $routes->post('admin/customers/(:any)/delete', 'AdminController::deleteCustomer/$1');
    $routes->delete('admin/customers/(:any)', 'AdminController::deleteCustomer/$1');
    $routes->post('admin/customers/(:any)/toggle-status', 'AdminController::toggleCustomerStatus/$1');
    $routes->get('admin/payments', 'AdminController::payments');
    $routes->get('admin/expenses', 'AdminController::expenses');
    $routes->post('admin/expenses', 'AdminController::createExpense');
    $routes->post('admin/expenses/(:any)/update', 'AdminController::updateExpense/$1');
    $routes->post('admin/expenses/(:any)/delete', 'AdminController::deleteExpense/$1');
    $routes->delete('admin/expenses/(:any)', 'AdminController::deleteExpense/$1');

    // Admin Invoices (Kelola Tagihan)
    $routes->get('admin/invoices', 'AdminController::invoices');
    $routes->post('admin/invoices', 'AdminController::createInvoice');
    $routes->post('admin/invoices/(:any)/toggle-status', 'AdminController::toggleInvoiceStatus/$1');
    $routes->post('admin/invoices/(:any)/delete', 'AdminController::deleteInvoice/$1');
    $routes->delete('admin/invoices/(:any)', 'AdminController::deleteInvoice/$1');

    // Tickets (Lapor Gangguan & Balasan Admin)
    $routes->get('tickets', 'TicketController::index');
    $routes->post('tickets', 'TicketController::create');
    $routes->post('tickets/(:num)/status', 'TicketController::updateStatus/$1');
    $routes->post('tickets/(:num)/reply', 'TicketController::reply/$1');
    $routes->post('tickets/(:num)/delete', 'TicketController::deleteTicket/$1');
    $routes->delete('tickets/(:num)', 'TicketController::deleteTicket/$1');
});
