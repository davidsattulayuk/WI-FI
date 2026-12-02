import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'services/api_service.dart';
import 'widgets/ui_popups.dart';
import 'utils/url_opener.dart';

String formatRupiah(dynamic amount) {
  final num val = (amount is num) ? amount : (num.tryParse(amount?.toString() ?? '0') ?? 0);
  return 'Rp ${val.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
}

int safeParseInt(dynamic val, [int fallback = 0]) {
  if (val == null) return fallback;
  if (val is int) return val;
  if (val is num) return val.toInt();
  if (val is String) {
    return int.tryParse(val) ?? double.tryParse(val)?.toInt() ?? fallback;
  }
  return fallback;
}

String formatTicketCategory(dynamic cat) {
  final c = cat?.toString() ?? '';
  switch (c) {
    case 'internet-lambat':
      return 'Internet Lambat / Lemot';
    case 'tidak-ada-koneksi':
      return 'Tidak Ada Koneksi Internet';
    case 'los-merah':
      return 'Lampu LOS Berkedip Merah';
    case 'modem':
      return 'Kendala Router Modem';
    case 'ganti-password':
      return 'Kendala Sandi / SSID WiFi';
    case 'kabel-rusak':
      return 'Kabel Fiber Optik Rusak';
    case 'lainnya':
      return 'Kendala Lainnya';
    default:
      return c.isNotEmpty ? c : 'Gangguan Umum';
  }
}

void main() {
  runApp(const WifiNetApp());
}

class WifiNetApp extends StatelessWidget {
  const WifiNetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WIFI.net',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
          primary: const Color(0xFF2563EB),
          surface: Colors.white,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          titleTextStyle: TextStyle(
            color: Color(0xFF0F172A),
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          iconTheme: IconThemeData(color: Color(0xFF0F172A)),
        ),
      ),
      home: const RootScreen(),
    );
  }
}

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  void _refresh() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (ApiService.currentUser == null) {
      return LoginScreen(onLoginSuccess: _refresh);
    }

    final role = ApiService.currentUser!['role'];
    if (role == 'admin') {
      return AdminMainScreen(onLogout: _refresh);
    }

    return CustomerMainScreen(onLogout: _refresh);
  }
}

// ==========================================
// 1. LOGIN SCREEN
// ==========================================
class LoginScreen extends StatefulWidget {
  final VoidCallback onLoginSuccess;
  const LoginScreen({super.key, required this.onLoginSuccess});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController(text: 'Siti Aminah');
  final _passwordController = TextEditingController(text: 'wifi123');
  bool _isAdminMode = false;
  bool _isLoading = false;
  String? _errorMessage;
  bool _obscurePassword = true;

  Future<void> _handleLogin() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final res = await ApiService.login(
      _usernameController.text.trim(),
      _passwordController.text,
    );

    setState(() {
      _isLoading = false;
    });

    if (res['ok'] == true) {
      widget.onLoginSuccess();
    } else {
      setState(() {
        _errorMessage = res['error'] ?? 'Gagal masuk.';
      });
    }
  }

  void _switchMode(bool admin) {
    setState(() {
      _isAdminMode = admin;
      _errorMessage = null;
      if (admin) {
        _usernameController.text = 'admin';
        _passwordController.text = 'admin123';
      } else {
        _usernameController.text = 'Siti Aminah';
        _passwordController.text = 'wifi123';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo Lockup
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.wifi, size: 48, color: Color(0xFF2563EB)),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'WIFI',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      '.net',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF2563EB),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _isAdminMode ? 'Portal Admin Bisnis' : 'Layanan Internet RT/RW Net Mandiri',
                  style: const TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 32),

                // Card Form
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          _isAdminMode ? 'Masuk Portal Admin' : 'Selamat Datang Kembali',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _isAdminMode
                              ? 'Kelola pelanggan dan operasional jaringan.'
                              : 'Masuk untuk mengelola tagihan & koneksi WiFi Anda.',
                          style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                        ),
                        const SizedBox(height: 20),

                        // Username Field
                        TextField(
                          controller: _usernameController,
                          decoration: InputDecoration(
                            labelText: _isAdminMode ? 'ID Admin' : 'Nama / No. WhatsApp / ID Pelanggan',
                            prefixIcon: const Icon(Icons.person_outline, size: 20),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Password Field
                        TextField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: 'Kata Sandi',
                            prefixIcon: const Icon(Icons.lock_outline, size: 20),
                            suffixIcon: IconButton(
                              icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, size: 20),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          ),
                        ),

                        if (_errorMessage != null) ...[
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFFCA5A5)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline, color: Colors.red, size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _errorMessage!,
                                    style: const TextStyle(color: Colors.red, fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 22),

                        // Submit Button
                        ElevatedButton(
                          onPressed: _isLoading ? null : _handleLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2563EB),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                )
                              : Text(
                                  _isAdminMode ? 'Masuk Admin' : 'Masuk Pelanggan',
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                ),
                        ),
                        const SizedBox(height: 12),

                        // Toggle Mode Button
                        TextButton.icon(
                          onPressed: () => _switchMode(!_isAdminMode),
                          icon: Icon(
                            _isAdminMode ? Icons.people_outline : Icons.shield_outlined,
                            size: 18,
                            color: const Color(0xFF475569),
                          ),
                          label: Text(
                            _isAdminMode ? 'Masuk sebagai Pelanggan' : 'Masuk sebagai Admin',
                            style: const TextStyle(color: Color(0xFF475569), fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                InkWell(
                  onTap: _showServerConfigDialog,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.dns_rounded, size: 14, color: Color(0xFF64748B)),
                        const SizedBox(width: 6),
                        Text(
                          'Server: ${Uri.tryParse(ApiService.baseUrl)?.host ?? 'localhost'} (Atur IP HP)',
                          style: const TextStyle(color: Color(0xFF64748B), fontSize: 11.5, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showServerConfigDialog() {
    final hostCtrl = TextEditingController(text: Uri.tryParse(ApiService.baseUrl)?.host ?? 'localhost');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Row(
          children: [
            Icon(Icons.settings_ethernet_rounded, color: Color(0xFF2563EB)),
            SizedBox(width: 8),
            Text('Pengaturan Server API', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Gunakan "localhost" untuk Chrome Web atau HP via kabel USB (adb reverse). Jika demo via WiFi/Hotspot di HP Android, masukkan IPv4 laptop Anda (contoh: 192.168.1.15).',
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B), height: 1.4),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: hostCtrl,
              decoration: InputDecoration(
                labelText: 'IP Laptop / Host Backend',
                hintText: 'Contoh: 192.168.43.100',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                isDense: true,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              ApiService.setCustomServerHost('localhost');
              setState(() {});
              Navigator.pop(ctx);
              AppToast.info(context, 'Server direset ke localhost');
            },
            child: const Text('Reset Localhost'),
          ),
          ElevatedButton(
            onPressed: () {
              final raw = hostCtrl.text.trim();
              if (raw.isNotEmpty) {
                final fullUrl = ApiService.setCustomServerHost(raw);
                setState(() {});
                Navigator.pop(ctx);
                AppToast.success(context, 'Terhubung ke $fullUrl', title: 'Server Disimpan');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// 2. CUSTOMER MAIN SCREEN (CLEAN EXECUTIVE HUB)
// ==========================================
class CustomerMainScreen extends StatelessWidget {
  final VoidCallback onLogout;
  const CustomerMainScreen({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: CustomerDashboardTab(onLogout: onLogout),
    );
  }
}

// --- TAB 1: CUSTOMER DASHBOARD (LAMAN UTAMA) ---
class CustomerDashboardTab extends StatefulWidget {
  final VoidCallback onLogout;
  const CustomerDashboardTab({
    super.key,
    required this.onLogout,
  });

  @override
  State<CustomerDashboardTab> createState() => _CustomerDashboardTabState();
}

class _CustomerDashboardTabState extends State<CustomerDashboardTab> {
  bool _isRefreshing = false;

  Future<void> _refreshData() async {
    setState(() => _isRefreshing = true);
    final res = await ApiService.getCustomerDashboard();
    setState(() => _isRefreshing = false);
    if (res['ok'] == true && res['account'] != null) {
      ApiService.currentUser = res['account'];
      if (mounted) setState(() {});
    }
  }

  void _showPaymentModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => PaymentBottomSheet(
        onPaymentSuccess: () {
          _refreshData();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ApiService.currentUser ?? {};
    final isPaid = user['paymentStatus'] == 'paid';
    final name = user['name'] ?? 'Pelanggan';
    final packageName = user['packageName'] ?? 'Paket Fiber 20 Mbps';
    final fee = user['subscriptionFee'] ?? 150000;
    final speed = user['speedMbps'] ?? 20;
    final ipRouter = user['ipRouter'] ?? '192.168.1.1';

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _refreshData,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
            // Header Row
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: const Color(0xFF2563EB),
                  child: Text(
                    name.split(' ').map((p) => p.isNotEmpty ? p[0] : '').take(2).join(),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(color: Color(0xFF10B981), shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 6),
                          const Text('Online / Terhubung', style: TextStyle(fontSize: 12, color: Color(0xFF10B981), fontWeight: FontWeight.w600)),
                        ],
                      ),
                      Text('Halo, $name', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                    ],
                  ),
                ),
                IconButton(
                  icon: _isRefreshing
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.refresh),
                  tooltip: 'Segarkan Data',
                  onPressed: _refreshData,
                ),
                IconButton(
                  icon: const Icon(Icons.logout, color: Color(0xFFEF4444)),
                  tooltip: 'Keluar dari Akun',
                  onPressed: () async {
                    final confirm = await AppDialog.showConfirm(
                      context: context,
                      title: 'Keluar dari Akun?',
                      message: 'Apakah Anda yakin ingin keluar dari sesi aplikasi WIFI.net ini?',
                      confirmLabel: 'Ya, Keluar',
                      cancelLabel: 'Batal',
                      isDanger: true,
                      icon: Icons.logout_rounded,
                    );
                    if (confirm == true) {
                      await ApiService.logout();
                      widget.onLogout();
                      if (context.mounted) {
                        AppToast.info(context, 'Anda telah keluar dari akun.', title: 'Sesi Berakhir');
                      }
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Plan Card (Blue Gradient)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E3A8A), Color(0xFF2563EB), Color(0xFF38BDF8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: const Color(0xFF2563EB).withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(0, 6)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
                        child: const Text('PAKET ANDA', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                      Text('$speed Mbps', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(packageName, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text('Rp ${fee.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')} / bulan',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 15)),
                  const SizedBox(height: 16),
                  const Divider(color: Colors.white24),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('IP Router: $ipRouter', style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12)),
                      const Icon(Icons.speed, color: Colors.white, size: 20),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Bill Alert
            if (isPaid)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: Color(0xFF10B981),
                      child: Icon(Icons.check, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Semua Tagihan Sudah Lunas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          Text('Terima kasih! Masa aktif s/d 27 November 2026.', style: TextStyle(fontSize: 12, color: Color(0xFF047857))),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded, color: Color(0xFFD97706), size: 24),
                        const SizedBox(width: 8),
                        const Text('Tagihan Oktober 2026 Belum Lunas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF92400E))),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Total Tagihan', style: TextStyle(fontSize: 12, color: Color(0xFF78350F))),
                            Text('Rp ${fee.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF92400E))),
                          ],
                        ),
                        ElevatedButton(
                          onPressed: _showPaymentModal,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD97706),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            elevation: 0,
                          ),
                          child: const Text('Bayar Sekarang', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 24),

            // Quick Actions Section Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Layanan & Akses Cepat',
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                        letterSpacing: -0.3,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Pintasan kelola koneksi, tagihan, dan bantuan teknisi',
                      style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFDBEAFE)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.bolt_rounded, size: 14, color: Color(0xFF2563EB)),
                      SizedBox(width: 4),
                      Text(
                        'Pintas',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1D4ED8)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Quick Actions Grid (Responsive 2-col on mobile, 4-col on tablet/desktop)
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 640;
                return GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: isWide ? 4 : 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: isWide ? 1.45 : 1.22,
                  children: [
                    _buildQuickActionCard(
                      icon: isPaid ? Icons.receipt_long_rounded : Icons.payments_rounded,
                      gradientColors: isPaid
                          ? const [Color(0xFF2563EB), Color(0xFF1D4ED8)]
                          : const [Color(0xFFD97706), Color(0xFFB45309)],
                      title: isPaid ? 'Lihat Tagihan' : 'Bayar Tagihan',
                      subtitle: isPaid ? 'Rincian & invoice paket' : 'Bayar via QRIS & Virtual Account',
                      badgeText: isPaid ? '✓ Lunas' : 'Belum Bayar',
                      badgeBg: isPaid ? const Color(0xFFECFDF5) : const Color(0xFFFFFBEB),
                      badgeBorder: isPaid ? const Color(0xFFA7F3D0) : const Color(0xFFFDE68A),
                      badgeTextColor: isPaid ? const Color(0xFF047857) : const Color(0xFFB45309),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CustomerBillingScreen(
                              onPaySuccess: _refreshData,
                            ),
                          ),
                        );
                        _refreshData();
                      },
                    ),
                    _buildQuickActionCard(
                      icon: Icons.receipt_outlined,
                      gradientColors: const [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                      title: 'Riwayat Struk',
                      subtitle: 'Arsip bukti bayar sah',
                      badgeText: 'Digital',
                      badgeBg: const Color(0xFFF5F3FF),
                      badgeBorder: const Color(0xFFDDD6FE),
                      badgeTextColor: const Color(0xFF6D28D9),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CustomerReceiptHistoryScreen(),
                          ),
                        );
                        _refreshData();
                      },
                    ),
                    _buildQuickActionCard(
                      icon: Icons.support_agent_rounded,
                      gradientColors: const [Color(0xFFEA580C), Color(0xFFC2410C)],
                      title: 'Lapor Gangguan',
                      subtitle: 'Bantuan teknisi siaga',
                      badgeText: '24/7 CS',
                      badgeBg: const Color(0xFFFFF7ED),
                      badgeBorder: const Color(0xFFFFEDD5),
                      badgeTextColor: const Color(0xFFC2410C),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CustomerHelpScreen(),
                          ),
                        );
                      },
                    ),
                    _buildQuickActionCard(
                      icon: Icons.wifi_password_rounded,
                      gradientColors: const [Color(0xFF059669), Color(0xFF047857)],
                      title: 'Sandi Router WiFi',
                      subtitle: 'Keamanan koneksi rumah',
                      badgeText: 'Router',
                      badgeBg: const Color(0xFFECFDF5),
                      badgeBorder: const Color(0xFFA7F3D0),
                      badgeTextColor: const Color(0xFF047857),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CustomerRouterPasswordScreen(
                              onPasswordChanged: _refreshData,
                            ),
                          ),
                        );
                        _refreshData();
                      },
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),

            // Tips Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFDE68A)),
                    ),
                    child: const Icon(Icons.lightbulb_rounded, color: Color(0xFFD97706), size: 22),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tips Kecepatan WiFi Optimal',
                          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Bila internet melambat, matikan adaptor router selama 10 detik lalu nyalakan kembali untuk mereset cache sinyal.',
                          style: TextStyle(fontSize: 12, color: Color(0xFF64748B), height: 1.3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  ),
);
}

  Widget _buildQuickActionCard({
    required IconData icon,
    required List<Color> gradientColors,
    required String title,
    required String subtitle,
    required String badgeText,
    required Color badgeBg,
    required Color badgeBorder,
    required Color badgeTextColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        splashColor: gradientColors.first.withValues(alpha: 0.12),
        highlightColor: gradientColors.first.withValues(alpha: 0.05),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.035),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Top Row: Icon Container & Badge Pill
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: gradientColors,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(11),
                      boxShadow: [
                        BoxShadow(
                          color: gradientColors.first.withValues(alpha: 0.28),
                          blurRadius: 7,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Icon(icon, color: Colors.white, size: 20),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7.5, vertical: 3),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: badgeBorder, width: 0.9),
                    ),
                    child: Text(
                      badgeText,
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                        color: badgeTextColor,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Bottom Section: Title, Subtitle, and subtle mini arrow
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F172A),
                            letterSpacing: -0.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                            height: 1.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      size: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 1. SCREEN: LIHAT TAGIHAN (BULAN INI)
