import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Candidate URLs in priority order
  static List<String> candidateUrls = [
    'http://localhost/wifi-net-api/public/api',
    'http://127.0.0.1/wifi-net-api/public/api',
    'http://10.0.2.2/wifi-net-api/public/api',
    'http://localhost:8080/api',
  ];

  static String baseUrl = 'http://localhost/wifi-net-api/public/api';
  static Map<String, dynamic>? currentUser;

  static void setBaseUrl(String url) {
    baseUrl = url;
    if (!candidateUrls.contains(url)) {
      candidateUrls.insert(0, url);
    }
  }

  /// Configure server IP/host easily for physical Android phone testing over WiFi
  static String setCustomServerHost(String input) {
    var clean = input.trim();
    if (clean.endsWith('/')) clean = clean.substring(0, clean.length - 1);
    String formatted;
    if (clean.startsWith('http://') || clean.startsWith('https://')) {
      formatted = clean.endsWith('/api') ? clean : '$clean/wifi-net-api/public/api';
    } else {
      formatted = 'http://$clean/wifi-net-api/public/api';
    }
    setBaseUrl(formatted);
    return formatted;
  }

  // Helper method to execute HTTP request with fallback across base URLs
  static Future<http.Response> _executeWithFallback(
    Future<http.Response> Function(String url) requestFn,
  ) async {
    // Try current baseUrl first
    try {
      final res = await requestFn(baseUrl);
      if (res.statusCode < 500) return res;
    } catch (_) {}

    // Fallback across candidate URLs
    for (final candidate in candidateUrls) {
      if (candidate == baseUrl) continue;
      try {
        final res = await requestFn(candidate);
        if (res.statusCode < 500) {
          baseUrl = candidate; // save working URL
          return res;
        }
      } catch (_) {}
    }

    // Final attempt with primary baseUrl to throw descriptive error if all failed
    return await requestFn(baseUrl);
  }

  // --- AUTHENTICATION ---
  static Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await _executeWithFallback((url) => http.post(
            Uri.parse('$url/auth/login'),
            headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
            body: jsonEncode({'username': username, 'password': password}),
          ));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['ok'] == true) {
        currentUser = data['account'];
        return data;
      }
      return {'ok': false, 'error': data['error'] ?? 'Gagal masuk akun.'};
    } catch (e) {
      return {'ok': false, 'error': 'Koneksi ke backend gagal: $e'};
    }
  }

  static Future<void> logout() async {
    try {
      await http.post(Uri.parse('$baseUrl/auth/logout'));
    } catch (_) {}
    currentUser = null;
  }

  static Future<Map<String, dynamic>> changePassword({
    String? currentPassword,
    String? otp,
    required String newPassword,
  }) async {
    try {
      final response = await _executeWithFallback((url) => http.post(
            Uri.parse('$url/auth/change-password'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'X-User-Id': currentUser?['id'] ?? '',
            },
            body: jsonEncode({
              'currentPassword': currentPassword,
              'otp': otp,
              'newPassword': newPassword,
            }),
          ));
      return jsonDecode(response.body);
    } catch (e) {
      return {'ok': false, 'error': '$e'};
    }
  }

  // --- CUSTOMER APIS ---
  static Future<Map<String, dynamic>> getCustomerDashboard() async {
    try {
      final response = await _executeWithFallback((url) => http.get(
            Uri.parse('$url/customer/dashboard'),
            headers: {
              'Accept': 'application/json',
              'X-User-Id': currentUser?['id'] ?? '',
            },
          ));
      return jsonDecode(response.body);
    } catch (e) {
      return {'ok': false, 'error': '$e'};
    }
  }

  static Future<Map<String, dynamic>> getCustomerBilling() async {
    try {
      final response = await _executeWithFallback((url) => http.get(
            Uri.parse('$url/customer/billing?user_id=${currentUser?['id']}'),
            headers: {
              'Accept': 'application/json',
              'X-User-Id': currentUser?['id'] ?? '',
            },
          ));
      return jsonDecode(response.body);
    } catch (e) {
      return {'ok': false, 'error': '$e'};
    }
  }

  static Future<Map<String, dynamic>> payBill({
    required String method,
    required String period,
  }) async {
    try {
      final response = await _executeWithFallback((url) => http.post(
            Uri.parse('$url/customer/pay'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'X-User-Id': currentUser?['id'] ?? '',
            },
            body: jsonEncode({'method': method, 'period': period}),
          ));
      final data = jsonDecode(response.body);
      if (data['ok'] == true && data['account'] != null) {
        currentUser = data['account'];
      }
      return data;
    } catch (e) {
      return {'ok': false, 'error': '$e'};
    }
  }

  static Future<Map<String, dynamic>> getPaymentMethods() async {
    try {
      final response = await _executeWithFallback((url) => http.get(
            Uri.parse('$url/customer/payment-methods'),
            headers: {'Accept': 'application/json'},
          ));
      return jsonDecode(response.body);
    } catch (e) {
      return {'ok': false, 'error': '$e'};
    }
  }

  // --- MIDTRANS SANDBOX PAYMENT GATEWAY ---
  static Future<Map<String, dynamic>> createMidtransCharge({
    required String method,
    String period = 'Oktober 2026',
    int? invoiceId,
  }) async {
    try {
      final body = <String, dynamic>{
        'method': method,
        'period': period,
      };
      if (invoiceId != null) {
        body['invoice_id'] = invoiceId;
      }
      final response = await _executeWithFallback((url) => http.post(
            Uri.parse('$url/midtrans/charge'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'X-User-Id': currentUser?['id']?.toString() ?? '',
            },
            body: jsonEncode(body),
          ));
      return jsonDecode(response.body);
    } catch (e) {
      return {'ok': false, 'error': '$e'};
    }
  }

  static Future<Map<String, dynamic>> checkMidtransStatus(String orderId) async {
    try {
      final response = await _executeWithFallback((url) => http.get(
            Uri.parse('$url/midtrans/status/${Uri.encodeComponent(orderId)}'),
            headers: {
              'Accept': 'application/json',
              'X-User-Id': currentUser?['id']?.toString() ?? '',
            },
          ));
      final data = jsonDecode(response.body);
      if (data['ok'] == true && data['settled'] == true && data['account'] != null) {
        currentUser = data['account'];
      }
      return data;
    } catch (e) {
      return {'ok': false, 'error': '$e'};
    }
  }

  static String getMidtransQrProxyUrl(String orderId) {
    return '$baseUrl/midtrans/qr-image/${Uri.encodeComponent(orderId)}';
  }

  static Future<Map<String, dynamic>> updateNotification(bool enabled) async {
    try {
      final response = await _executeWithFallback((url) => http.post(
            Uri.parse('$url/customer/notification'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'X-User-Id': currentUser?['id'] ?? '',
            },
            body: jsonEncode({'enabled': enabled}),
          ));
      final data = jsonDecode(response.body);
      if (data['ok'] == true && data['account'] != null) {
        currentUser = data['account'];
      }
      return data;
    } catch (e) {
      return {'ok': false, 'error': '$e'};
    }
  }

  // --- TICKETS (LAPOR GANGGUAN & TIKET KENDALA) ---
  static Future<Map<String, dynamic>> sendTicket({
    required String category,
    required String description,
  }) async {
    try {
      final response = await _executeWithFallback((url) => http.post(
            Uri.parse('$url/tickets'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'X-User-Id': currentUser?['id']?.toString() ?? '',
            },
            body: jsonEncode({
              'category': category,
              'description': description,
            }),
          ));
      return jsonDecode(response.body);
    } catch (e) {
      return {'ok': false, 'error': '$e'};
    }
  }

  static Future<Map<String, dynamic>> getTickets({String? userId}) async {
    try {
      final query = userId != null ? '?user_id=$userId' : '';
      final response = await _executeWithFallback((url) => http.get(
            Uri.parse('$url/tickets$query'),
            headers: {
              'Accept': 'application/json',
              'X-User-Id': currentUser?['id']?.toString() ?? 'admin-wifi',
            },
          ));
      return jsonDecode(response.body);
    } catch (e) {
      return {'ok': false, 'error': '$e'};
    }
  }

  static Future<Map<String, dynamic>> replyTicket({
    required dynamic ticketId,
    required String adminReply,
    String status = 'resolved',
  }) async {
    try {
      final response = await _executeWithFallback((url) => http.post(
            Uri.parse('$url/tickets/$ticketId/reply'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'X-User-Id': currentUser?['id']?.toString() ?? 'admin-wifi',
            },
            body: jsonEncode({
              'admin_reply': adminReply,
              'status': status,
            }),
          ));
      return jsonDecode(response.body);
    } catch (e) {
      return {'ok': false, 'error': '$e'};
    }
  }

  static Future<Map<String, dynamic>> updateTicketStatus({
    required dynamic ticketId,
    required String status,
    String? adminReply,
  }) async {
    try {
      final response = await _executeWithFallback((url) => http.post(
            Uri.parse('$url/tickets/$ticketId/status'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'X-User-Id': currentUser?['id']?.toString() ?? 'admin-wifi',
            },
            body: jsonEncode({
              'status': status,
              'admin_reply': ?adminReply,
            }),
          ));
      return jsonDecode(response.body);
    } catch (e) {
      return {'ok': false, 'error': '$e'};
    }
  }

  static Future<Map<String, dynamic>> deleteTicket(dynamic ticketId) async {
    try {
      final response = await _executeWithFallback((url) => http.post(
            Uri.parse('$url/tickets/$ticketId/delete'),
            headers: {
              'Accept': 'application/json',
              'X-User-Id': currentUser?['id']?.toString() ?? 'admin-wifi',
            },
          ));
      return jsonDecode(response.body);
    } catch (e) {
      return {'ok': false, 'error': '$e'};
    }
  }

  // --- ADMIN APIS ---
  static Future<Map<String, dynamic>> getAdminDashboard() async {
    try {
      final response = await _executeWithFallback((url) => http.get(
            Uri.parse('$url/admin/dashboard'),
            headers: {
              'Accept': 'application/json',
              'X-User-Id': currentUser?['id'] ?? 'admin-wifi',
            },
          ));
      return jsonDecode(response.body);
    } catch (e) {
      return {'ok': false, 'error': '$e'};
    }
  }

  static Future<Map<String, dynamic>> updateCustomerService({
    required String customerId,
    required int subscriptionFee,
    required String serviceStatus,
    required String packageName,
    required int speedMbps,
  }) async {
    try {
      final response = await _executeWithFallback((url) => http.post(
            Uri.parse('$url/admin/customers/update-service'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'X-User-Id': currentUser?['id'] ?? 'admin-wifi',
            },
            body: jsonEncode({
              'customerId': customerId,
              'subscriptionFee': subscriptionFee,
              'serviceStatus': serviceStatus,
              'packageName': packageName,
              'speedMbps': speedMbps,
            }),
          ));
      return jsonDecode(response.body);
    } catch (e) {
      return {'ok': false, 'error': '$e'};
    }
  }

  static Future<Map<String, dynamic>> toggleCustomerStatus(String customerId) async {
    try {
      final response = await _executeWithFallback((url) => http.post(
            Uri.parse('$url/admin/customers/$customerId/toggle-status'),
            headers: {
              'Accept': 'application/json',
              'X-User-Id': currentUser?['id'] ?? 'admin-wifi',
            },
          ));
      return jsonDecode(response.body);
    } catch (e) {
      return {'ok': false, 'error': '$e'};
    }
  }

  static Future<Map<String, dynamic>> createExpense({
    required String title,
    required int amount,
    required String category,
    String? note,
  }) async {
    try {
      final response = await _executeWithFallback((url) => http.post(
            Uri.parse('$url/admin/expenses'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'X-User-Id': currentUser?['id'] ?? 'admin-wifi',
            },
            body: jsonEncode({
              'title': title,
              'amount': amount,
              'category': category,
              'note': note ?? '',
            }),
          ));
      return jsonDecode(response.body);
    } catch (e) {
      return {'ok': false, 'error': '$e'};
    }
  }

  // --- CRUD PELANGGAN ---
  static Future<Map<String, dynamic>> createCustomer({
    required String name,
    required String username,
    required String packageName,
    required int speedMbps,
    required int subscriptionFee,
    String? ipRouter,
    String? macAddress,
  }) async {
    try {
      final response = await _executeWithFallback((url) => http.post(
            Uri.parse('$url/admin/customers'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'X-User-Id': currentUser?['id'] ?? 'admin-wifi',
            },
            body: jsonEncode({
              'name': name,
              'username': username,
              'packageName': packageName,
              'speedMbps': speedMbps,
              'subscriptionFee': subscriptionFee,
              'ipRouter': ipRouter,
              'macAddress': macAddress,
            }),
          ));
      return jsonDecode(response.body);
    } catch (e) {
      return {'ok': false, 'error': '$e'};
    }
  }

  static Future<Map<String, dynamic>> updateCustomer({
    required String customerId,
    required String name,
    required String username,
    required String packageName,
    required int speedMbps,
    required int subscriptionFee,
    required String serviceStatus,
    String? ipRouter,
    String? macAddress,
  }) async {
    try {
      final response = await _executeWithFallback((url) => http.post(
            Uri.parse('$url/admin/customers/$customerId/update'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'X-User-Id': currentUser?['id'] ?? 'admin-wifi',
            },
            body: jsonEncode({
              'name': name,
              'username': username,
              'packageName': packageName,
              'speedMbps': speedMbps,
              'subscriptionFee': subscriptionFee,
              'serviceStatus': serviceStatus,
              'ipRouter': ipRouter,
              'macAddress': macAddress,
            }),
          ));
      return jsonDecode(response.body);
    } catch (e) {
      return {'ok': false, 'error': '$e'};
    }
  }

  static Future<Map<String, dynamic>> deleteCustomer(String customerId) async {
    try {
      final response = await _executeWithFallback((url) => http.post(
            Uri.parse('$url/admin/customers/$customerId/delete'),
            headers: {
              'Accept': 'application/json',
              'X-User-Id': currentUser?['id'] ?? 'admin-wifi',
            },
          ));
      return jsonDecode(response.body);
    } catch (e) {
      return {'ok': false, 'error': '$e'};
    }
  }

  // --- CRUD PENGELUARAN ---
  static Future<Map<String, dynamic>> updateExpense({
    required String expenseId,
    required String title,
    required int amount,
    required String category,
    String? note,
  }) async {
    try {
      final response = await _executeWithFallback((url) => http.post(
            Uri.parse('$url/admin/expenses/$expenseId/update'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'X-User-Id': currentUser?['id'] ?? 'admin-wifi',
            },
            body: jsonEncode({
              'title': title,
              'amount': amount,
              'category': category,
              'note': note ?? '',
            }),
          ));
      return jsonDecode(response.body);
    } catch (e) {
      return {'ok': false, 'error': '$e'};
    }
  }

  static Future<Map<String, dynamic>> deleteExpense(String expenseId) async {
    try {
      final response = await _executeWithFallback((url) => http.post(
            Uri.parse('$url/admin/expenses/$expenseId/delete'),
            headers: {
              'Accept': 'application/json',
              'X-User-Id': currentUser?['id'] ?? 'admin-wifi',
            },
          ));
      return jsonDecode(response.body);
    } catch (e) {
      return {'ok': false, 'error': '$e'};
    }
  }

  // --- KELOLA TAGIHAN (ADMIN INVOICES) ---
  static Future<Map<String, dynamic>> getInvoices() async {
    try {
      final response = await _executeWithFallback((url) => http.get(
            Uri.parse('$url/admin/invoices'),
            headers: {
              'Accept': 'application/json',
              'X-User-Id': currentUser?['id'] ?? 'admin-wifi',
            },
          ));
      return jsonDecode(response.body);
    } catch (e) {
      return {'ok': false, 'error': '$e'};
    }
  }

  static Future<Map<String, dynamic>> createInvoice({
    required int userId,
    required String period,
    required int amount,
    String? packageName,
    String? status,
  }) async {
    try {
      final response = await _executeWithFallback((url) => http.post(
            Uri.parse('$url/admin/invoices'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'X-User-Id': currentUser?['id'] ?? 'admin-wifi',
            },
            body: jsonEncode({
              'userId': userId,
              'period': period,
              'amount': amount,
              'packageName': packageName ?? 'Paket Fiber 20 Mbps',
              'status': status ?? 'unpaid',
            }),
          ));
      return jsonDecode(response.body);
    } catch (e) {
      return {'ok': false, 'error': '$e'};
    }
  }

  static Future<Map<String, dynamic>> toggleInvoiceStatus(dynamic invoiceId) async {
    try {
      final response = await _executeWithFallback((url) => http.post(
            Uri.parse('$url/admin/invoices/$invoiceId/toggle-status'),
            headers: {
              'Accept': 'application/json',
              'X-User-Id': currentUser?['id'] ?? 'admin-wifi',
            },
          ));
      return jsonDecode(response.body);
    } catch (e) {
      return {'ok': false, 'error': '$e'};
    }
  }

  static Future<Map<String, dynamic>> deleteInvoice(dynamic invoiceId) async {
    try {
      final response = await _executeWithFallback((url) => http.post(
            Uri.parse('$url/admin/invoices/$invoiceId/delete'),
            headers: {
              'Accept': 'application/json',
              'X-User-Id': currentUser?['id'] ?? 'admin-wifi',
            },
          ));
      return jsonDecode(response.body);
    } catch (e) {
      return {'ok': false, 'error': '$e'};
    }
  }
}
