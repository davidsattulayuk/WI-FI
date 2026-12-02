<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>WIFI.net - CodeIgniter 4 Backend & Database API</title>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary: #2563eb;
            --primary-dark: #1d4ed8;
            --primary-light: #eff6ff;
            --success: #10b981;
            --warning: #f59e0b;
            --danger: #ef4444;
            --dark: #0f172a;
            --gray-900: #1e293b;
            --gray-700: #334155;
            --gray-500: #64748b;
            --gray-200: #e2e8f0;
            --gray-100: #f1f5f9;
            --bg: #f8fafc;
        }
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body {
            font-family: 'Plus Jakarta Sans', -apple-system, BlinkMacSystemFont, sans-serif;
            background: var(--bg);
            color: var(--dark);
            line-height: 1.6;
            padding: 2rem 1rem;
        }
        .container {
            max-width: 1100px;
            margin: 0 auto;
        }
        .header {
            background: linear-gradient(135deg, #1e3a8a 0%, #2563eb 60%, #38bdf8 100%);
            color: white;
            padding: 2.5rem 2rem;
            border-radius: 20px;
            box-shadow: 0 10px 25px -5px rgba(37, 99, 235, 0.25);
            margin-bottom: 2rem;
        }
        .header h1 {
            font-size: 2rem;
            font-weight: 800;
            display: flex;
            align-items: center;
            gap: 12px;
        }
        .header p {
            margin-top: 8px;
            opacity: 0.9;
            font-size: 1.05rem;
            max-width: 700px;
        }
        .badges {
            display: flex;
            gap: 10px;
            margin-top: 1.2rem;
            flex-wrap: wrap;
        }
        .badge {
            background: rgba(255,255,255,0.2);
            backdrop-filter: blur(8px);
            padding: 6px 14px;
            border-radius: 999px;
            font-size: 0.85rem;
            font-weight: 600;
            display: inline-flex;
            align-items: center;
            gap: 6px;
        }
        .status-dot {
            width: 8px;
            height: 8px;
            border-radius: 50%;
            background: #4ade80;
            display: inline-block;
        }
        .card {
            background: white;
            border: 1px solid var(--gray-200);
            border-radius: 16px;
            padding: 1.5rem;
            margin-bottom: 1.5rem;
            box-shadow: 0 2px 8px rgba(0,0,0,0.04);
        }
        .card h2 {
            font-size: 1.25rem;
            margin-bottom: 1rem;
            color: var(--gray-900);
            display: flex;
            align-items: center;
            gap: 8px;
        }
        .grid-2 {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 1.25rem;
        }
        .info-box {
            background: var(--gray-100);
            padding: 1rem 1.2rem;
            border-radius: 12px;
            border-left: 4px solid var(--primary);
        }
        .info-box strong { display: block; color: var(--gray-900); margin-bottom: 4px; }
        .info-box span { font-size: 0.9rem; color: var(--gray-500); }
        .endpoints-table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 0.5rem;
        }
        .endpoints-table th, .endpoints-table td {
            padding: 12px 14px;
            text-align: left;
            border-bottom: 1px solid var(--gray-200);
        }
        .endpoints-table th {
            background: var(--gray-100);
            color: var(--gray-700);
            font-size: 0.85rem;
            text-transform: uppercase;
            font-weight: 700;
        }
        .method {
            display: inline-block;
            padding: 4px 8px;
            border-radius: 6px;
            font-size: 0.75rem;
            font-weight: 800;
            font-family: 'JetBrains Mono', monospace;
        }
        .method.get { background: #dcfce7; color: #15803d; }
        .method.post { background: #dbeafe; color: #1d4ed8; }
        .endpoint-url {
            font-family: 'JetBrains Mono', monospace;
            font-size: 0.9rem;
            font-weight: 600;
            color: var(--gray-900);
        }
        .btn-test {
            background: var(--primary);
            color: white;
            border: none;
            padding: 6px 14px;
            border-radius: 8px;
            font-weight: 600;
            font-size: 0.85rem;
            cursor: pointer;
            transition: all 0.2s;
        }
        .btn-test:hover { background: var(--primary-dark); }
        pre.response-box {
            background: #0f172a;
            color: #38bdf8;
            font-family: 'JetBrains Mono', monospace;
            font-size: 0.85rem;
            padding: 1.25rem;
            border-radius: 12px;
            overflow-x: auto;
            max-height: 380px;
            margin-top: 1rem;
            display: none;
        }
        .credentials-table {
            width: 100%;
            border-collapse: collapse;
        }
        .credentials-table td {
            padding: 10px;
            border-bottom: 1px solid var(--gray-200);
            font-size: 0.9rem;
        }
        .credentials-table code {
            background: var(--gray-100);
            padding: 3px 6px;
            border-radius: 4px;
            font-family: 'JetBrains Mono', monospace;
            font-size: 0.85rem;
            color: #d946ef;
        }
    </style>
</head>
<body>
    <div class="container">
        <header class="header">
            <h1><span>📶</span> WIFI.net — Backend API & Database Service</h1>
            <p>Backend CodeIgniter 4 dan MySQL Database terintegrasi untuk Tugas Akhir Mobile Programming (Aplikasi WIFI.net).</p>
            <div class="badges">
                <span class="badge"><span class="status-dot"></span> CI4 v4.5.8 Aktif</span>
                <span class="badge"><span class="status-dot"></span> XAMPP Apache Port 80</span>
                <span class="badge"><span class="status-dot"></span> MySQL `db_wifi_net` Connected</span>
                <span class="badge">🌐 CORS Enabled</span>
            </div>
        </header>

        <div class="grid-2">
            <div class="card">
                <h2>🔑 Akun Uji Coba (Demo Credentials)</h2>
                <table class="credentials-table">
                    <tr>
                        <td><strong>Admin</strong></td>
                        <td>Username: <code>admin</code></td>
                        <td>Password: <code>admin123</code></td>
                    </tr>
                    <tr>
                        <td><strong>Pelanggan 1</strong></td>
                        <td>Nama: <code>Siti Aminah</code> / <code>081234567806</code></td>
                        <td>Password: <code>wifi123</code></td>
                    </tr>
                    <tr>
                        <td><strong>Pelanggan 2</strong></td>
                        <td>Nama: <code>Rudi Hartono</code> / <code>081234567805</code></td>
                        <td>Password: <code>wifi123</code></td>
                    </tr>
                    <tr>
                        <td><strong>Pelanggan 3</strong></td>
                        <td>Nama: <code>Dedi Irawan</code> / <code>WIFI-18028</code></td>
                        <td>Password: <code>wifi123</code></td>
                    </tr>
                </table>
            </div>

            <div class="card">
                <h2>⚙️ Konfigurasi Lingkungan</h2>
                <div class="info-box" style="margin-bottom: 10px;">
                    <strong>Base API URL</strong>
                    <span><code><?= base_url('api') ?></code></span>
                </div>
                <div class="info-box">
                    <strong>Koneksi Database XAMPP</strong>
                    <span>MySQL: <code>127.0.0.1:3306</code> | DB: <code>db_wifi_net</code></span>
                </div>
            </div>
        </div>

        <div class="card">
            <h2>🚀 Pengujian Endpoint API Interaktif</h2>
            <p style="color: var(--gray-500); margin-bottom: 1rem; font-size: 0.95rem;">
                Klik tombol <strong>Uji Endpoint</strong> untuk melakukan request langsung ke database MySQL XAMPP dan melihat hasil JSON responsenya.
            </p>

            <table class="endpoints-table">
                <thead>
                    <tr>
                        <th>Method</th>
                        <th>Endpoint</th>
                        <th>Keterangan</th>
                        <th>Aksi</th>
                    </tr>
                </thead>
                <tbody>
                    <tr>
                        <td><span class="method get">GET</span></td>
                        <td><span class="endpoint-url">/api/customer/payment-methods</span></td>
                        <td>Daftar metode pembayaran (QRIS, VA Bank)</td>
                        <td><button class="btn-test" onclick="testApi('GET', '/api/customer/payment-methods')">Uji Endpoint</button></td>
                    </tr>
                    <tr>
                        <td><span class="method post">POST</span></td>
                        <td><span class="endpoint-url">/api/auth/login</span></td>
                        <td>Login pelanggan (Siti Aminah)</td>
                        <td><button class="btn-test" onclick="testApi('POST', '/api/auth/login', {username: 'Siti Aminah', password: 'wifi123'})">Uji Endpoint</button></td>
                    </tr>
                    <tr>
                        <td><span class="method post">POST</span></td>
                        <td><span class="endpoint-url">/api/auth/login</span></td>
                        <td>Login portal admin</td>
                        <td><button class="btn-test" onclick="testApi('POST', '/api/auth/login', {username: 'admin', password: 'admin123'})">Uji Endpoint</button></td>
                    </tr>
                    <tr>
                        <td><span class="method get">GET</span></td>
                        <td><span class="endpoint-url">/api/admin/dashboard</span></td>
                        <td>Ringkasan bisnis, statistik, dan keuangan</td>
                        <td><button class="btn-test" onclick="testApi('GET', '/api/admin/dashboard')">Uji Endpoint</button></td>
                    </tr>
                    <tr>
                        <td><span class="method get">GET</span></td>
                        <td><span class="endpoint-url">/api/admin/customers</span></td>
                        <td>Daftar seluruh pelanggan dan paket</td>
                        <td><button class="btn-test" onclick="testApi('GET', '/api/admin/customers')">Uji Endpoint</button></td>
                    </tr>
                    <tr>
                        <td><span class="method get">GET</span></td>
                        <td><span class="endpoint-url">/api/customer/billing?user_id=customer-siti</span></td>
                        <td>Riwayat tagihan 3 bulan pelanggan</td>
                        <td><button class="btn-test" onclick="testApi('GET', '/api/customer/billing?user_id=customer-siti')">Uji Endpoint</button></td>
                    </tr>
                    <tr>
                        <td><span class="method post">POST</span></td>
                        <td><span class="endpoint-url">/api/customer/pay</span></td>
                        <td>Simulasi pelunasan tagihan pelanggan</td>
                        <td><button class="btn-test" onclick="testApi('POST', '/api/customer/pay', {method: 'QRIS', period: 'Oktober 2026'}, {'X-User-Id': 'customer-siti'})">Uji Endpoint</button></td>
                    </tr>
                    <tr>
                        <td><span class="method get">GET</span></td>
                        <td><span class="endpoint-url">/api/admin/expenses</span></td>
                        <td>Riwayat pengeluaran operasional jaringan</td>
                        <td><button class="btn-test" onclick="testApi('GET', '/api/admin/expenses')">Uji Endpoint</button></td>
                    </tr>
                    <tr>
                        <td><span class="method post">POST</span></td>
                        <td><span class="endpoint-url">/api/tickets</span></td>
                        <td>Kirim laporan gangguan teknis</td>
                        <td><button class="btn-test" onclick="testApi('POST', '/api/tickets', {category: 'los-merah', description: 'Lampu LOS merah berkedip sejak pagi.'})">Uji Endpoint</button></td>
                    </tr>
                </tbody>
            </table>

            <pre id="responseBox" class="response-box"></pre>
        </div>
    </div>

    <script>
        async function testApi(method, endpoint, payload = null, headers = {}) {
            const box = document.getElementById('responseBox');
            box.style.display = 'block';
            box.textContent = 'Memanggil: ' + method + ' ' + endpoint + ' ...\nSedang memuat data dari database MySQL XAMPP...';

            try {
                const fullUrl = '<?= base_url() ?>' + (endpoint.startsWith('/') ? endpoint.slice(1) : endpoint);
                const reqHeaders = {
                    'Accept': 'application/json',
                    ...headers
                };
                if (payload) {
                    reqHeaders['Content-Type'] = 'application/json';
                }

                const res = await fetch(fullUrl, {
                    method: method,
                    headers: reqHeaders,
                    body: payload ? JSON.stringify(payload) : undefined
                });

                const data = await res.json();
                box.textContent = '// HTTP ' + res.status + ' ' + res.statusText + '\n' +
                                  '// URL: ' + fullUrl + '\n\n' +
                                  JSON.stringify(data, null, 2);
            } catch (err) {
                box.textContent = 'Error: ' + err.message;
            }
        }
    </script>
</body>
</html>