// ==========================================
class CustomerBillingScreen extends StatefulWidget {
  final VoidCallback onPaySuccess;
  const CustomerBillingScreen({
    super.key,
    required this.onPaySuccess,
  });

  @override
  State<CustomerBillingScreen> createState() => _CustomerBillingScreenState();
}

class _CustomerBillingScreenState extends State<CustomerBillingScreen> {
  void _showPaymentModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => PaymentBottomSheet(
        onPaymentSuccess: () {
          widget.onPaySuccess();
          if (mounted) setState(() {});
        },
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF0F172A))),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ApiService.currentUser ?? {};
    final isPaid = user['paymentStatus'] == 'paid';
    final formattedFee = formatRupiah(user['subscriptionFee'] ?? 150000);
    final packageName = user['packageName'] ?? 'Paket Fiber 20 Mbps';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A), size: 22),
          tooltip: 'Kembali',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Lihat Tagihan WiFi',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Color(0xFF0F172A)),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // TAGIHAN VIEW (Murni Tagihan Aktif - Tanpa Tab Riwayat Struk)
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [
                    BoxShadow(color: const Color(0xFF0F172A).withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Tagihan Oktober 2026', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A))),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: isPaid ? const Color(0xFFECFDF5) : const Color(0xFFFFFBEB),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: isPaid ? const Color(0xFFA7F3D0) : const Color(0xFFFDE68A)),
                          ),
                          child: Text(
                            isPaid ? '✓ Lunas' : 'Belum Lunas',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: isPaid ? const Color(0xFF047857) : const Color(0xFFB45309),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(packageName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                    const SizedBox(height: 6),
                    Text(formattedFee, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
                    const Divider(height: 32),
                    _buildDetailRow('Langganan Bulanan', formattedFee),
                    const SizedBox(height: 10),
                    _buildDetailRow('Biaya Admin & Layanan', 'Rp 0 (Gratis)'),
                    const SizedBox(height: 10),
                    _buildDetailRow('Batas Jatuh Tempo', '27 November 2026'),
                    const SizedBox(height: 22),
                    if (!isPaid)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _showPaymentModal,
                          icon: const Icon(Icons.qr_code_scanner_rounded, size: 20),
                          label: const Text('Bayar Tagihan via Midtrans', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2563EB),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            elevation: 0,
                          ),
                        ),
                      )
                    else
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFA7F3D0)),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Tagihan Anda sudah lunas. Layanan aktif lancar!',
                              style: TextStyle(color: Color(0xFF047857), fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Tombol Kembali
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back_rounded, size: 18, color: Color(0xFFDC2626)),
                  label: const Text(
                    'Kembali',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFFDC2626)),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: const Color(0xFFFEF2F2),
                    foregroundColor: const Color(0xFFDC2626),
                    side: const BorderSide(color: Color(0xFFFCA5A5), width: 1.2),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 1B. SCREEN: RIWAYAT STRUK PEMBAYARAN DIGITAL
// ==========================================
class CustomerReceiptHistoryScreen extends StatefulWidget {
  const CustomerReceiptHistoryScreen({super.key});

  @override
  State<CustomerReceiptHistoryScreen> createState() => _CustomerReceiptHistoryScreenState();
}

class _CustomerReceiptHistoryScreenState extends State<CustomerReceiptHistoryScreen> {
  List<dynamic> _invoices = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchBilling();
  }

  Future<void> _fetchBilling() async {
    setState(() => _loading = true);
    final res = await ApiService.getCustomerBilling();
    setState(() => _loading = false);
    if (res['ok'] == true && res['invoices'] != null) {
      setState(() {
        _invoices = res['invoices'];
      });
    }
  }

  void _showReceiptDialog(Map<String, dynamic> inv) {
    final user = ApiService.currentUser ?? {};
    final isPaid = inv['status'] == 'paid';
    final formattedAmount = formatRupiah(inv['amount']);

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (ctx, anim1, anim2) => const SizedBox(),
      transitionBuilder: (ctx, anim1, anim2, child) {
        return StatefulBuilder(
          builder: (ctx, setDlgState) => Transform.scale(
            scale: Curves.easeOutBack.transform(anim1.value),
            child: AlertDialog(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              contentPadding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: isPaid ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isPaid ? Icons.check_circle_rounded : Icons.pending_actions_rounded,
                      color: isPaid ? const Color(0xFF16A34A) : const Color(0xFFD97706),
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isPaid ? 'Bukti Pembayaran Sah' : 'Rincian Tagihan',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'WIFI.net RT/RW Mandiri',
                    style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      children: [
                        _buildReceiptRow('Nomor Invoice', inv['invoice_number'] ?? 'INV-${inv['id'] ?? '2026'}'),
                        const SizedBox(height: 8),
                        _buildReceiptRow('Periode', inv['period'] ?? '-'),
                        const SizedBox(height: 8),
                        _buildReceiptRow('Nama Pelanggan', user['name'] ?? 'Pelanggan'),
                        const SizedBox(height: 8),
                        _buildReceiptRow('Paket Internet', user['packageName'] ?? 'Paket Fiber'),
                        const SizedBox(height: 8),
                        _buildReceiptRow('Metode Bayar', inv['paid_via'] ?? (isPaid ? 'QRIS' : 'Belum Dibayar')),
                        const Divider(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total Pembayaran', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
                            Text(
                              formattedAmount,
                              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: isPaid ? const Color(0xFF16A34A) : const Color(0xFFDC2626)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
              actions: [
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Tutup Struk', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildReceiptRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
        Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF0F172A))),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A), size: 22),
          tooltip: 'Kembali',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Riwayat Struk Digital',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Color(0xFF0F172A)),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchBilling,
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 820),
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      // Header card info
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F3FF),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFDDD6FE)),
                        ),
                        child: const Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: Color(0xFF8B5CF6),
                              child: Icon(Icons.receipt_long_rounded, color: Colors.white, size: 20),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Arsip Struk Pembayaran Sah',
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF5B21B6)),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Klik transaksi untuk melihat detail struk resmi dan bukti lunas.',
                                    style: TextStyle(fontSize: 12, color: Color(0xFF6D28D9)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      const Text('Daftar Arsip Struk Tagihan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A))),
                      const SizedBox(height: 12),

                      if (_invoices.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: const Center(
                            child: Column(
                              children: [
                                Icon(Icons.receipt_outlined, size: 40, color: Color(0xFF94A3B8)),
                                SizedBox(height: 8),
                                Text('Belum ada riwayat struk tagihan.', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w500)),
                              ],
                            ),
                          ),
                        )
                      else
                        ..._invoices.map((inv) {
                          final invPaid = inv['status'] == 'paid';
                          final invFormatted = formatRupiah(inv['amount']);
                          return Card(
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: const BorderSide(color: Color(0xFFE2E8F0)),
                            ),
                            margin: const EdgeInsets.only(bottom: 12),
                            color: Colors.white,
                            child: InkWell(
                              onTap: () => _showReceiptDialog(inv),
                              borderRadius: BorderRadius.circular(16),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 20,
                                      backgroundColor: invPaid ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7),
                                      child: Icon(
                                        invPaid ? Icons.check_circle_rounded : Icons.access_time_rounded,
                                        color: invPaid ? const Color(0xFF15803D) : const Color(0xFFB45309),
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(inv['period'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A))),
                                          const SizedBox(height: 2),
                                          Text(
                                            invPaid ? 'Lunas · ${inv['paid_via'] ?? 'QRIS'}' : 'Jatuh Tempo: ${inv['due_date'] ?? '-'}',
                                            style: TextStyle(color: invPaid ? const Color(0xFF15803D) : const Color(0xFFB45309), fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(invFormatted, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: Color(0xFF0F172A))),
                                        const SizedBox(height: 4),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFEFF6FF),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text('Lihat Struk', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFF2563EB))),
                                              SizedBox(width: 2),
                                              Icon(Icons.chevron_right, size: 12, color: Color(0xFF2563EB)),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),

                      const SizedBox(height: 28),

                      // Tombol Kembali
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.arrow_back_rounded, size: 18, color: Color(0xFFDC2626)),
                          label: const Text(
                            'Kembali',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFFDC2626)),
                          ),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: const Color(0xFFFEF2F2),
                            foregroundColor: const Color(0xFFDC2626),
                            side: const BorderSide(color: Color(0xFFFCA5A5), width: 1.2),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

// ==========================================
// 2. SCREEN: LAPOR GANGGUAN & BANTUAN
// ==========================================
class CustomerHelpScreen extends StatefulWidget {
  const CustomerHelpScreen({super.key});

  @override
  State<CustomerHelpScreen> createState() => _CustomerHelpScreenState();
}

class _CustomerHelpScreenState extends State<CustomerHelpScreen> {
  final _descController = TextEditingController();
  String _selectedCategory = 'internet-lambat';
  bool _sending = false;
  List<dynamic> _myTickets = [];
  bool _loadingTickets = true;

  @override
  void initState() {
    super.initState();
    _fetchMyTickets();
  }

  Future<void> _fetchMyTickets() async {
    setState(() => _loadingTickets = true);
    final user = ApiService.currentUser ?? {};
    final userId = user['id']?.toString();
    final res = await ApiService.getTickets(userId: userId);
    if (mounted) {
      setState(() {
        _loadingTickets = false;
        if (res['ok'] == true && res['tickets'] != null) {
          _myTickets = res['tickets'];
        }
      });
    }
  }

