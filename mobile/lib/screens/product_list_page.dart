import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../api_config.dart'; 
import 'donation_form_page.dart';

// Helper Token
Future<String?> _getToken() async =>
    (await SharedPreferences.getInstance()).getString('token');

// ── Models ─────────────────────────────────────────────────────────────────
class DonationProduct {
  const DonationProduct({this.productId, required this.categoryId, required this.weightKg});
  final int? productId;
  final int categoryId;
  final int weightKg;

  factory DonationProduct.fromJson(Map<String, dynamic> j) => DonationProduct(
        productId: j['product_id'],
        categoryId: j['category_id'],
        weightKg: int.tryParse(j['weight_kg'].toString()) ?? 0,
      );
}

class Donation {
  const Donation({required this.donationId, required this.machineId, required this.totalCredit, required this.createdAt, required this.products});
  final int donationId, machineId, totalCredit;
  final String createdAt;
  final List<DonationProduct> products;

  factory Donation.fromJson(Map<String, dynamic> j) => Donation(
        donationId: j['donation_id'],
        machineId: j['machine_id'],
        totalCredit: j['total_credit'] ?? 0,
        createdAt: j['createdAt'] ?? '',
        products: (j['products'] as List? ?? []).map((e) => DonationProduct.fromJson(e)).toList(),
      );
}

class Machine {
  const Machine({required this.machineId, required this.name, required this.city, required this.isActive});
  final int machineId;
  final String name, city;
  final bool isActive;

  factory Machine.fromJson(Map<String, dynamic> j) => Machine(
        machineId: j['machine_id'],
        name: j['name'] ?? '',
        city: j['city'] ?? '',
        isActive: j['is_active'] == null ? true : (j['is_active'] == true || j['is_active'] == 1),
      );
}

class ProductCategory {
  const ProductCategory({required this.categoryId, required this.categoryName, required this.creditPerKg});
  final int categoryId, creditPerKg;
  final String categoryName;

  factory ProductCategory.fromJson(Map<String, dynamic> j) => ProductCategory(
        categoryId: j['category_id'],
        categoryName: j['category_name'],
        creditPerKg: j['credit_per_kg'] ?? 0,
      );
}

// ── Main Widget ────────────────────────────────────────────────────────────
class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> with SingleTickerProviderStateMixin {
  List<Donation> _donations = [];
  List<ProductCategory> _categories = [];
  List<Machine> _machines = [];
  bool _loading = true;
  String? _error;
  late final AnimationController _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
  late final Animation<double> _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);

  @override
  void initState() {
    super.initState();
    _fetchDonations();
    _fetchCategories();
    _fetchMachines();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchDonations() async {
    setState(() { _loading = true; _error = null; });
    try {
      final token = await _getToken();
      final res = await http.get(
        Uri.parse('$apiStoreBaseUrl/donations'),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      );
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        setState(() => _donations = data.map((e) => Donation.fromJson(e)).toList());
        _animCtrl.forward(from: 0);
      } else {
        setState(() => _error = 'Gagal memuat riwayat setoran.');
      }
    } catch (_) {
      setState(() => _error = 'Tidak dapat terhubung ke server.');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _fetchCategories() async {
    try {
      final token = await _getToken();
      final res = await http.get(
        Uri.parse('$apiStoreBaseUrl/categories'),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      );
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        setState(() => _categories = data.map((e) => ProductCategory.fromJson(e)).toList());
      }
    } catch (_) {}
  }

  Future<void> _fetchMachines() async {
    try {
      final res = await http.get(Uri.parse('$apiStoreBaseUrl/machines'), headers: {'Content-Type': 'application/json'});
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        setState(() => _machines = data.map((e) => Machine.fromJson(e)).toList());
      }
    } catch (_) {}
  }

  void _openForm() async {
    final result = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const DonationFormPage(autoScan: true)));
    if (result == true) _fetchDonations();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: colorScheme.primary.withOpacity(0.15)),
              ),
              child: Icon(Icons.arrow_back_ios_new_rounded, color: colorScheme.primary, size: 16),
            ),
          ),
        ),
        titleSpacing: 8,
        title: Text('Riwayat Setoran', style: TextStyle(color: colorScheme.primary, fontSize: 17, fontWeight: FontWeight.w700)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: _fetchDonations,
              child: Container(
                width: 38, height: 38,
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: colorScheme.primary.withOpacity(0.15)),
                ),
                child: Icon(Icons.refresh_rounded, color: colorScheme.primary, size: 18),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: colorScheme.primary.withOpacity(0.1)),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        backgroundColor: colorScheme.primary,
        elevation: 3,
        icon: const Icon(Icons.qr_code_scanner_rounded, color: Colors.white),
        label: const Text('Scan Mesin', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
      body: _buildBody(colorScheme),
    );
  }

  Widget _buildBody(ColorScheme colorScheme) {
    if (_loading) return Center(child: CircularProgressIndicator(color: colorScheme.primary, strokeWidth: 2.5));

    if (_error != null) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.wifi_off_rounded, color: Colors.grey[400], size: 48),
          const SizedBox(height: 12),
          Text(_error!, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _fetchDonations,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colorScheme.primary.withOpacity(0.2)),
              ),
              child: Text('Coba Lagi', style: TextStyle(color: colorScheme.primary, fontWeight: FontWeight.w600)),
            ),
          ),
        ]),
      );
    }

    if (_donations.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 72, height: 72,
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: colorScheme.primary.withOpacity(0.1)),
            ),
            child: Icon(Icons.delete_sweep_rounded, color: colorScheme.primary.withOpacity(0.5), size: 32),
          ),
          const SizedBox(height: 16),
          Text('Belum ada setoran', style: TextStyle(color: colorScheme.primary, fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text('Mulai scan QR di mesin untuk menukar sampah Anda.', style: TextStyle(color: Colors.grey[500], fontSize: 13)),
        ]),
      );
    }

    return FadeTransition(
      opacity: _fadeAnim,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _donations.length,
        itemBuilder: (context, index) {
          final donation = _donations[index];
          final machineName = _machines
              .firstWhere((m) => m.machineId == donation.machineId,
                  orElse: () => const Machine(machineId: 0, name: 'Mesin Tidak Diketahui', city: '', isActive: false))
              .name;

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colorScheme.primary.withOpacity(0.1)),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))
              ]
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(machineName, style: TextStyle(color: colorScheme.primary, fontSize: 15, fontWeight: FontWeight.w700)),
                  Text('+Rp ${donation.totalCredit}', style: const TextStyle(color: Colors.green, fontSize: 15, fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 12),
              Divider(color: colorScheme.primary.withOpacity(0.05), height: 1),
              const SizedBox(height: 12),
              ...donation.products.map((item) {
                final categoryName = _categories
                    .firstWhere((c) => c.categoryId == item.categoryId,
                        orElse: () => const ProductCategory(categoryId: 0, categoryName: 'Kategori Tidak Diketahui', creditPerKg: 0))
                    .categoryName;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(children: [
                    Icon(Icons.eco_rounded, color: colorScheme.secondary, size: 16),
                    const SizedBox(width: 8),
                    Expanded(child: Text(categoryName, style: TextStyle(color: Colors.grey[700], fontSize: 13, fontWeight: FontWeight.w500))),
                    Text('${item.weightKg} kg', style: TextStyle(color: colorScheme.primary, fontSize: 13, fontWeight: FontWeight.w600)),
                  ]),
                );
              }),
            ]),
          );
        },
      ),
    );
  }
}