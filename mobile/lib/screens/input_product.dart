import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../api_config.dart';

// ── Model ──────────────────────────────────────────────────────────────────

class DonationProduct {
  final int? productId;
  final int categoryId;
  final int weightKg;

  const DonationProduct({
    this.productId,
    required this.categoryId,
    required this.weightKg,
  });

  factory DonationProduct.fromJson(Map<String, dynamic> json) =>
      DonationProduct(
        productId: json['product_id'],
        categoryId: json['category_id'],
        weightKg: int.tryParse(json['weight_kg'].toString()) ?? 0,
      );
}

class Donation {
  final int donationId;
  final int machineId;
  final int totalCredit;
  final String createdAt;
  final List<DonationProduct> products;

  const Donation({
    required this.donationId,
    required this.machineId,
    required this.totalCredit,
    required this.createdAt,
    required this.products,
  });

  factory Donation.fromJson(Map<String, dynamic> json) => Donation(
    donationId: json['donation_id'],
    machineId: json['machine_id'],
    totalCredit: json['total_credit'] ?? 0,
    createdAt: json['createdAt'] ?? '',
    products: (json['products'] as List? ?? [])
        .map((e) => DonationProduct.fromJson(e))
        .toList(),
  );
}

class Machine {
  final int machineId;
  final String name;
  final String city;

  const Machine({
    required this.machineId,
    required this.name,
    required this.city,
  });

  factory Machine.fromJson(Map<String, dynamic> json) => Machine(
    machineId: json['machine_id'],
    name: json['name'] ?? '',
    city: json['city'] ?? '',
  );
}

class ProductCategory {
  final int categoryId;
  final String categoryName;
  final int creditPerKg;

  const ProductCategory({
    required this.categoryId,
    required this.categoryName,
    required this.creditPerKg,
  });

  factory ProductCategory.fromJson(Map<String, dynamic> json) =>
      ProductCategory(
        categoryId: json['category_id'],
        categoryName: json['category_name'],
        creditPerKg: json['credit_per_kg'] ?? 0,
      );
}