  Future<void> _submitTicket() async {
    if (_descController.text.trim().isEmpty) {
      AppToast.error(context, 'Keterangan kendala wajib diisi.', title: 'Form Belum Lengkap');
      return;
    }

    setState(() => _sending = true);
    final res = await ApiService.sendTicket(
      category: _selectedCategory,
      description: _descController.text.trim(),
    );
    setState(() => _sending = false);

    if (mounted) {
      if (res['ok'] == true) {
        _descController.clear();
        _fetchMyTickets();
        AppToast.success(
          context,
          res['message'] ?? 'Laporan gangguan berhasil dikirim ke teknisi.',
          title: 'Laporan Terkirim',
        );
      } else {
        AppToast.error(
          context,
          res['error'] ?? 'Gagal mengirim laporan kendala.',
          title: 'Gagal Mengirim',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A), size: 22),
          tooltip: 'Kembali',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Lapor Gangguan & Bantuan',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Color(0xFF0F172A)),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _fetchMyTickets,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Support Hotline Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(color: const Color(0xFF2563EB).withValues(alpha: 0.28), blurRadius: 10, offset: const Offset(0, 4)),
                    ],
                  ),
                  child: const Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.white24,
                        child: Icon(Icons.headset_mic_rounded, color: Colors.white, size: 26),
                      ),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Customer Service & Teknisi 24 Jam', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white)),
                            SizedBox(height: 3),
                            Text('Respon cepat WhatsApp RT/RW Net: 0812-3456-7890', style: TextStyle(fontSize: 12, color: Colors.white70)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Form Ticket Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: [
                      BoxShadow(color: const Color(0xFF0F172A).withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('Form Tiket Laporan Kendala', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A))),
                      const SizedBox(height: 4),
                      const Text('Pilih jenis kendala agar teknisi dapat membawa perlengkapan yang tepat.', style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
                      const SizedBox(height: 18),

                      // Dropdown
                      DropdownButtonFormField<String>(
                        initialValue: _selectedCategory,
                        decoration: InputDecoration(
                          labelText: 'Kategori Kendala *',
                          prefixIcon: const Icon(Icons.category_outlined, size: 20),
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'internet-lambat', child: Text('Internet Lambat / Lemot')),
                          DropdownMenuItem(value: 'tidak-ada-koneksi', child: Text('Tidak Ada Koneksi Internet')),
                          DropdownMenuItem(value: 'los-merah', child: Text('Lampu Router LOS Berkedip Merah')),
                          DropdownMenuItem(value: 'modem', child: Text('Kendala Perangkat Router Modem')),
                          DropdownMenuItem(value: 'ganti-password', child: Text('Kendala Ganti Password / SSID')),
                          DropdownMenuItem(value: 'kabel-rusak', child: Text('Kabel Fiber Optik Tertekuk / Putus')),
                          DropdownMenuItem(value: 'lainnya', child: Text('Kendala Lainnya')),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedCategory = val);
                        },
                      ),
                      const SizedBox(height: 14),

                      TextField(
                        controller: _descController,
                        maxLines: 4,
                        decoration: InputDecoration(
                          labelText: 'Keterangan Detail Gangguan *',
                          hintText: 'Contoh: Sudah restart modem sejak jam 14.00 tapi lampu internet tetap mati...',
                          hintStyle: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          alignLabelWithHint: true,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                        ),
                      ),
                      const SizedBox(height: 18),

                      ElevatedButton.icon(
                        onPressed: _sending ? null : _submitTicket,
                        icon: _sending
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Icon(Icons.send_rounded, size: 18),
                        label: Text(_sending ? 'Mengirim Laporan...' : 'Kirim Laporan ke Teknisi', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEA580C),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // SECTION: RIWAYAT LAPORAN & BALASAN DARI ADMIN
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Riwayat Laporan & Balasan Admin',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
                    ),
                    IconButton(
                      icon: _loadingTickets
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.refresh_rounded, size: 20, color: Color(0xFF2563EB)),
                      tooltip: 'Segarkan Balasan',
                      onPressed: _fetchMyTickets,
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                if (_loadingTickets)
                  const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()))
                else if (_myTickets.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: const Center(
                      child: Column(
                        children: [
                          Icon(Icons.inbox_rounded, color: Color(0xFF94A3B8), size: 36),
                          SizedBox(height: 8),
                          Text(
                            'Belum ada laporan kendala yang dikirim.',
                            style: TextStyle(color: Color(0xFF64748B), fontSize: 13, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ..._myTickets.map((t) {
                    final status = t['status'] ?? 'open';
                    final isResolved = status == 'resolved';
                    final isInProgress = status == 'in_progress';
                    final hasReply = t['admin_reply'] != null && t['admin_reply'].toString().trim().isNotEmpty;

                    final statusLabel = isResolved
                        ? '✓ Selesai Ditangani'
                        : isInProgress
                            ? '⚙ Sedang Diproses'
                            : '⏳ Menunggu Teknisi';
                    final statusColor = isResolved
                        ? const Color(0xFF15803D)
                        : isInProgress
                            ? const Color(0xFF1D4ED8)
                            : const Color(0xFFB45309);
                    final statusBg = isResolved
                        ? const Color(0xFFDCFCE7)
                        : isInProgress
                            ? const Color(0xFFEFF6FF)
                            : const Color(0xFFFEF3C7);
                    final statusBorder = isResolved
                        ? const Color(0xFFA7F3D0)
                        : isInProgress
                            ? const Color(0xFFBFDBFE)
                            : const Color(0xFFFDE68A);

                    return Card(
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: hasReply ? const Color(0xFF93C5FD) : const Color(0xFFE2E8F0),
                          width: hasReply ? 1.4 : 1,
                        ),
                      ),
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    formatTicketCategory(t['category']),
                                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: statusBg,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: statusBorder),
                                  ),
                                  child: Text(
                                    statusLabel,
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: statusColor),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              t['description'] ?? '',
                              style: const TextStyle(fontSize: 13.5, color: Color(0xFF0F172A), height: 1.35),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Dilaporkan: ${t['created_at'] ?? '-'}',
                              style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                            ),

                            // PESAN DARI ADMIN JIKA SUDAH DIBALAS
                            if (hasReply) ...[
                              const SizedBox(height: 12),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFFBFDBFE)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Row(
                                      children: [
                                        Icon(Icons.support_agent_rounded, size: 18, color: Color(0xFF2563EB)),
                                        SizedBox(width: 8),
                                        Text(
                                          'Pesan & Tanggapan Admin:',
                                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: Color(0xFF1D4ED8)),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      t['admin_reply'].toString(),
                                      style: const TextStyle(fontSize: 13, color: Color(0xFF1E3A8A), height: 1.35),
                                    ),
                                    if (t['replied_at'] != null) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        'Waktu tanggapan: ${t['replied_at']}',
                                        style: const TextStyle(fontSize: 10.5, color: Color(0xFF3B82F6)),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ] else ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: const Color(0xFFE2E8F0)),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(Icons.access_time_rounded, size: 15, color: Color(0xFF94A3B8)),
                                    SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Laporan telah diterima. Menunggu keterangan balasan dari admin.',
                                        style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),

                const SizedBox(height: 28),

                // Tombol Kembali
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded, size: 18, color: Color(0xFFDC2626)),
                    label: const Text(
                      'Kembali',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFFDC2626)),
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: const Color(0xFFFEF2F2),
                      foregroundColor: const Color(0xFFDC2626),
                      side: const BorderSide(color: Color(0xFFFCA5A5), width: 1.2),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 3. SCREEN: SANDI ROUTER WIFI & KEAMANAN
// ==========================================
class CustomerRouterPasswordScreen extends StatefulWidget {
  final VoidCallback onPasswordChanged;
  const CustomerRouterPasswordScreen({super.key, required this.onPasswordChanged});

  @override
  State<CustomerRouterPasswordScreen> createState() => _CustomerRouterPasswordScreenState();
}

class _CustomerRouterPasswordScreenState extends State<CustomerRouterPasswordScreen> {
  final _otpCtrl = TextEditingController(text: '123456');
  final _passCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _obscureConfirm = true;
  bool _submitting = false;

  String? _otpError;
  String? _passError;
  String? _confirmError;

