import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../api_config.dart';
import '../models/dashboard_summary_model.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  DashboardSummaryModel? _summary;
  bool _isLoading = true;
  List<dynamic> recentDonations = [];
  bool isLoadingDonations = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      isLoadingDonations = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      final results = await Future.wait([
        http.get(
          Uri.parse('$apiStoreBaseUrl/users/summary'),
          headers: {'Authorization': 'Bearer $token'},
        ),
        http.get(
          Uri.parse('$apiStoreBaseUrl/donations/recent'),
          headers: {'Authorization': 'Bearer $token'},
        ),
      ]);

      final summaryRes = results[0];
      final donationRes = results[1];

      if (summaryRes.statusCode == 200) {
        final body = jsonDecode(summaryRes.body);
        if (mounted) {
          setState(
            () => _summary = DashboardSummaryModel.fromJson(body['data']),
          );
        }
      }

      if (donationRes.statusCode == 200) {
        final body = jsonDecode(donationRes.body);
        if (mounted) {
          setState(() => recentDonations = body['data'] ?? []);
        }
      }
    } catch (e) {
      debugPrint('Error memuat data dashboard: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          isLoadingDonations = false;
        });
      }
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('username');
    if (mounted) Navigator.pushReplacementNamed(context, '/');
  }

  String get _initials {
    if (_summary == null || _summary!.username.isEmpty) return 'U';
    return _summary!.username[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final displayName = _summary?.username ?? 'Pengguna (Default)';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [colorScheme.primary, colorScheme.secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  _isLoading ? '...' : _initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Selamat datang,',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  displayName,
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    height: 1,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: _logout,
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: colorScheme.primary.withOpacity(0.15),
                    width: 1,
                  ),
                ),
                child: Icon(
                  Icons.logout_rounded,
                  color: colorScheme.primary,
                  size: 18,
                ),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: colorScheme.primary.withOpacity(0.1),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadDashboardData,
        color: colorScheme.primary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. STATISTIK UTAMA (TOTAL SETOR & SALDO E-WALLET)
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        context,
                        title: 'Total Setor',
                        value: _isLoading || _summary == null
                            ? '...'
                            : '${_summary!.totalWeight.toStringAsFixed(1)} Kg',
                        icon: Icons.delete_sweep_rounded,
                        iconColor: colorScheme.secondary,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildStatCard(
                        context,
                        title: 'Saldo E-Wallet',
                        value: _isLoading || _summary == null
                            ? '...'
                            : 'Rp ${_summary!.totalBalance}',
                        icon: Icons.account_balance_wallet_rounded,
                        iconColor: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                Text(
                  'Aksi Cepat',
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),

                // TOMBOL AKSI SCANNINNG DAN LOKASI MESIN
                _buildFeatureButton(
                  title: 'Setoran Saya',
                  subtitle: 'Sampah yang sudah Anda setor ke mesin',
                  icon: Icons.inventory_2_rounded,
                  gradientColors: [
                    colorScheme.primary,
                    const Color(0xFF4FB3F6),
                  ],
                  onTap: () => Navigator.pushNamed(context, '/products'),
                ),
                const SizedBox(height: 16),
                _buildFeatureButton(
                  title: 'Cari Mesin Sampah',
                  subtitle: 'Temukan lokasi drop-box terdekat dari Anda',
                  icon: Icons.map_rounded,
                  gradientColors: const [Color(0xFFFF8A65), Color(0xFFFFB74D)],
                  onTap: () => Navigator.pushNamed(context, '/find-machine'),
                ),
                const SizedBox(height: 32),
                // AKTIVITAS SETORAN TERAKHIR
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Aktivitas Terakhir',
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    GestureDetector(
                      onTap: () =>
                          Navigator.pushNamed(context, '/products'),
                      child: Text(
                        'Lihat Semua',
                        style: TextStyle(
                          color: colorScheme.secondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                recentDonations.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: Text(
                            'Belum ada aktivitas setoran.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap:
                            true, // PENTING: Supaya tidak error di dalam Column/SingleChildScrollView
                        physics:
                            const NeverScrollableScrollPhysics(), // Mempercayakan scroll pada parent widget
                        itemCount: recentDonations.length,
                        itemBuilder: (context, index) {
                          final donation = recentDonations[index];

                          // Format tanggal sederhana atau gunakan package intl jika diperlukan
                          final dateStr = donation['createdAt'] ?? '-';

                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            elevation: 0,
                            color: colorScheme.surfaceVariant.withOpacity(0.3),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: colorScheme.primaryContainer,
                                child: Icon(
                                  Icons
                                      .eco, // Ikon ramah lingkungan/setoran sampah
                                  color: colorScheme.onPrimaryContainer,
                                ),
                              ),
                              title: Text(
                                'Setor Sampah #${donation['donation_id']}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              subtitle: Text(
                                dateStr.toString().substring(
                                  0,
                                  10,
                                ), // Mengambil YYYY-MM-DD saja
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing: Text(
                                '+ Rp ${donation['total_credit']}',
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── WIDGET PEMBANTU UTK MEMBUAT STAT CARD
  Widget _buildStatCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
  }) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: theme.colorScheme.primary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // ── WIDGET PEMBANTU UTK LIST AKTIVITAS TERAKHIR
  Widget _buildRecentTrackingItem(
    BuildContext context, {
    required String title,
    required String amount,
    required String date,
    required bool isEarning,
    required IconData icon,
  }) {
    final theme = Theme.of(context);
    final displayColor = isEarning ? Colors.green[600]! : Colors.red[600]!;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: displayColor.withOpacity(0.1),
            radius: 20,
            child: Icon(icon, color: displayColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  date,
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              color: displayColor,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // ── WIDGET TOMBOL FEATURE UTAMA (AKSI CEPAT)
  Widget _buildFeatureButton({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> gradientColors,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          height: 88,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              colors: gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: gradientColors.first.withOpacity(0.25),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withOpacity(0.25)),
                  ),
                  child: Icon(icon, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Color(0xFFF6F8FF),
                          fontSize: 12,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