// ── Halaman utama daftar produk ────────────────────────────────────────────

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage>
    with SingleTickerProviderStateMixin {
  List<Donation> _donations = [];
  List<ProductCategory> _categories = [];
  List<Machine> _machines = [];
  bool _loading = true;
  String? _error;
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _fetchDonations();
    _fetchCategories();
    _fetchMachines();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> _fetchDonations() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final token = await _getToken();
      final res = await http.get(
        Uri.parse('$apiStoreBaseUrl/donations'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        setState(() {
          _donations = data.map((e) => Donation.fromJson(e)).toList();
        });
        _animCtrl.forward(from: 0);
      } else {
        setState(() => _error = 'Gagal memuat donasi.');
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
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        setState(() {
          _categories = data.map((e) => ProductCategory.fromJson(e)).toList();
        });
      }
    } catch (_) {}
  }

  Future<void> _fetchMachines() async {
    try {
      final res = await http.get(
        Uri.parse('$apiStoreBaseUrl/machines'),
        headers: {'Content-Type': 'application/json'},
      );
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        setState(() {
          _machines = data.map((e) => Machine.fromJson(e)).toList();
        });
      }
    } catch (_) {}
  }

  void _openForm() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const DonationFormPage()),
    );
    if (result == true) _fetchDonations();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1C1F2E),
        elevation: 0,
        surfaceTintColor: Colors.transparent,

        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2D3E),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF3A3D4E), width: 1),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
          ),
        ),

        titleSpacing: 8,
        title: const Text(
          'Donasi Saya',
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),

        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: _fetchDonations,
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2D3E),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF3A3D4E), width: 1),
                ),
                child: const Icon(
                  Icons.refresh_rounded,
                  color: Color(0xFF8A8FA8),
                  size: 18,
                ),
              ),
            ),
          ),
        ],

        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFF2A2D3E)),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        backgroundColor: const Color(0xFF6C63FF),
        elevation: 0,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Buat Donasi',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF6C63FF),
          strokeWidth: 2.5,
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.wifi_off_rounded,
              color: Color(0xFF8A8FA8),
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              _error!,
              style: const TextStyle(color: Color(0xFF8A8FA8), fontSize: 14),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: _fetchDonations,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF1C1F2E),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF2A2D3E)),
                ),
                child: const Text(
                  'Coba Lagi',
                  style: TextStyle(
                    color: Color(0xFF6C63FF),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_donations.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFF1C1F2E),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF2A2D3E)),
              ),
              child: const Icon(
                Icons.inventory_2_outlined,
                color: Color(0xFF8A8FA8),
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum ada donasi',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Buat donasi pertama Anda dengan beberapa produk',
              style: TextStyle(color: Color(0xFF8A8FA8), fontSize: 13),
            ),
          ],
        ),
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
              .firstWhere(
                (machine) => machine.machineId == donation.machineId,
                orElse: () => const Machine(
                  machineId: 0,
                  name: 'Mesin Tidak Diketahui',
                  city: '',
                ),
              )
              .name;

          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1C1F2E),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF2A2D3E)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        machineName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),
                Text(
                  '${donation.totalCredit} kredit',
                  style: const TextStyle(
                    color: Color(0xFF8A8FA8),
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 12),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: donation.products.map((item) {
                    final categoryName = _categories
                        .firstWhere(
                          (cat) => cat.categoryId == item.categoryId,
                          orElse: () => const ProductCategory(
                            categoryId: 0,
                            categoryName: 'Kategori Tidak Diketahui',
                            creditPerKg: 0,
                          ),
                        )
                        .categoryName;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.recycling_rounded,
                            color: Color(0xFF8A8FA8),
                            size: 14,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              categoryName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          Text(
                            '${item.weightKg} kg',
                            style: const TextStyle(
                              color: Color(0xFF8A8FA8),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ── Form Tambah / Edit produk ──────────────────────────────────────────────

class _DonationItem {
  _DonationItem({this.categoryId}) : weightCtrl = TextEditingController();

  int? categoryId;
  final TextEditingController weightCtrl;

  void dispose() {
    weightCtrl.dispose();
  }
}

class DonationFormPage extends StatefulWidget {
  const DonationFormPage({super.key});

  @override
  State<DonationFormPage> createState() => _DonationFormPageState();
}

class _DonationFormPageState extends State<DonationFormPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final List<_DonationItem> _items = [_DonationItem()];

  List<ProductCategory> _categories = [];
  List<Machine> _machines = [];
  int? _selectedMachineId;
  bool _loading = false;
  bool _loadingOptions = true;
  String? _error;

  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));

    _fetchOptions();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> _fetchOptions() async {
    await Future.wait([_fetchCategories(), _fetchMachines()]);
    setState(() => _loadingOptions = false);
    _animCtrl.forward();
  }

  Future<void> _fetchCategories() async {
    try {
      final token = await _getToken();
      final res = await http.get(
        Uri.parse('$apiStoreBaseUrl/categories'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        setState(() {
          _categories = data.map((e) => ProductCategory.fromJson(e)).toList();
        });
      }
    } catch (_) {}
  }

  Future<void> _fetchMachines() async {
    try {
      final res = await http.get(
        Uri.parse('$apiStoreBaseUrl/machines'),
        headers: {'Content-Type': 'application/json'},
      );
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        setState(() {
          _machines = data.map((e) => Machine.fromJson(e)).toList();
        });
      }
    } catch (_) {}
  }

  void _addItem() {
    setState(() {
      _items.add(_DonationItem());
    });
  }

  void _removeItem(int index) {
    if (_items.length <= 1) return;
    setState(() {
      _items[index].dispose();
      _items.removeAt(index);
    });
  }

  Future<void> _submit() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    if (_selectedMachineId == null) {
      setState(() {
        _error = 'Pilih mesin tujuan donasi.';
      });
      return;
    }

    final products = _items.map((item) {
      return {
        'category_id': item.categoryId,
        'weight_kg': int.tryParse(item.weightCtrl.text) ?? 0,
      };
    }).toList();

    if (products.any((item) => item['category_id'] == null)) {
      setState(() {
        _error = 'Semua produk wajib memilih kategori.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final token = await _getToken();
      final res = await http.post(
        Uri.parse('$apiStoreBaseUrl/donations'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'machine_id': _selectedMachineId,
          'products': products,
        }),
      );

      if (res.statusCode == 201) {
        if (mounted) Navigator.pop(context, true);
      } else {
        final decoded = jsonDecode(res.body);
        setState(() {
          _error = decoded['message'] ?? 'Gagal membuat donasi.';
        });
      }
    } catch (_) {
      setState(() => _error = 'Tidak dapat terhubung ke server.');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1C1F2E),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF2A2D3E),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF3A3D4E), width: 1),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
          ),
        ),
        title: const Text(
          'Buat Donasi',
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: const Color(0xFF2A2D3E)),
        ),
      ),
      body: _loadingOptions
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF6C63FF),
                strokeWidth: 2.5,
              ),
            )
          : FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_error != null) ...[
                          _errorBanner(_error!),
                          const SizedBox(height: 20),
                        ],

                        _sectionLabel('Pilih Mesin'),
                        const SizedBox(height: 8),
                        _machineDropdown(),
                        const SizedBox(height: 20),

                        _sectionLabel('Produk Donasi'),
                        const SizedBox(height: 8),
                        ..._items.asMap().entries.map((entry) {
                          final index = entry.key;
                          final item = entry.value;
                          return _productItemCard(index, item);
                        }).toList(),

                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _addItem,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Tambah Produk'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF6C63FF),
                            side: const BorderSide(color: Color(0xFF6C63FF)),
                          ),
                        ),

                        const SizedBox(height: 16),
                        _totalCreditPreview(),

                        const SizedBox(height: 32),
                        _submitButton(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _sectionLabel(String label) => Text(
    label,
    style: const TextStyle(
      color: Color(0xFF8A8FA8),
      fontSize: 12,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
    ),
  );

  Widget _errorBanner(String msg) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: const Color(0xFFFF4D4D).withOpacity(0.12),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFFF4D4D).withOpacity(0.3)),
    ),
    child: Row(
      children: [
        const Icon(
          Icons.error_outline_rounded,
          color: Color(0xFFFF6B6B),
          size: 18,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            msg,
            style: const TextStyle(color: Color(0xFFFF6B6B), fontSize: 13),
          ),
        ),
      ],
    ),
  );

  Widget _machineDropdown() => DropdownButtonFormField<int>(
    value: _selectedMachineId,
    dropdownColor: const Color(0xFF1C1F2E),
    iconEnabledColor: const Color(0xFF8A8FA8),
    style: const TextStyle(color: Colors.white, fontSize: 15),
    decoration: InputDecoration(
      prefixIcon: const Icon(
        Icons.local_shipping_outlined,
        color: Color(0xFF8A8FA8),
        size: 20,
      ),
      filled: true,
      fillColor: const Color(0xFF1C1F2E),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF2A2D3E), width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 1.5),
      ),
    ),
    items: _machines
        .map(
          (machine) => DropdownMenuItem(
            value: machine.machineId,
            child: Text('${machine.name} · ${machine.city}'),
          ),
        )
        .toList(),
    onChanged: (value) => setState(() => _selectedMachineId = value),
    validator: (value) => value == null ? 'Pilih mesin' : null,
  );

  Widget _productItemCard(int index, _DonationItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1F2E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2A2D3E)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Produk ${index + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (_items.length > 1)
                IconButton(
                  onPressed: () => _removeItem(index),
                  icon: const Icon(Icons.close_rounded),
                  color: const Color(0xFFFF6B6B),
                ),
            ],
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<int>(
            value: item.categoryId,
            dropdownColor: const Color(0xFF1C1F2E),
            iconEnabledColor: const Color(0xFF8A8FA8),
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              prefixIcon: const Icon(
                Icons.category_outlined,
                color: Color(0xFF8A8FA8),
                size: 18,
              ),
              filled: true,
              fillColor: const Color(0xFF1C1F2E),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFF2A2D3E),
                  width: 1.2,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFF6C63FF),
                  width: 1.5,
                ),
              ),
            ),
            items: _categories
                .map(
                  (c) => DropdownMenuItem(
                    value: c.categoryId,
                    child: Text(c.categoryName),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() => item.categoryId = value),
            validator: (value) => value == null ? 'Pilih kategori' : null,
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: item.weightCtrl,
            keyboardType: TextInputType.number,
            validator: (v) {
              if (v == null || v.isEmpty) {
                return 'Berat wajib diisi';
              }
              final parsed = int.tryParse(v);
              if (parsed == null || parsed <= 0) {
                return 'Masukkan berat yang valid';
              }
              return null;
            },
            style: const TextStyle(color: Colors.white, fontSize: 14),
            cursorColor: const Color(0xFF6C63FF),
            decoration: InputDecoration(
              hintText: 'Berat (kg)',
              hintStyle: const TextStyle(
                color: Color(0xFF4A4D5E),
                fontSize: 14,
              ),
              prefixIcon: const Icon(
                Icons.scale_outlined,
                color: Color(0xFF8A8FA8),
                size: 18,
              ),
              filled: true,
              fillColor: const Color(0xFF1C1F2E),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFF2A2D3E),
                  width: 1.2,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFF6C63FF),
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _totalCreditPreview() {
    final total = _items.fold<int>(0, (sum, item) {
      final weight = int.tryParse(item.weightCtrl.text) ?? 0;
      final category = _categories.firstWhere(
        (c) => c.categoryId == item.categoryId,
        orElse: () => const ProductCategory(
          categoryId: 0,
          categoryName: '',
          creditPerKg: 0,
        ),
      );
      return sum + (category.creditPerKg * weight);
    });

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF6C63FF).withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF6C63FF).withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.stars_rounded, color: Color(0xFF6C63FF), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Estimasi total kredit: $total',
              style: const TextStyle(color: Color(0xFF9D96FF), fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _submitButton() => GestureDetector(
    onTap: _loading ? null : _submit,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 54,
      decoration: BoxDecoration(
        gradient: _loading
            ? null
            : const LinearGradient(
                colors: [Color(0xFF6C63FF), Color(0xFF3ECFCF)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
        color: _loading ? const Color(0xFF2A2D3E) : null,
        borderRadius: BorderRadius.circular(14),
        boxShadow: _loading
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF6C63FF).withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: Center(
        child: _loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Color(0xFF6C63FF),
                ),
              )
            : const Text(
                'Kirim Donasi',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                ),
              ),
      ),
    ),
  );
}