  Future<void> _handleSavePassword() async {
    setState(() {
      _otpError = _otpCtrl.text.trim().isEmpty ? 'Kode OTP wajib diisi' : null;
      _passError = _passCtrl.text.trim().length < 6 ? 'Kata sandi minimal 6 karakter' : null;
      _confirmError = _confirmPassCtrl.text != _passCtrl.text ? 'Konfirmasi kata sandi tidak cocok' : null;
    });

    if (_otpError != null || _passError != null || _confirmError != null) return;

    setState(() => _submitting = true);
    final res = await ApiService.changePassword(
      otp: _otpCtrl.text.trim(),
      newPassword: _passCtrl.text.trim(),
    );
    setState(() => _submitting = false);

    if (mounted) {
      if (res['ok'] == true) {
        _passCtrl.clear();
        _confirmPassCtrl.clear();
        widget.onPasswordChanged();
        AppToast.success(context, res['message'] ?? 'Kata sandi router WiFi berhasil diperbarui.', title: 'Sandi Diperbarui');
      } else {
        AppToast.error(context, res['error'] ?? 'Gagal memperbarui sandi router WiFi.', title: 'Gagal Menyimpan');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ApiService.currentUser ?? {};
    final ipRouter = user['ipRouter'] ?? '192.168.1.1';
    final mac = user['macAddress'] ?? 'A4:91:B1:2C:4D:5E';
    final name = user['name'] ?? 'Pelanggan';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A), size: 22),
          tooltip: 'Kembali',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Sandi Router WiFi & Keamanan',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Color(0xFF0F172A)),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Router Device Info Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [
                    BoxShadow(color: const Color(0xFF0F172A).withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECFDF5),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.router_rounded, color: Color(0xFF059669), size: 20),
                        ),
                        const SizedBox(width: 10),
                        const Text('Perangkat Router Modem Aktif', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A))),
                      ],
                    ),
                    const Divider(height: 24),
                    _buildInfoRow('Nama SSID WiFi', 'WIFI.net - $name'),
                    const SizedBox(height: 8),
                    _buildInfoRow('IP Gateway Router', ipRouter),
                    const SizedBox(height: 8),
                    _buildInfoRow('MAC Address', mac),
                    const SizedBox(height: 8),
                    _buildInfoRow('Status Proteksi', 'WPA2-PSK (Aman)'),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Form Ganti Sandi Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [
                    BoxShadow(color: const Color(0xFF0F172A).withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Perbarui Sandi Router WiFi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A))),
                    const SizedBox(height: 4),
                    const Text('Sandi ini digunakan saat perangkat terhubung ke router WiFi rumah Anda.', style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
                    const SizedBox(height: 16),

                    // Demo OTP Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFBFDBFE)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.shield_outlined, color: Color(0xFF2563EB), size: 18),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Kode Verifikasi OTP Demo: 123456',
                              style: TextStyle(fontSize: 12, color: Color(0xFF1D4ED8), fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    TextField(
                      controller: _otpCtrl,
                      decoration: InputDecoration(
                        labelText: 'Kode OTP Verifikasi *',
                        prefixIcon: const Icon(Icons.pin_outlined, size: 20),
                        filled: true,
                        fillColor: _otpError != null ? const Color(0xFFFFF1F2) : const Color(0xFFF8FAFC),
                        errorText: _otpError,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: _otpError != null ? const Color(0xFFDC2626) : const Color(0xFFE2E8F0)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    TextField(
                      controller: _passCtrl,
                      obscureText: _obscurePass,
                      decoration: InputDecoration(
                        labelText: 'Kata Sandi Baru *',
                        prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                        suffixIcon: IconButton(
                          icon: Icon(_obscurePass ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 20),
                          onPressed: () => setState(() => _obscurePass = !_obscurePass),
                        ),
                        filled: true,
                        fillColor: _passError != null ? const Color(0xFFFFF1F2) : const Color(0xFFF8FAFC),
                        errorText: _passError,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: _passError != null ? const Color(0xFFDC2626) : const Color(0xFFE2E8F0)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    TextField(
                      controller: _confirmPassCtrl,
                      obscureText: _obscureConfirm,
                      decoration: InputDecoration(
                        labelText: 'Ulangi Kata Sandi Baru *',
                        prefixIcon: const Icon(Icons.lock_reset_rounded, size: 20),
                        suffixIcon: IconButton(
                          icon: Icon(_obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 20),
                          onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                        ),
                        filled: true,
                        fillColor: _confirmError != null ? const Color(0xFFFFF1F2) : const Color(0xFFF8FAFC),
                        errorText: _confirmError,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: _confirmError != null ? const Color(0xFFDC2626) : const Color(0xFFE2E8F0)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    ElevatedButton.icon(
                      onPressed: _submitting ? null : _handleSavePassword,
                      icon: _submitting
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.save_rounded, size: 18),
                      label: Text(_submitting ? 'Menyimpan Sandi...' : 'Simpan Sandi Router Baru', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF059669),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Tombol Kembali
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back_rounded, size: 18, color: Color(0xFFDC2626)),
                  label: const Text(
                    'Kembali',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFFDC2626)),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: const Color(0xFFFEF2F2),
                    foregroundColor: const Color(0xFFDC2626),
                    side: const BorderSide(color: Color(0xFFFCA5A5), width: 1.2),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
        Text(value, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
      ],
    );
  }
}

// --- BOTTOM SHEET PAYMENT (MIDTRANS SANDBOX INTEGRATED) ---
class PaymentBottomSheet extends StatefulWidget {
  final VoidCallback onPaymentSuccess;
  final String period;
  final int? invoiceId;
  const PaymentBottomSheet({
    super.key,
    required this.onPaymentSuccess,
    this.period = 'Oktober 2026',
    this.invoiceId,
  });

  @override
  State<PaymentBottomSheet> createState() => _PaymentBottomSheetState();
}

class _PaymentBottomSheetState extends State<PaymentBottomSheet> {
  String _selectedMethod = 'QRIS';
  bool _processing = false;
  bool _checkingStatus = false;
  Map<String, dynamic>? _chargeData;
  String? _statusNote;
  Timer? _autoPollTimer;

  @override
  void dispose() {
    _autoPollTimer?.cancel();
    super.dispose();
  }

  void _copyText(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    AppToast.info(context, '$label disalin: $text', title: 'Tersalin');
  }

  void _openLink(String url, String label) {
    final opened = openUrlInBrowser(url);
    Clipboard.setData(ClipboardData(text: url));
    if (opened) {
      AppToast.info(context, '$label dibuka di tab browser baru (link juga disalin).');
    } else {
      AppToast.info(context, 'Link $label disalin ke clipboard. Buka di browser HP Anda.', title: 'Link Disalin');
    }
  }

  Future<void> _createMidtransCharge() async {
    setState(() {
      _processing = true;
      _statusNote = null;
    });
    final res = await ApiService.createMidtransCharge(
      method: _selectedMethod,
      period: widget.period,
      invoiceId: widget.invoiceId,
    );
    if (!mounted) return;
    setState(() => _processing = false);

    if (res['ok'] == true) {
      setState(() {
        _chargeData = res;
      });
      _startAutoPolling();
    } else {
      AppToast.error(
        context,
        res['error'] ?? 'Gagal membuat tagihan Midtrans Sandbox.',
        title: 'Kendala Midtrans',
      );
    }
  }

  void _startAutoPolling() {
    _autoPollTimer?.cancel();
    _autoPollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted && _chargeData != null && !_checkingStatus) {
        _checkStatus(silent: true);
      }
    });
  }

  Future<void> _checkStatus({bool silent = false}) async {
    final orderId = _chargeData?['order_id']?.toString();
    if (orderId == null || orderId.isEmpty) return;

    if (!silent) {
      setState(() => _checkingStatus = true);
    }

    final res = await ApiService.checkMidtransStatus(orderId);
    if (!mounted) return;

    if (!silent) {
      setState(() => _checkingStatus = false);
    }

    if (res['ok'] == true && res['settled'] == true) {
      _autoPollTimer?.cancel();
      Navigator.pop(context);
      widget.onPaymentSuccess();
      AppToast.success(
        context,
        res['message'] ?? 'Pembayaran Midtrans Sandbox telah terkonfirmasi lunas!',
        title: 'Pembayaran Berhasil',
      );
    } else if (!silent) {
      final msg = res['message']?.toString() ?? res['error']?.toString() ?? 'Pembayaran masih pending.';
      setState(() => _statusNote = msg);
      AppToast.info(context, msg, title: 'Status Transaksi');
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxH = MediaQuery.of(context).size.height * 0.88;
    return Container(
      constraints: BoxConstraints(maxHeight: maxH),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        left: 22,
        right: 22,
        top: 14,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: _chargeData == null ? _buildMethodSelectionStep() : _buildMidtransInstructionStep(),
      ),
    );
  }

  Widget _buildMethodSelectionStep() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 42,
            height: 4,
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFCBD5E1),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.account_balance_wallet_outlined, color: Color(0xFF2563EB), size: 22),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Pembayaran Midtrans', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                    Container(
                      margin: const EdgeInsets.only(top: 2),
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF7ED),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFFED7AA)),
                      ),
                      child: const Text('SANDBOX MODE', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: Color(0xFFC2410C))),
                    ),
                  ],
                ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.close, color: Color(0xFF64748B), size: 20),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildMethodCard('QRIS', 'Instant QRIS (GoPay, Dana, OVO)', 'Tampil kode QR resmi Midtrans Sandbox', Icons.qr_code_scanner_rounded),
        const SizedBox(height: 9),
        _buildMethodCard('BCA', 'BCA Virtual Account', 'Nomor VA BCA otomatis dari Midtrans', Icons.account_balance_rounded),
        const SizedBox(height: 9),
        _buildMethodCard('BRI', 'BRI Virtual Account (BRIVA)', 'Nomor BRIVA otomatis dari Midtrans', Icons.account_balance_rounded),
        const SizedBox(height: 9),
        _buildMethodCard('BNI', 'BNI Virtual Account', 'Nomor VA BNI otomatis dari Midtrans', Icons.account_balance_rounded),
        const SizedBox(height: 9),
        _buildMethodCard('MANDIRI', 'Mandiri Bill Payment', 'Biller Code & Bill Key dari Midtrans', Icons.account_balance_rounded),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: _processing ? null : _createMidtransCharge,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2563EB),
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: _processing
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : Text('Buat Pembayaran ($_selectedMethod)', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        ),
      ],
    );
  }

  Widget _buildMidtransInstructionStep() {
    final data = _chargeData!;
    final orderId = data['order_id']?.toString() ?? '-';
    final amountStr = formatRupiah(data['gross_amount'] ?? 0);
    final paymentLabel = data['payment_label']?.toString() ?? _selectedMethod;
    final vaNumber = data['va_number']?.toString();
    final billerCode = data['biller_code']?.toString();
    final billKey = data['bill_key']?.toString();
    final qrUrl = data['qr_url']?.toString();
    final qrString = data['qr_string']?.toString();
    final redirectUrl = data['redirect_url']?.toString();
    final notice = data['notice']?.toString();
    final expiryTime = data['expiry_time']?.toString();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 42,
            height: 4,
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFCBD5E1),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7ED),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFDBA74)),
                  ),
                  child: const Text('MIDTRANS SANDBOX', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: Color(0xFFC2410C))),
                ),
                const SizedBox(width: 8),
                Text(paymentLabel, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A))),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.close, color: Color(0xFF64748B), size: 20),
              onPressed: () {
                _autoPollTimer?.cancel();
                Navigator.pop(context);
              },
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Amount & Order ID Box
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Tagihan', style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
                  Text(amountStr, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF2563EB))),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Order ID', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                  InkWell(
                    onTap: () => _copyText(orderId, 'Order ID'),
                    child: Row(
                      children: [
                        Text(orderId, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF0F172A))),
                        const SizedBox(width: 4),
                        const Icon(Icons.copy_rounded, size: 13, color: Color(0xFF2563EB)),
                      ],
                    ),
                  ),
                ],
              ),
              if (expiryTime != null && expiryTime.isNotEmpty) ...[
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Batas Waktu', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                    Text(expiryTime, style: const TextStyle(fontSize: 11.5, color: Color(0xFF475569))),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (notice != null && notice.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFDE68A)),
            ),
            child: Text(notice, style: const TextStyle(fontSize: 11.5, color: Color(0xFF92400E))),
          ),
        ],

        // QRIS UI
        if (qrUrl != null && qrUrl.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFDBEAFE), width: 1.5),
            ),
            child: Column(
              children: [
                const Text('Scan atau Gunakan URL QR di Simulator', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    ApiService.getMidtransQrProxyUrl(orderId),
                    width: 185,
                    height: 185,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => Container(
                      width: 185,
                      height: 185,
                      color: const Color(0xFFF1F5F9),
                      alignment: Alignment.center,
                      child: const Padding(
                        padding: EdgeInsets.all(12),
                        child: Text('QR Code siap digunakan via tombol Salin URL QR di bawah.', textAlign: TextAlign.center, style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _copyText(qrUrl, 'QR Image URL'),
                      icon: const Icon(Icons.copy_rounded, size: 15),
                      label: const Text('Salin QR Image URL', style: TextStyle(fontSize: 12)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF2563EB),
                        side: const BorderSide(color: Color(0xFF93C5FD)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    if (qrString != null && qrString.isNotEmpty)
                      OutlinedButton.icon(
                        onPressed: () => _copyText(qrString, 'QR String'),
                        icon: const Icon(Icons.qr_code_rounded, size: 15),
                        label: const Text('Salin QR String', style: TextStyle(fontSize: 12)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF475569),
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ] else if (billerCode != null && billKey != null) ...[
          // Mandiri E-Channel UI
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFBFDBFE)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Detail Mandiri Bill Payment', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: Color(0xFF1E3A8A))),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Kode Perusahaan (Biller Code)', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                        Text(billerCode, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
                      ],
                    ),
                    TextButton.icon(
                      onPressed: () => _copyText(billerCode, 'Biller Code'),
                      icon: const Icon(Icons.copy_rounded, size: 15),
                      label: const Text('Salin'),
                    ),
                  ],
                ),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Kode Pembayaran (Bill Key)', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                        Text(billKey, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Color(0xFF2563EB))),
                      ],
                    ),
                    TextButton.icon(
                      onPressed: () => _copyText(billKey, 'Bill Key'),
                      icon: const Icon(Icons.copy_rounded, size: 15),
                      label: const Text('Salin'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ] else if (vaNumber != null && vaNumber.isNotEmpty) ...[
          // Virtual Account Number UI (BCA / BRI / BNI / Permata)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFBFDBFE)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Nomor Virtual Account ($_selectedMethod)', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1E3A8A))),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: SelectableText(
                        vaNumber,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF0F172A), letterSpacing: 0.6),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _copyText(vaNumber, 'Nomor VA'),
                      icon: const Icon(Icons.copy_rounded, size: 15),
                      label: const Text('Salin VA', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ] else if (redirectUrl != null && redirectUrl.isNotEmpty) ...[
          // Snap Fallback UI
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFBFDBFE)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Halaman Pembayaran Midtrans Snap', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1E3A8A))),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () => _openLink(redirectUrl, 'Midtrans Snap Checkout'),
                  icon: const Icon(Icons.open_in_new_rounded, size: 17),
                  label: const Text('Buka Halaman Bayar Snap Midtrans', style: TextStyle(fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 12),

        // Panduan Simulator Midtrans
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.science_outlined, size: 16, color: Color(0xFF334155)),
                  SizedBox(width: 6),
                  Text('Cara Tes Bayar via Midtrans Simulator:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0F172A))),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                qrUrl != null
                    ? '1. Klik "Salin QR Image URL" di atas.\n2. Buka simulator.sandbox.midtrans.com -> menu QRIS.\n3. Tempel URL QR -> klik Scan/Pay.\n4. Status di aplikasi ini otomatis lunas dalam beberapa detik.'
                    : '1. Klik "Salin VA" di atas.\n2. Buka simulator.sandbox.midtrans.com -> pilih $_selectedMethod.\n3. Tempel Nomor VA -> klik Inquire -> klik Pay.\n4. Status di aplikasi ini otomatis lunas dalam beberapa detik.',
                style: const TextStyle(fontSize: 11.5, color: Color(0xFF475569), height: 1.4),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _openLink(
                    qrUrl != null
                        ? 'https://simulator.sandbox.midtrans.com/qris/index'
                        : 'https://simulator.sandbox.midtrans.com/',
                    'Simulator Midtrans',
                  ),
                  icon: const Icon(Icons.open_in_new_rounded, size: 15),
                  label: const Text('Buka Midtrans Sandbox Simulator', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF0F172A),
                    side: const BorderSide(color: Color(0xFFCBD5E1)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                  ),
                ),
              ),
            ],
          ),
        ),

        if (_statusNote != null) ...[
          const SizedBox(height: 10),
          Text(
            _statusNote!,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11.5, color: Color(0xFFB45309), fontWeight: FontWeight.w600),
          ),
        ],

        const SizedBox(height: 14),

        ElevatedButton.icon(
          onPressed: _checkingStatus ? null : () => _checkStatus(silent: false),
          icon: _checkingStatus
              ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
              : const Icon(Icons.sync_rounded, size: 18),
          label: Text(_checkingStatus ? 'Memeriksa ke Midtrans...' : 'Cek Status Pembayaran Midtrans', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF16A34A),
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () {
            _autoPollTimer?.cancel();
            setState(() {
              _chargeData = null;
              _statusNote = null;
            });
          },
          child: const Text('Pilih Metode Pembayaran Lain', style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
        ),
      ],
    );
  }

  Widget _buildMethodCard(String key, String title, String subtitle, IconData icon) {
    final isSelected = _selectedMethod == key;
    return InkWell(
      onTap: () => setState(() => _selectedMethod = key),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFDBEAFE) : const Color(0xFFE2E8F0),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF64748B), size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13.5,
                      color: isSelected ? const Color(0xFF1E3A8A) : const Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF94A3B8),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 3. ADMIN MAIN SCREEN (WITH FULL CRUD)
// ==========================================
class AdminMainScreen extends StatefulWidget {
  final VoidCallback onLogout;
  const AdminMainScreen({super.key, required this.onLogout});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  Map<String, dynamic>? _dashboardData;
  bool _loading = true;
  int _activeNavIndex = 0; // 0: Ringkasan & Finansial, 1: Kelola Pelanggan, 2: Kelola Tagihan, 3: Pengeluaran
  String _customerSearchQuery = '';
  String _customerFilter = 'all'; // 'all', 'active', 'inactive', 'paid', 'unpaid'
  String _invoiceFilter = 'all'; // 'all', 'paid', 'unpaid'
  String _invoiceSearchQuery = '';
  String _expenseFilter = 'all';
  String _ticketFilter = 'all'; // 'all', 'open', 'in_progress', 'resolved'
  String _ticketSearchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() => _loading = true);
    final res = await ApiService.getAdminDashboard();
    setState(() => _loading = false);
    if (res['ok'] == true) {
      setState(() => _dashboardData = res);
    }
  }

  // --- CRUD PELANGGAN: MODAL TAMBAH / EDIT ---
  void _openCustomerFormModal([Map<String, dynamic>? customer]) {
    final isEdit = customer != null;
    final nameCtrl = TextEditingController(text: customer?['name'] ?? '');
    final phoneCtrl = TextEditingController(text: customer?['username'] ?? '');
    final pkgCtrl = TextEditingController(text: customer?['packageName'] ?? 'Paket Fiber 20 Mbps');
    final speedCtrl = TextEditingController(text: '${customer?['speedMbps'] ?? 20}');
    final feeCtrl = TextEditingController(text: '${customer?['subscriptionFee'] ?? 150000}');
    final ipCtrl = TextEditingController(text: customer?['ipRouter'] ?? '192.168.1.50');
    String status = customer?['serviceStatus'] ?? 'active';

    String? nameError;
    String? phoneError;
    String? pkgError;
    String? feeError;
    bool hasSubmitted = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 14,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top drag handle
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            isEdit ? Icons.edit_note_rounded : Icons.person_add_rounded,
                            color: const Color(0xFF2563EB),
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          isEdit ? 'Edit Data Pelanggan' : 'Tambah Pelanggan Baru',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Color(0xFF64748B), size: 20),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // In-modal validation error banner
                if (hasSubmitted && (nameError != null || phoneError != null || pkgError != null || feeError != null)) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFECDD3)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.error_outline_rounded, color: Color(0xFFDC2626), size: 20),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Harap lengkapi kolom yang bertanda merah di bawah ini.',
                            style: TextStyle(color: Color(0xFF991B1B), fontSize: 12.5, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                TextField(
                  controller: nameCtrl,
                  onChanged: (val) {
                    if (hasSubmitted) {
                      setModalState(() {
                        nameError = val.trim().isEmpty ? 'Nama lengkap harus diisi' : null;
                      });
                    }
                  },
                  decoration: InputDecoration(
                    labelText: 'Nama Lengkap Pelanggan *',
                    prefixIcon: const Icon(Icons.person_outline, size: 20),
                    filled: true,
                    fillColor: nameError != null ? const Color(0xFFFFF1F2) : const Color(0xFFF8FAFC),
                    errorText: nameError,
                    errorStyle: const TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.w500, fontSize: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: nameError != null ? const Color(0xFFDC2626) : const Color(0xFFE2E8F0)),
                    ),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5)),
                    errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.5)),
                    focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.8)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phoneCtrl,
                  onChanged: (val) {
                    if (hasSubmitted) {
                      setModalState(() {
                        phoneError = val.trim().isEmpty ? 'Nomor WhatsApp / Username harus diisi' : null;
                      });
                    }
                  },
                  decoration: InputDecoration(
                    labelText: 'Nomor WhatsApp / Username *',
                    prefixIcon: const Icon(Icons.phone_outlined, size: 20),
                    filled: true,
                    fillColor: phoneError != null ? const Color(0xFFFFF1F2) : const Color(0xFFF8FAFC),
                    errorText: phoneError,
                    errorStyle: const TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.w500, fontSize: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: phoneError != null ? const Color(0xFFDC2626) : const Color(0xFFE2E8F0)),
                    ),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5)),
                    errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.5)),
                    focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.8)),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: pkgCtrl,
                        onChanged: (val) {
                          if (hasSubmitted) {
                            setModalState(() {
                              pkgError = val.trim().isEmpty ? 'Nama paket harus diisi' : null;
                            });
                          }
                        },
                        decoration: InputDecoration(
                          labelText: 'Nama Paket *',
                          prefixIcon: const Icon(Icons.wifi, size: 20),
                          filled: true,
                          fillColor: pkgError != null ? const Color(0xFFFFF1F2) : const Color(0xFFF8FAFC),
                          errorText: pkgError,
                          errorStyle: const TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.w500, fontSize: 11),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: pkgError != null ? const Color(0xFFDC2626) : const Color(0xFFE2E8F0)),
                          ),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5)),
                          errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.5)),
                          focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.8)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: speedCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Mbps',
                          prefixIcon: const Icon(Icons.speed, size: 20),
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: feeCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (val) {
                    if (hasSubmitted) {
                      setModalState(() {
                        feeError = (val.trim().isEmpty || (int.tryParse(val.trim()) ?? 0) <= 0) ? 'Biaya langganan harus diisi' : null;
                      });
                    }
                  },
                  decoration: InputDecoration(
                    labelText: 'Biaya Langganan Bulanan (Rp) *',
                    prefixIcon: const Icon(Icons.payments_outlined, size: 20),
                    filled: true,
                    fillColor: feeError != null ? const Color(0xFFFFF1F2) : const Color(0xFFF8FAFC),
                    errorText: feeError,
                    errorStyle: const TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.w500, fontSize: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: feeError != null ? const Color(0xFFDC2626) : const Color(0xFFE2E8F0)),
                    ),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5)),
                    errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.5)),
                    focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.8)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ipCtrl,
                  decoration: InputDecoration(
                    labelText: 'IP Router Modem',
                    prefixIcon: const Icon(Icons.router_outlined, size: 20),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5)),
                  ),
                ),
                if (isEdit) ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: status,
                    decoration: InputDecoration(
                      labelText: 'Status Layanan',
                      prefixIcon: const Icon(Icons.toggle_on_outlined, size: 20),
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5)),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'active', child: Text('Aktif (Online)')),
                      DropdownMenuItem(value: 'inactive', child: Text('Nonaktif (Dinonaktifkan)')),
                    ],
                    onChanged: (val) {
                      if (val != null) setModalState(() => status = val);
                    },
                  ),
                ],
                const SizedBox(height: 22),
                ElevatedButton(
                  onPressed: () async {
                    final name = nameCtrl.text.trim();
                    final phone = phoneCtrl.text.trim();
                    final pkg = pkgCtrl.text.trim();
                    final fee = int.tryParse(feeCtrl.text.trim()) ?? 0;

                    setModalState(() {
                      hasSubmitted = true;
                      nameError = name.isEmpty ? 'Nama lengkap harus diisi' : null;
                      phoneError = phone.isEmpty ? 'Nomor WhatsApp / Username harus diisi' : null;
                      pkgError = pkg.isEmpty ? 'Nama paket harus diisi' : null;
                      feeError = fee <= 0 ? 'Biaya langganan harus diisi' : null;
                    });

                    if (name.isEmpty || phone.isEmpty || pkg.isEmpty || fee <= 0) {
                      return;
                    }

                    Navigator.pop(ctx);
                    if (isEdit) {
                      final res = await ApiService.updateCustomer(
                        customerId: customer['id'],
                        name: name,
                        username: phone,
                        packageName: pkg,
                        speedMbps: int.tryParse(speedCtrl.text.trim()) ?? 20,
                        subscriptionFee: fee,
                        serviceStatus: status,
                        ipRouter: ipCtrl.text.trim(),
                      );
                      if (mounted) {
                        if (res['ok'] == true) {
                          AppToast.success(context, 'Data pelanggan "$name" berhasil diperbarui.', title: 'Pelanggan Diperbarui');
                        } else {
                          AppToast.error(context, res['error'] ?? 'Gagal memperbarui data pelanggan.', title: 'Kendala');
                        }
                      }
                    } else {
                      final res = await ApiService.createCustomer(
                        name: name,
                        username: phone,
                        packageName: pkg,
                        speedMbps: int.tryParse(speedCtrl.text.trim()) ?? 20,
                        subscriptionFee: fee,
                        ipRouter: ipCtrl.text.trim(),
                      );
                      if (mounted) {
                        if (res['ok'] == true) {
                          AppToast.success(context, 'Pelanggan baru "$name" berhasil ditambahkan ke database.', title: 'Pelanggan Ditambahkan');
                        } else {
                          AppToast.error(context, res['error'] ?? 'Gagal menambahkan pelanggan baru.', title: 'Kendala');
                        }
                      }
                    }
                    _loadDashboard();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(
                    isEdit ? 'Simpan Perubahan' : 'Tambah Pelanggan',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- CRUD PELANGGAN: HAPUS ---
  void _confirmDeleteCustomer(Map<String, dynamic> customer) async {
    final confirm = await AppDialog.showConfirm(
      context: context,
      title: 'Hapus Pelanggan?',
      message: 'Apakah Anda yakin ingin menghapus data pelanggan "${customer['name']}"? Seluruh data tagihan dan riwayat akun ini akan dihapus permanen.',
      confirmLabel: 'Ya, Hapus Data',
      cancelLabel: 'Batal',
      isDanger: true,
      icon: Icons.delete_outline_rounded,
    );

    if (confirm == true) {
      final res = await ApiService.deleteCustomer(customer['id']);
      if (mounted) {
        if (res['ok'] == true) {
          AppToast.success(
            context,
            'Data pelanggan "${customer['name']}" berhasil dihapus.',
            title: 'Pelanggan Dihapus',
          );
        } else {
          AppToast.error(
            context,
            res['error'] ?? 'Gagal menghapus data pelanggan.',
            title: 'Gagal Hapus',
          );
        }
      }
      _loadDashboard();
    }
  }

  void _toggleCustomerStatus(Map<String, dynamic> c) async {
    final active = c['serviceStatus'] == 'active';
    await ApiService.toggleCustomerStatus(c['id']);
    if (mounted) {
      AppToast.info(
        context,
        'Status layanan ${c['name']} diubah menjadi ${active ? 'Nonaktif' : 'Aktif'}.',
        title: 'Status Berubah',
      );
    }
    _loadDashboard();
  }

  // --- CRUD PENGELUARAN: MODAL TAMBAH / EDIT ---
  void _openExpenseFormModal([Map<String, dynamic>? expense]) {
    final isEdit = expense != null;
    final titleCtrl = TextEditingController(text: expense?['title'] ?? '');
    final amountCtrl = TextEditingController(text: '${expense?['amount'] ?? ''}');
    final noteCtrl = TextEditingController(text: expense?['note'] ?? '');
    String category = expense?['category'] ?? 'operations';

    String? titleError;
    String? amountError;
    bool hasSubmitted = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 14,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top drag handle
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            isEdit ? Icons.edit_note_rounded : Icons.receipt_long_rounded,
                            color: const Color(0xFF2563EB),
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          isEdit ? 'Edit Pengeluaran' : 'Tambah Pengeluaran',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Color(0xFF64748B), size: 20),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // In-modal validation error banner
                if (hasSubmitted && (titleError != null || amountError != null)) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFECDD3)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.error_outline_rounded, color: Color(0xFFDC2626), size: 20),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Harap lengkapi kolom yang bertanda merah di bawah ini.',
                            style: TextStyle(color: Color(0xFF991B1B), fontSize: 12.5, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                TextField(
                  controller: titleCtrl,
                  onChanged: (val) {
                    if (hasSubmitted) {
                      setModalState(() {
                        titleError = val.trim().isEmpty ? 'Judul keperluan pengeluaran harus diisi' : null;
                      });
                    }
                  },
                  decoration: InputDecoration(
                    labelText: 'Judul / Keperluan Pengeluaran *',
                    prefixIcon: const Icon(Icons.description_outlined, size: 20),
                    filled: true,
                    fillColor: titleError != null ? const Color(0xFFFFF1F2) : const Color(0xFFF8FAFC),
                    errorText: titleError,
                    errorStyle: const TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.w500, fontSize: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: titleError != null ? const Color(0xFFDC2626) : const Color(0xFFE2E8F0)),
                    ),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5)),
                    errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.5)),
                    focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.8)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (val) {
                    if (hasSubmitted) {
                      setModalState(() {
                        amountError = ((int.tryParse(val.trim()) ?? 0) <= 0) ? 'Jumlah biaya pengeluaran harus diisi' : null;
                      });
                    }
                  },
                  decoration: InputDecoration(
                    labelText: 'Jumlah Biaya (Rp) *',
                    prefixIcon: const Icon(Icons.payments_outlined, size: 20),
                    filled: true,
                    fillColor: amountError != null ? const Color(0xFFFFF1F2) : const Color(0xFFF8FAFC),
                    errorText: amountError,
                    errorStyle: const TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.w500, fontSize: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: amountError != null ? const Color(0xFFDC2626) : const Color(0xFFE2E8F0)),
                    ),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5)),
                    errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.5)),
                    focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.8)),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: category,
                  decoration: InputDecoration(
                    labelText: 'Kategori Pengeluaran',
                    prefixIcon: const Icon(Icons.category_outlined, size: 20),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5)),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'maintenance', child: Text('Perawatan / Maintenance')),
                    DropdownMenuItem(value: 'network', child: Text('Jaringan & Kabel Fiber')),
                    DropdownMenuItem(value: 'operations', child: Text('Operasional Kantor')),
                    DropdownMenuItem(value: 'other', child: Text('Lain-lain')),
                  ],
                  onChanged: (val) {
                    if (val != null) setModalState(() => category = val);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtrl,
                  decoration: InputDecoration(
                    labelText: 'Catatan Keterangan',
                    prefixIcon: const Icon(Icons.note_alt_outlined, size: 20),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5)),
                  ),
                ),
                const SizedBox(height: 22),
                ElevatedButton(
                  onPressed: () async {
                    final title = titleCtrl.text.trim();
                    final amount = int.tryParse(amountCtrl.text.trim()) ?? 0;

                    setModalState(() {
                      hasSubmitted = true;
                      titleError = title.isEmpty ? 'Judul keperluan pengeluaran harus diisi' : null;
                      amountError = amount <= 0 ? 'Jumlah biaya pengeluaran harus diisi' : null;
                    });

                    if (title.isEmpty || amount <= 0) {
                      return;
                    }

                    Navigator.pop(ctx);
                    if (isEdit) {
                      final res = await ApiService.updateExpense(
                        expenseId: expense['id'],
                        title: title,
                        amount: amount,
                        category: category,
                        note: noteCtrl.text.trim(),
                      );
                      if (mounted) {
                        if (res['ok'] == true) {
                          AppToast.success(context, 'Catatan pengeluaran "$title" berhasil diperbarui.', title: 'Pengeluaran Diperbarui');
                        } else {
                          AppToast.error(context, res['error'] ?? 'Gagal memperbarui pengeluaran.', title: 'Kendala');
                        }
                      }
                    } else {
                      final res = await ApiService.createExpense(
                        title: title,
                        amount: amount,
                        category: category,
                        note: noteCtrl.text.trim(),
                      );
                      if (mounted) {
                        if (res['ok'] == true) {
                          AppToast.success(context, 'Pengeluaran baru "$title" berhasil dicatat ke pembukuan.', title: 'Pengeluaran Dicatat');
                        } else {
                          AppToast.error(context, res['error'] ?? 'Gagal mencatat pengeluaran.', title: 'Kendala');
                        }
                      }
                    }
                    _loadDashboard();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F172A),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(
                    isEdit ? 'Simpan Pengeluaran' : 'Tambah Pengeluaran',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- CRUD PENGELUARAN: HAPUS ---
  void _confirmDeleteExpense(Map<String, dynamic> expense) async {
    final confirm = await AppDialog.showConfirm(
      context: context,
      title: 'Hapus Pengeluaran?',
      message: 'Apakah Anda yakin ingin menghapus catatan "${expense['title']}" sebesar Rp ${expense['amount']} dari pembukuan?',
      confirmLabel: 'Ya, Hapus Data',
      cancelLabel: 'Batal',
      isDanger: true,
      icon: Icons.delete_outline_rounded,
    );

    if (confirm == true) {
      final res = await ApiService.deleteExpense(expense['id']);
      if (mounted) {
        if (res['ok'] == true) {
          AppToast.success(
            context,
            'Catatan pengeluaran "${expense['title']}" berhasil dihapus.',
            title: 'Pengeluaran Dihapus',
          );
        } else {
          AppToast.error(
            context,
            res['error'] ?? 'Gagal menghapus pengeluaran.',
            title: 'Gagal Hapus',
          );
        }
      }
      _loadDashboard();
    }
  }

  // --- KELOLA TAGIHAN: MODAL TERBITKAN TAGIHAN BARU ---
  void _openCreateInvoiceModal() {
    final customers = (_dashboardData?['customers'] as List<dynamic>?) ?? [];
    if (customers.isEmpty) {
      AppToast.warning(context, 'Belum ada data pelanggan untuk dibuatkan tagihan.');
      return;
    }

    dynamic selectedCustomer = customers.first;
    final periodCtrl = TextEditingController(text: 'Oktober 2026');
    final amountCtrl = TextEditingController(text: '${selectedCustomer['subscriptionFee'] ?? 150000}');
    String status = 'unpaid';
    String? amountError;
    bool hasSubmitted = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 14,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.receipt_long_rounded, color: Color(0xFF2563EB), size: 22),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Terbitkan Tagihan Baru',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Color(0xFF64748B), size: 20),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (hasSubmitted && amountError != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFECDD3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline_rounded, color: Color(0xFFDC2626), size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            amountError!,
                            style: const TextStyle(color: Color(0xFF991B1B), fontSize: 12.5, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                DropdownButtonFormField<dynamic>(
                  value: selectedCustomer,
                  decoration: InputDecoration(
                    labelText: 'Pilih Pelanggan *',
                    prefixIcon: const Icon(Icons.person_outline, size: 20),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                  ),
                  items: customers.map((c) {
                    return DropdownMenuItem<dynamic>(
                      value: c,
                      child: Text('${c['name']} (${c['packageName']})', overflow: TextOverflow.ellipsis),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setModalState(() {
                        selectedCustomer = val;
                        amountCtrl.text = '${val['subscriptionFee'] ?? 150000}';
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: periodCtrl,
                  decoration: InputDecoration(
                    labelText: 'Periode Tagihan (Bulan & Tahun) *',
                    prefixIcon: const Icon(Icons.calendar_month_outlined, size: 20),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (val) {
                    if (hasSubmitted) {
                      setModalState(() {
                        amountError = ((int.tryParse(val.trim()) ?? 0) <= 0) ? 'Nominal tagihan harus lebih dari 0' : null;
                      });
                    }
                  },
                  decoration: InputDecoration(
                    labelText: 'Nominal Tagihan (Rp) *',
                    prefixIcon: const Icon(Icons.payments_outlined, size: 20),
                    filled: true,
                    fillColor: amountError != null ? const Color(0xFFFFF1F2) : const Color(0xFFF8FAFC),
                    errorText: amountError,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: amountError != null ? const Color(0xFFDC2626) : const Color(0xFFE2E8F0))),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: status,
                  decoration: InputDecoration(
                    labelText: 'Status Awal Tagihan',
                    prefixIcon: const Icon(Icons.check_circle_outline, size: 20),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'unpaid', child: Text('Belum Bayar (Menunggu Pembayaran)')),
                    DropdownMenuItem(value: 'paid', child: Text('Lunas (Sudah Dibayar)')),
                  ],
                  onChanged: (val) {
                    if (val != null) setModalState(() => status = val);
                  },
                ),
                const SizedBox(height: 22),
                ElevatedButton(
                  onPressed: () async {
                    final amount = int.tryParse(amountCtrl.text.trim()) ?? 0;
                    if (amount <= 0) {
                      setModalState(() {
                        hasSubmitted = true;
                        amountError = 'Nominal tagihan harus diisi lebih dari 0';
                      });
                      return;
                    }

                    Navigator.pop(ctx);
                    final res = await ApiService.createInvoice(
                      userId: selectedCustomer['numericId'] ?? selectedCustomer['id'],
                      period: periodCtrl.text.trim().isEmpty ? 'Oktober 2026' : periodCtrl.text.trim(),
                      amount: amount,
                      packageName: selectedCustomer['packageName'],
                      status: status,
                    );

                    if (mounted) {
                      if (res['ok'] == true) {
                        AppToast.success(context, 'Tagihan baru berhasil diterbitkan untuk ${selectedCustomer['name']}.', title: 'Tagihan Diterbitkan');
                      } else {
                        AppToast.error(context, res['error'] ?? 'Gagal menerbitkan tagihan.', title: 'Kendala');
                      }
                    }
                    _loadDashboard();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Terbitkan Tagihan Sekarang', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- KELOLA TAGIHAN: TOGGLE STATUS (LUNAS / BELUM BAYAR) ---
  void _toggleInvoiceStatus(Map<String, dynamic> invoice) async {
    final currentStatus = invoice['status'] ?? 'unpaid';
    final targetLabel = currentStatus == 'paid' ? 'BELUM BAYAR' : 'LUNAS';
    final res = await ApiService.toggleInvoiceStatus(invoice['id']);
    if (mounted) {
      if (res['ok'] == true) {
        AppToast.success(
          context,
          'Status tagihan ${invoice['invoice_number']} berhasil diubah menjadi $targetLabel.',
          title: 'Status Diperbarui',
        );
      } else {
        AppToast.error(context, res['error'] ?? 'Gagal mengubah status tagihan.');
      }
    }
    _loadDashboard();
  }

  // --- KELOLA TAGIHAN: HAPUS ---
  void _confirmDeleteInvoice(Map<String, dynamic> invoice) async {
    final confirm = await AppDialog.showConfirm(
      context: context,
      title: 'Hapus Tagihan?',
      message: 'Apakah Anda yakin ingin menghapus tagihan "${invoice['invoice_number']}" untuk ${invoice['customer_name'] ?? 'pelanggan'} sebesar ${formatRupiah(invoice['amount'])}?',
      confirmLabel: 'Ya, Hapus Tagihan',
      cancelLabel: 'Batal',
      isDanger: true,
      icon: Icons.delete_outline_rounded,
    );

    if (confirm == true) {
      final res = await ApiService.deleteInvoice(invoice['id']);
      if (mounted) {
        if (res['ok'] == true) {
          AppToast.success(context, 'Tagihan ${invoice['invoice_number']} berhasil dihapus.', title: 'Tagihan Dihapus');
        } else {
          AppToast.error(context, res['error'] ?? 'Gagal menghapus tagihan.');
        }
      }
      _loadDashboard();
    }
  }

  // --- LOGOUT ADMIN ---
  void _handleAdminLogout() async {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
    final confirm = await AppDialog.showConfirm(
      context: context,
      title: 'Keluar Portal Admin?',
      message: 'Apakah Anda yakin ingin mengakhiri sesi Administrator WIFI.net ini?',
      confirmLabel: 'Ya, Keluar',
      cancelLabel: 'Batal',
      isDanger: true,
      icon: Icons.logout_rounded,
    );
    if (confirm == true) {
      await ApiService.logout();
      widget.onLogout();
      if (mounted) {
        AppToast.info(context, 'Anda telah keluar dari Portal Admin.', title: 'Sesi Berakhir');
      }
    }
  }

  // ==========================================
  // SIDEBAR WIDGET (DRAWER / DESKTOP SIDEBAR)
  // ==========================================
  Widget _buildSidebar(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      elevation: 16,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(20)),
      ),
      width: 290,
      child: SafeArea(
        child: Column(
          children: [
            // Brand Header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 18, 12, 16),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF2563EB).withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.wifi_tethering_rounded, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('WIFI.net', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A))),
                        Text('Portal Bisnis RT/RW', style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B), size: 22),
                    tooltip: 'Tutup Menu',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            // Admin User Card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: Color(0xFF2563EB),
                    child: Icon(Icons.shield_rounded, color: Colors.white, size: 18),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Admin WIFI.net', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A))),
                        Row(
                          children: [
                            Icon(Icons.circle, color: Color(0xFF10B981), size: 7),
                            SizedBox(width: 4),
                            Text('Super Administrator', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 6),

            // Navigation Menu List
            Builder(
              builder: (ctx) {
                final tickets = (_dashboardData?['tickets'] as List<dynamic>?) ?? [];
                final openTicketsCount = tickets.where((t) => (t['status'] ?? 'open') == 'open').length;
                return Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      _buildNavItem(0, 'Ringkasan & Finansial', Icons.dashboard_rounded),
                      _buildNavItem(1, 'Kelola Pelanggan (CRUD)', Icons.people_alt_rounded),
                      _buildNavItem(2, 'Kelola Tagihan & Invoice', Icons.receipt_long_rounded),
                      _buildNavItem(3, 'Pengeluaran Operasional', Icons.account_balance_wallet_rounded),
                      _buildNavItem(4, 'Laporan Gangguan (Tiket)', Icons.support_agent_rounded, badgeCount: openTicketsCount),
                    ],
                  ),
                );
              },
            ),

            // Footer Actions
            Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
              ),
              child: Column(
                children: [
                  ListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                    leading: const Icon(Icons.refresh_rounded, color: Color(0xFF64748B), size: 20),
                    title: const Text('Segarkan Data', style: TextStyle(fontSize: 13, color: Color(0xFF475569), fontWeight: FontWeight.w600)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    onTap: () {
                      if (Navigator.of(context).canPop()) Navigator.of(context).pop();
                      _loadDashboard();
                    },
                  ),
                  ListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                    leading: const Icon(Icons.logout_rounded, color: Color(0xFFDC2626), size: 20),
                    title: const Text('Keluar Akun', style: TextStyle(fontSize: 13, color: Color(0xFFDC2626), fontWeight: FontWeight.bold)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    onTap: _handleAdminLogout,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, String title, IconData icon, {int? badgeCount}) {
    final isSelected = _activeNavIndex == index;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        selected: isSelected,
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        tileColor: Colors.transparent,
        selectedTileColor: const Color(0xFFEFF6FF),
        leading: Icon(
          icon,
          size: 20,
          color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF64748B),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            color: isSelected ? const Color(0xFF1D4ED8) : const Color(0xFF334155),
          ),
        ),
        trailing: (badgeCount != null && badgeCount > 0)
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFDC2626),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$badgeCount',
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              )
            : (isSelected
                ? Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(color: Color(0xFF2563EB), shape: BoxShape.circle),
                  )
                : null),
        onTap: () {
          setState(() => _activeNavIndex = index);
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        },
      ),
    );
  }

  // ==========================================
  // SECTION 1: EXECUTIVE FINANCIAL CARDS
  // ==========================================
  Widget _buildExecutiveFinancialCards(Map<String, dynamic> stats, List<dynamic> expenses) {
    final income = safeParseInt(stats['totalIncome']);
    final expense = safeParseInt(stats['totalExpenses']);
    final profit = safeParseInt(stats['netProfit'], income - expense);
    final marginPct = income > 0 ? ((profit / income) * 100).round() : 0;

    return LayoutBuilder(
      builder: (ctx, constraints) {
        final isWide = constraints.maxWidth >= 720;
        final cards = [
          // 1. Total Pemasukan
          _buildFinCard(
            title: 'Pemasukan (Lunas)',
            amount: income,
            subtitle: '${stats['totalPaid'] ?? 0} tagihan lunas bulan ini',
            badgeText: 'Tertagih',
            badgeColor: const Color(0xFF10B981),
            badgeBg: const Color(0xFFDCFCE7),
            icon: Icons.trending_up_rounded,
            iconColor: const Color(0xFF15803D),
            iconBg: const Color(0xFFDCFCE7),
            borderColor: const Color(0xFFBBF7D0),
            isPrimaryDark: false,
          ),
          // 2. Total Pengeluaran
          _buildFinCard(
            title: 'Pengeluaran Operasional',
            amount: expense,
            subtitle: '${expenses.length} transaksi beban operasional',
            badgeText: 'Biaya',
            badgeColor: const Color(0xFFE11D48),
            badgeBg: const Color(0xFFFEE2E2),
            icon: Icons.trending_down_rounded,
            iconColor: const Color(0xFFBE123C),
            iconBg: const Color(0xFFFEE2E2),
            borderColor: const Color(0xFFFECDD3),
            isPrimaryDark: false,
          ),
          // 3. Laba Bersih
          _buildFinCard(
            title: 'Laba Bersih Operasional',
            amount: profit,
            subtitle: profit >= 0 ? 'Kinerja keuangan surplus' : 'Pengeluaran melebihi pemasukan',
            badgeText: 'Margin $marginPct%',
            badgeColor: const Color(0xFF38BDF8),
            badgeBg: const Color(0xFF1E293B),
            icon: Icons.account_balance_wallet_rounded,
            iconColor: Colors.white,
            iconBg: const Color(0xFF2563EB),
            borderColor: const Color(0xFF334155),
            isPrimaryDark: true,
          ),
        ];

        if (isWide) {
          return Row(
            children: cards.map((c) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: c))).toList(),
          );
        } else {
          return Column(
            children: cards.map((c) => Padding(padding: const EdgeInsets.only(bottom: 12), child: c)).toList(),
          );
        }
      },
    );
  }

  Widget _buildFinCard({
    required String title,
    required int amount,
    required String subtitle,
    required String badgeText,
    Color badgeColor = Colors.green,
    required Color badgeBg,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required Color borderColor,
    required bool isPrimaryDark,
  }) {
    if (isPrimaryDark) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF334155)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF475569)),
                  ),
                  child: Text(badgeText, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: badgeColor)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(title, style: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8), fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Text(formatRupiah(amount), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF38BDF8))),
            const SizedBox(height: 6),
            Text(subtitle, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(badgeText, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: badgeColor)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(title, style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B), fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Text(formatRupiah(amount), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          const SizedBox(height: 6),
          Text(subtitle, style: const TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8))),
        ],
      ),
    );
  }

  // ==========================================
  // SECTION 2: EXECUTIVE METRIC CARDS
  // ==========================================
  Widget _buildExecutiveMetricCards(Map<String, dynamic> stats) {
    return LayoutBuilder(
      builder: (ctx, constraints) {
        final isWide = constraints.maxWidth >= 720;
        final tiles = [
          _buildStatCard(
            title: 'Total Pelanggan',
            value: '${stats['totalCustomers'] ?? 0}',
            subtext: 'Terdaftar di Database',
            icon: Icons.people_alt_rounded,
            color: const Color(0xFF2563EB),
            bg: const Color(0xFFEFF6FF),
          ),
          _buildStatCard(
            title: 'Tagihan Lunas',
            value: '${stats['totalPaid'] ?? 0}',
            subtext: 'Sudah Membayar',
            icon: Icons.check_circle_rounded,
            color: const Color(0xFF15803D),
            bg: const Color(0xFFDCFCE7),
          ),
          _buildStatCard(
            title: 'Belum Bayar',
            value: '${stats['totalUnpaid'] ?? 0}',
            subtext: 'Menunggu Pelunasan',
            icon: Icons.pending_actions_rounded,
            color: const Color(0xFFB45309),
            bg: const Color(0xFFFEF3C7),
          ),
          _buildStatCard(
            title: 'Laporan Kendala',
            value: '${stats['openTickets'] ?? 0}',
            subtext: 'Perlu Ditangani',
            icon: Icons.support_agent_rounded,
            color: const Color(0xFFDC2626),
            bg: const Color(0xFFFEF2F2),
            onTap: () => setState(() => _activeNavIndex = 4),
          ),
        ];

        if (isWide) {
          return Row(
            children: tiles.map((t) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: t))).toList(),
          );
        } else {
          return Row(
            children: tiles.map((t) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: t))).toList(),
          );
        }
      },
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String subtext,
    required IconData icon,
    required Color color,
    required Color bg,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                  child: Icon(icon, color: color, size: 18),
                ),
                Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
              ],
            ),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
            const SizedBox(height: 2),
            Text(subtext, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // SECTION 3: KELOLA PELANGGAN (CRUD)
  // ==========================================
  Widget _buildCustomerSection(List<dynamic> customers) {
    var filtered = customers.where((c) {
      final name = (c['name'] ?? '').toString().toLowerCase();
      final phone = (c['username'] ?? '').toString().toLowerCase();
      final q = _customerSearchQuery.toLowerCase();
      final matchQ = name.contains(q) || phone.contains(q);

      if (!matchQ) return false;
      if (_customerFilter == 'active') return c['serviceStatus'] == 'active';
      if (_customerFilter == 'inactive') return c['serviceStatus'] == 'inactive';
      if (_customerFilter == 'paid') return c['paymentStatus'] == 'paid';
      if (_customerFilter == 'unpaid') return c['paymentStatus'] != 'paid';
      return true;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Kelola Pelanggan (CRUD)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                Text('${customers.length} Pelanggan Terdaftar di Database MySQL', style: const TextStyle(color: Color(0xFF64748B), fontSize: 12.5)),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () => _openCustomerFormModal(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.person_add_rounded, size: 18),
              label: const Text('Tambah Pelanggan', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Search & Filter Bar
        TextField(
          onChanged: (val) => setState(() => _customerSearchQuery = val),
          decoration: InputDecoration(
            hintText: 'Cari pelanggan berdasarkan nama atau no. WhatsApp...',
            prefixIcon: const Icon(Icons.search_rounded, size: 20),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
          ),
        ),
        const SizedBox(height: 10),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterChip('Semua (${customers.length})', _customerFilter == 'all', () => setState(() => _customerFilter = 'all')),
              const SizedBox(width: 6),
              _buildFilterChip('Lunas', _customerFilter == 'paid', () => setState(() => _customerFilter = 'paid')),
              const SizedBox(width: 6),
              _buildFilterChip('Belum Bayar', _customerFilter == 'unpaid', () => setState(() => _customerFilter = 'unpaid')),
              const SizedBox(width: 6),
              _buildFilterChip('Aktif', _customerFilter == 'active', () => setState(() => _customerFilter = 'active')),
              const SizedBox(width: 6),
              _buildFilterChip('Nonaktif', _customerFilter == 'inactive', () => setState(() => _customerFilter = 'inactive')),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            alignment: Alignment.center,
            child: Column(
                children: [
                  Icon(Icons.search_off_rounded, size: 48, color: Colors.grey.shade400),
                  const SizedBox(height: 8),
                  const Text('Tidak ada pelanggan yang cocok dengan filter.', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                ],
              ),
          )
        else
          ...filtered.map((c) {
            final active = c['serviceStatus'] == 'active';
            final isPaid = c['paymentStatus'] == 'paid';
            return Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              margin: const EdgeInsets.only(bottom: 12),
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: active ? const Color(0xFFDBEAFE) : const Color(0xFFFEE2E2),
                          child: Icon(Icons.person, color: active ? const Color(0xFF2563EB) : const Color(0xFFDC2626), size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(c['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: Color(0xFF0F172A))),
                              const SizedBox(height: 2),
                              Text('${c['packageName']} (${c['speedMbps']} Mbps) · ${c['username']}',
                                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(formatRupiah(c['subscriptionFee'] ?? 0), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: Color(0xFF0F172A))),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: isPaid ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                isPaid ? 'Lunas' : 'Belum Bayar',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isPaid ? const Color(0xFF15803D) : const Color(0xFFB45309)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.router_outlined, size: 14, color: Colors.grey.shade600),
                            const SizedBox(width: 4),
                            Text('IP: ${c['ipRouter'] ?? '-'}', style: TextStyle(fontSize: 11.5, color: Colors.grey.shade700)),
                          ],
                        ),
                        Row(
                          children: [
                            OutlinedButton.icon(
                              onPressed: () => _openCustomerFormModal(c),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                side: const BorderSide(color: Color(0xFFCBD5E1)),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              icon: const Icon(Icons.edit_note_rounded, size: 16),
                              label: const Text('Edit', style: TextStyle(fontSize: 12)),
                            ),
                            const SizedBox(width: 6),
                            OutlinedButton.icon(
                              onPressed: () => _toggleCustomerStatus(c),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                side: BorderSide(color: active ? Colors.orange.shade300 : Colors.green.shade300),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              icon: Icon(active ? Icons.pause_circle_outline : Icons.play_circle_outline, size: 16, color: active ? Colors.orange : Colors.green),
                              label: Text(active ? 'Nonaktifkan' : 'Aktifkan', style: TextStyle(fontSize: 12, color: active ? Colors.orange : Colors.green)),
                            ),
                            const SizedBox(width: 6),
                            IconButton(
                              onPressed: () => _confirmDeleteCustomer(c),
                              icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                              tooltip: 'Hapus Pelanggan',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  // ==========================================
  // SECTION 4: KELOLA TAGIHAN & INVOICE (NEW)
  // ==========================================
  Widget _buildInvoiceSection(List<dynamic> invoices, List<dynamic> customers) {
    var filtered = invoices.where((inv) {
      final name = (inv['customer_name'] ?? '').toString().toLowerCase();
      final num = (inv['invoice_number'] ?? '').toString().toLowerCase();
      final q = _invoiceSearchQuery.toLowerCase();
      final matchQ = name.contains(q) || num.contains(q);

      if (!matchQ) return false;
      if (_invoiceFilter == 'paid') return inv['status'] == 'paid';
      if (_invoiceFilter == 'unpaid') return inv['status'] != 'paid';
      return true;
    }).toList();

    final paidCount = invoices.where((i) => i['status'] == 'paid').length;
    final unpaidCount = invoices.where((i) => i['status'] != 'paid').length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Kelola Tagihan & Invoice', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                Text('${invoices.length} Tagihan Terdaftar ($paidCount Lunas, $unpaidCount Belum Bayar)', style: const TextStyle(color: Color(0xFF64748B), fontSize: 12.5)),
              ],
            ),
            ElevatedButton.icon(
              onPressed: _openCreateInvoiceModal,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.add_card_rounded, size: 18),
              label: const Text('Terbitkan Tagihan', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Search & Filter Bar
        TextField(
          onChanged: (val) => setState(() => _invoiceSearchQuery = val),
          decoration: InputDecoration(
            hintText: 'Cari invoice atau nama pelanggan...',
            prefixIcon: const Icon(Icons.search_rounded, size: 20),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
          ),
        ),
        const SizedBox(height: 10),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterChip('Semua Tagihan (${invoices.length})', _invoiceFilter == 'all', () => setState(() => _invoiceFilter = 'all')),
              const SizedBox(width: 6),
              _buildFilterChip('Belum Bayar ($unpaidCount)', _invoiceFilter == 'unpaid', () => setState(() => _invoiceFilter = 'unpaid')),
              const SizedBox(width: 6),
              _buildFilterChip('Lunas ($paidCount)', _invoiceFilter == 'paid', () => setState(() => _invoiceFilter = 'paid')),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            alignment: Alignment.center,
            child: Column(
                children: [
                  Icon(Icons.receipt_outlined, size: 48, color: Colors.grey.shade400),
                  const SizedBox(height: 8),
                  const Text('Tidak ada tagihan yang cocok dengan filter.', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                ],
              ),
          )
        else
          ...filtered.map((inv) {
            final isPaid = inv['status'] == 'paid';
            return Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              margin: const EdgeInsets.only(bottom: 12),
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: isPaid ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7),
                          child: Icon(
                            isPaid ? Icons.check_circle_rounded : Icons.pending_actions_rounded,
                            color: isPaid ? const Color(0xFF15803D) : const Color(0xFFB45309),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(inv['invoice_number'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A))),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF1F5F9),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(inv['period'] ?? '', style: const TextStyle(fontSize: 10.5, color: Color(0xFF475569), fontWeight: FontWeight.w600)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text('${inv['customer_name'] ?? 'Pelanggan'} (${inv['customer_phone'] ?? '-'}) · ${inv['package_name']}',
                                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(formatRupiah(inv['amount'] ?? 0), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A))),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: isPaid ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                isPaid ? 'Lunas' : 'Belum Bayar',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isPaid ? const Color(0xFF15803D) : const Color(0xFFB45309)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isPaid ? 'Dibayar via: ${inv['paid_via'] ?? 'Sistem'}' : 'Jatuh tempo: ${inv['due_date'] ?? '27 tiap bulan'}',
                          style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                        ),
                        Row(
                          children: [
                            if (!isPaid)
                              ElevatedButton.icon(
                                onPressed: () => _toggleInvoiceStatus(inv),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF10B981),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                icon: const Icon(Icons.check_rounded, size: 16),
                                label: const Text('Tandai Lunas', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              )
                            else
                              OutlinedButton.icon(
                                onPressed: () => _toggleInvoiceStatus(inv),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  side: const BorderSide(color: Color(0xFFF59E0B)),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                icon: const Icon(Icons.replay_rounded, size: 16, color: Color(0xFFD97706)),
                                label: const Text('Tandai Belum Lunas', style: TextStyle(fontSize: 12, color: Color(0xFFD97706))),
                              ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: () => _confirmDeleteInvoice(inv),
                              icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                              tooltip: 'Hapus Tagihan',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  // ==========================================
  // SECTION 5: PENGELUARAN OPERASIONAL (CRUD)
  // ==========================================
  Widget _buildExpenseSection(List<dynamic> expenses) {
    var filtered = expenses.where((e) {
      if (_expenseFilter != 'all' && e['category'] != _expenseFilter) return false;
      return true;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Kelola Pengeluaran (CRUD)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                Text('${expenses.length} Catatan Biaya Operasional', style: const TextStyle(color: Color(0xFF64748B), fontSize: 12.5)),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () => _openExpenseFormModal(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F172A),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Tambah Pengeluaran', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const SizedBox(height: 14),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterChip('Semua Kategori', _expenseFilter == 'all', () => setState(() => _expenseFilter = 'all')),
              const SizedBox(width: 6),
              _buildFilterChip('Maintenance', _expenseFilter == 'maintenance', () => setState(() => _expenseFilter = 'maintenance')),
              const SizedBox(width: 6),
              _buildFilterChip('Jaringan Fiber', _expenseFilter == 'network', () => setState(() => _expenseFilter = 'network')),
              const SizedBox(width: 6),
              _buildFilterChip('Operasional', _expenseFilter == 'operations', () => setState(() => _expenseFilter = 'operations')),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            alignment: Alignment.center,
            child: Column(
                children: [
                  Icon(Icons.receipt_long_outlined, size: 48, color: Colors.grey.shade400),
                  const SizedBox(height: 8),
                  const Text('Belum ada catatan pengeluaran pada kategori ini.', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                ],
              ),
          )
        else
          ...filtered.map((e) => Card(
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: Color(0xFFE2E8F0))),
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.build_circle_outlined, color: Color(0xFFD97706), size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(e['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: Color(0xFF0F172A))),
                            const SizedBox(height: 2),
                            Text('Kategori: ${e['category']} · ${e['note'] ?? ''}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                          ],
                        ),
                      ),
                      Text(formatRupiah(e['amount'] ?? 0), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFFDC2626))),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.edit_note_rounded, size: 20, color: Color(0xFF2563EB)),
                        tooltip: 'Edit',
                        onPressed: () => _openExpenseFormModal(e),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                        tooltip: 'Hapus',
                        onPressed: () => _confirmDeleteExpense(e),
                      ),
                    ],
                  ),
                ),
              )),
      ],
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2563EB) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // SECTION 5: LAPORAN GANGGUAN & TIKET PELANGGAN
  // ==========================================
  Widget _buildTicketSection(List<dynamic> tickets) {
    var filtered = tickets.where((t) {
      final name = (t['user_name'] ?? '').toString().toLowerCase();
      final username = (t['username'] ?? '').toString().toLowerCase();
      final desc = (t['description'] ?? '').toString().toLowerCase();
      final reply = (t['admin_reply'] ?? '').toString().toLowerCase();
      final query = _ticketSearchQuery.toLowerCase();
      final matchQuery = query.isEmpty ||
          name.contains(query) ||
          username.contains(query) ||
          desc.contains(query) ||
          reply.contains(query);

      final status = (t['status'] ?? 'open').toString();
      if (!matchQuery) return false;
      if (_ticketFilter == 'open') return status == 'open';
      if (_ticketFilter == 'in_progress') return status == 'in_progress';
      if (_ticketFilter == 'resolved') return status == 'resolved';
      return true;
    }).toList();

    final openCount = tickets.where((t) => (t['status'] ?? 'open') == 'open').length;
    final inProgressCount = tickets.where((t) => t['status'] == 'in_progress').length;
    final resolvedCount = tickets.where((t) => t['status'] == 'resolved').length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Laporan Gangguan & Tiket Kendala', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                Text('${tickets.length} Laporan Masuk ($openCount Perlu Ditangani, $resolvedCount Selesai)',
                    style: const TextStyle(color: Color(0xFF64748B), fontSize: 12.5)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Search Bar
        TextField(
          onChanged: (val) => setState(() => _ticketSearchQuery = val),
          decoration: InputDecoration(
            hintText: 'Cari nama pelanggan, nomor WhatsApp, atau isi keluhan...',
            hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
            prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF64748B), size: 20),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
          ),
        ),
        const SizedBox(height: 12),

        // Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterChip('Semua (${tickets.length})', _ticketFilter == 'all', () => setState(() => _ticketFilter = 'all')),
              const SizedBox(width: 8),
              _buildFilterChip('Perlu Ditangani ($openCount)', _ticketFilter == 'open', () => setState(() => _ticketFilter = 'open')),
              const SizedBox(width: 8),
              _buildFilterChip('Sedang Diproses ($inProgressCount)', _ticketFilter == 'in_progress', () => setState(() => _ticketFilter = 'in_progress')),
              const SizedBox(width: 8),
              _buildFilterChip('Selesai ($resolvedCount)', _ticketFilter == 'resolved', () => setState(() => _ticketFilter = 'resolved')),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // List of Ticket Cards
        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.all(36),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: const Center(
              child: Column(
                children: [
                  Icon(Icons.mark_chat_read_rounded, color: Color(0xFF94A3B8), size: 40),
                  SizedBox(height: 10),
                  Text('Tidak ada laporan gangguan yang cocok.', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          )
        else
          ...filtered.map((t) {
            final status = t['status'] ?? 'open';
            final isResolved = status == 'resolved';
            final isInProgress = status == 'in_progress';
            final hasReply = t['admin_reply'] != null && t['admin_reply'].toString().trim().isNotEmpty;

            final statusLabel = isResolved
                ? 'Selesai'
                : isInProgress
                    ? 'Diproses'
                    : 'Perlu Ditangani';
            final statusColor = isResolved
                ? const Color(0xFF15803D)
                : isInProgress
                    ? const Color(0xFF1D4ED8)
                    : const Color(0xFFB45309);
            final statusBg = isResolved
                ? const Color(0xFFDCFCE7)
                : isInProgress
                    ? const Color(0xFFEFF6FF)
                    : const Color(0xFFFEF3C7);

            return Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: status == 'open' ? const Color(0xFFFDE68A) : const Color(0xFFE2E8F0), width: status == 'open' ? 1.4 : 1),
              ),
              margin: const EdgeInsets.only(bottom: 14),
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: statusBg,
                          child: Icon(
                            isResolved
                                ? Icons.check_circle_rounded
                                : isInProgress
                                    ? Icons.build_circle_rounded
                                    : Icons.warning_rounded,
                            color: statusColor,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    t['user_name'] ?? 'Pelanggan',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A)),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: statusBg,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      statusLabel,
                                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: statusColor),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${t['username'] ?? '-'} · IP: ${t['ip_router'] ?? '-'} · ${t['package_name'] ?? 'Paket Fiber'}',
                                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Kategori & waktu
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            formatTicketCategory(t['category']),
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Lapor: ${t['created_at'] ?? '-'}',
                          style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Keluhan text
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Text(
                        '"${t['description'] ?? ''}"',
                        style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B), height: 1.35),
                      ),
                    ),

                    // Admin reply display if already replied
                    if (hasReply) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFBFDBFE)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.support_agent_rounded, size: 16, color: Color(0xFF2563EB)),
                                SizedBox(width: 6),
                                Text(
                                  'Balasan Terakhir Admin:',
                                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFF1D4ED8)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              t['admin_reply'].toString(),
                              style: const TextStyle(fontSize: 12.5, color: Color(0xFF1E3A8A), height: 1.35),
                            ),
                            if (t['replied_at'] != null) ...[
                              const SizedBox(height: 3),
                              Text(
                                'Waktu kirim: ${t['replied_at']}',
                                style: const TextStyle(fontSize: 10.5, color: Color(0xFF3B82F6)),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 14),

                    // Actions Bar
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Delete Button
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFDC2626), size: 19),
                          tooltip: 'Hapus Laporan',
                          onPressed: () => _confirmDeleteTicket(t),
                        ),
                        const SizedBox(width: 6),

                        // Quick Resolve if not resolved
                        if (!isResolved) ...[
                          OutlinedButton.icon(
                            onPressed: () => _quickResolveTicket(t),
                            icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
                            label: const Text('Tandai Selesai', style: TextStyle(fontSize: 12)),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF16A34A),
                              side: const BorderSide(color: Color(0xFF86EFAC)),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],

                        // Balas / Tanggapi Button
                        ElevatedButton.icon(
                          onPressed: () => _openReplyTicketModal(t),
                          icon: const Icon(Icons.reply_rounded, size: 16),
                          label: Text(hasReply ? 'Ubah Balasan' : 'Balas Kendala', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2563EB),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            elevation: 0,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  // --- MODAL BALAS TIKET KENDALA OLEH ADMIN ---
  void _openReplyTicketModal(Map<String, dynamic> ticket) {
    final replyController = TextEditingController(text: ticket['admin_reply']?.toString() ?? '');
    // Tanggapan admin pertama kali otomatis berstatus 'in_progress' (Sedang Diproses) kecuali sudah selesai
    String selectedStatus = ticket['status'] ?? 'in_progress';
    if (selectedStatus == 'open') selectedStatus = 'in_progress';
    bool sending = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.fromLTRB(22, 16, 22, MediaQuery.of(ctx).viewInsets.bottom + 22),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(color: const Color(0xFFCBD5E1), borderRadius: BorderRadius.circular(4)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.reply_rounded, color: Color(0xFF2563EB), size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Balas Laporan Kendala', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.5, color: Color(0xFF0F172A))),
                            Text('Kirim keterangan penanganan ke aplikasi ${ticket['user_name'] ?? 'pelanggan'}',
                                style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Ringkasan Keluhan Pelanggan
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              ticket['user_name'] ?? 'Pelanggan',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: Color(0xFF0F172A)),
                            ),
                            Text(
                              ticket['username'] ?? '',
                              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Kategori: ${formatTicketCategory(ticket['category'])}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF2563EB)),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '"${ticket['description'] ?? ''}"',
                          style: const TextStyle(fontSize: 12.5, fontStyle: FontStyle.italic, color: Color(0xFF334155)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Update Status Dropdown
                  DropdownButtonFormField<String>(
                    value: selectedStatus,
                    decoration: InputDecoration(
                      labelText: 'Status Penanganan Tiket',
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'in_progress', child: Text('⚙ Sedang Diproses Teknisi (Menuju Lokasi / Perbaikan)')),
                      DropdownMenuItem(value: 'resolved', child: Text('✓ Selesai Ditangani (Layanan Normal Kembali)')),
                      DropdownMenuItem(value: 'open', child: Text('⏳ Masih Menunggu Penanganan')),
                    ],
                    onChanged: (val) {
                      if (val != null) setModalState(() => selectedStatus = val);
                    },
                  ),
                  const SizedBox(height: 14),

                  // Quick reply templates
                  const Text('Template Keterangan Cepat:', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _buildReplyChip(
                        'Teknisi sedang menuju lokasi',
                        replyController,
                        setModalState,
                        targetStatus: 'in_progress',
                        onStatusChange: (s) => selectedStatus = s,
                      ),
                      _buildReplyChip(
                        'Perbaikan massal, estimasi 1 jam',
                        replyController,
                        setModalState,
                        targetStatus: 'in_progress',
                        onStatusChange: (s) => selectedStatus = s,
                      ),
                      _buildReplyChip(
                        'Kabel ODP sudah disambung & normal',
                        replyController,
                        setModalState,
                        targetStatus: 'resolved',
                        onStatusChange: (s) => selectedStatus = s,
                      ),
                      _buildReplyChip(
                        'Sistem direfresh, mohon restart modem',
                        replyController,
                        setModalState,
                        targetStatus: 'resolved',
                        onStatusChange: (s) => selectedStatus = s,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Reply text field
                  TextField(
                    controller: replyController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: 'Keterangan Balasan Admin ke Pelanggan *',
                      hintText: 'Tuliskan pesan penjelasan atau tindakan yang telah diambil...',
                      hintStyle: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                    ),
                  ),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Batal'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: sending
                              ? null
                              : () async {
                                  final replyText = replyController.text.trim();
                                  if (replyText.isEmpty) {
                                    AppToast.warning(context, 'Keterangan balasan admin wajib diisi.');
                                    return;
                                  }
                                  setModalState(() => sending = true);
                                  final res = await ApiService.replyTicket(
                                    ticketId: ticket['id'],
                                    adminReply: replyText,
                                    status: selectedStatus,
                                  );
                                  setModalState(() => sending = false);
                                  if (mounted) {
                                    if (ctx.mounted) Navigator.pop(ctx);
                                    if (res['ok'] == true) {
                                      AppToast.success(context, 'Balasan berhasil dikirim ke pelanggan.', title: 'Balasan Terkirim');
                                      _loadDashboard();
                                    } else {
                                      AppToast.error(context, res['error'] ?? 'Gagal mengirim balasan.');
                                    }
                                  }
                                },
                          icon: sending
                              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Icon(Icons.send_rounded, size: 18),
                          label: Text(sending ? 'Mengirim...' : 'Kirim Balasan ke Pelanggan', style: const TextStyle(fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2563EB),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReplyChip(
    String text,
    TextEditingController controller,
    StateSetter setModalState, {
    String? targetStatus,
    void Function(String)? onStatusChange,
  }) {
    final isInProgress = targetStatus == 'in_progress';
    final isResolved = targetStatus == 'resolved';
    return InkWell(
      onTap: () {
        setModalState(() {
          controller.text = text;
          if (targetStatus != null && onStatusChange != null) {
            onStatusChange(targetStatus);
          }
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isInProgress
              ? const Color(0xFFEFF6FF)
              : isResolved
                  ? const Color(0xFFF0FDF4)
                  : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isInProgress
                ? const Color(0xFFBFDBFE)
                : isResolved
                    ? const Color(0xFFBBF7D0)
                    : const Color(0xFFCBD5E1),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isInProgress
                  ? Icons.engineering_rounded
                  : isResolved
                      ? Icons.check_circle_outline_rounded
                      : Icons.add_rounded,
              size: 13,
              color: isInProgress
                  ? const Color(0xFF1D4ED8)
                  : isResolved
                      ? const Color(0xFF15803D)
                      : const Color(0xFF475569),
            ),
            const SizedBox(width: 4),
            Text(
              text,
              style: TextStyle(
                fontSize: 11,
                color: isInProgress
                    ? const Color(0xFF1D4ED8)
                    : isResolved
                        ? const Color(0xFF15803D)
                        : const Color(0xFF334155),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _quickResolveTicket(Map<String, dynamic> ticket) async {
    final res = await ApiService.updateTicketStatus(
      ticketId: ticket['id'],
      status: 'resolved',
      adminReply: ticket['admin_reply'] ?? 'Kendala telah diselesaikan oleh teknisi.',
    );
    if (mounted) {
      if (res['ok'] == true) {
        AppToast.success(context, 'Laporan ditandai selesai.', title: 'Tiket Selesai');
        _loadDashboard();
      } else {
        AppToast.error(context, res['error'] ?? 'Gagal memperbarui status.');
      }
    }
  }

  void _confirmDeleteTicket(Map<String, dynamic> ticket) async {
    final confirm = await AppDialog.showConfirm(
      context: context,
      title: 'Hapus Laporan Kendala?',
      message: 'Apakah Anda yakin ingin menghapus laporan dari "${ticket['user_name'] ?? 'pelanggan'}"?',
      confirmLabel: 'Ya, Hapus',
      cancelLabel: 'Batal',
      isDanger: true,
      icon: Icons.delete_outline_rounded,
    );
    if (confirm == true) {
      final res = await ApiService.deleteTicket(ticket['id']);
      if (mounted) {
        if (res['ok'] == true) {
          AppToast.success(context, 'Laporan gangguan berhasil dihapus.');
          _loadDashboard();
        } else {
          AppToast.error(context, res['error'] ?? 'Gagal menghapus laporan.');
        }
      }
    }
  }

  // ==========================================
  // MAIN BODY RENDERER
  // ==========================================
  Widget _buildMainContent(Map<String, dynamic> stats, List<dynamic> customers, List<dynamic> expenses, List<dynamic> invoices, List<dynamic> tickets) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // If active index is 0: Executive Overview
            if (_activeNavIndex == 0) ...[
              _buildExecutiveFinancialCards(stats, expenses),
              const SizedBox(height: 18),
              _buildExecutiveMetricCards(stats),
              const SizedBox(height: 28),
              _buildCustomerSection(customers),
              const SizedBox(height: 28),
              _buildInvoiceSection(invoices, customers),
              const SizedBox(height: 28),
              _buildExpenseSection(expenses),
              const SizedBox(height: 28),
              _buildTicketSection(tickets),
            ] else if (_activeNavIndex == 1) ...[
              _buildCustomerSection(customers),
            ] else if (_activeNavIndex == 2) ...[
              _buildInvoiceSection(invoices, customers),
            ] else if (_activeNavIndex == 3) ...[
              _buildExpenseSection(expenses),
            ] else if (_activeNavIndex == 4) ...[
              _buildTicketSection(tickets),
            ],
          ],
        ),
      ),
    );
  }

  String _getPageTitle() {
    switch (_activeNavIndex) {
      case 0:
        return 'Ringkasan & Finansial';
      case 1:
        return 'Kelola Pelanggan';
      case 2:
        return 'Kelola Tagihan & Invoice';
      case 3:
        return 'Pengeluaran Operasional';
      case 4:
        return 'Laporan Gangguan (Tiket)';
      default:
        return 'Portal Admin';
    }
  }

  @override
  Widget build(BuildContext context) {
    final stats = _dashboardData?['stats'] ?? {};
    final customers = (_dashboardData?['customers'] as List<dynamic>?) ?? [];
    final expenses = (_dashboardData?['expenses'] as List<dynamic>?) ?? [];
    final invoices = (_dashboardData?['invoices'] as List<dynamic>?) ?? [];
    final tickets = (_dashboardData?['tickets'] as List<dynamic>?) ?? [];

    return Scaffold(
      drawer: _buildSidebar(context),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu_rounded, color: Color(0xFF0F172A), size: 24),
            tooltip: 'Menu Sidebar',
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        title: Row(
          children: [
            Text(
              _getPageTitle(),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Color(0xFF0F172A)),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: const Text('Admin Panel', style: TextStyle(fontSize: 11, color: Color(0xFF2563EB), fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF0F172A)),
            tooltip: 'Segarkan Data',
            onPressed: _loadDashboard,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDashboard,
              child: _buildMainContent(stats, customers, expenses, invoices, tickets),
            ),
    );
  }
}
