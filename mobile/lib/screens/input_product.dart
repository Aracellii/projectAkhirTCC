import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../api_config.dart';

// ── Theme Constants ────────────────────────────────────────────────────────

abstract class _C {
  static const bg       = Color(0xFF0F1117);
  static const surface  = Color(0xFF1C1F2E);
  static const border   = Color(0xFF2A2D3E);
  static const border2  = Color(0xFF3A3D4E);
  static const muted    = Color(0xFF8A8FA8);
  static const hint     = Color(0xFF4A4D5E);
  static const primary  = Color(0xFF6C63FF);
  static const danger   = Color(0xFFFF6B6B);
}

// ── Shared Helpers ─────────────────────────────────────────────────────────

Future<String?> _getToken() async =>
    (await SharedPreferences.getInstance()).getString('token');

BoxDecoration _cardDecor({Color? borderColor}) => BoxDecoration(
      color: _C.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: borderColor ?? _C.border),
    );

OutlineInputBorder _inputBorder(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: 1.2),
    );

InputDecoration _fieldDecor({required String hint, required IconData icon}) =>
    InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: _C.hint, fontSize: 14),
      prefixIcon: Icon(icon, color: _C.muted, size: 18),
      filled: true,
      fillColor: _C.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: _inputBorder(Colors.transparent),
      enabledBorder: _inputBorder(_C.border),
      focusedBorder: _inputBorder(_C.primary),
    );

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

// ── List Page ──────────────────────────────────────────────────────────────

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
    return Scaffold(
      backgroundColor: _C.bg,
      appBar: _buildAppBar('Donasi Saya', actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: GestureDetector(
            onTap: _fetchDonations,
            child: Container(
              width: 38, height: 38,
              decoration: BoxDecoration(color: const Color(0xFF2A2D3E), borderRadius: BorderRadius.circular(10), border: Border.all(color: _C.border2)),
              child: const Icon(Icons.refresh_rounded, color: _C.muted, size: 18),
            ),
          ),
        ),
      ]),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        backgroundColor: _C.primary,
        elevation: 0,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Buat Donasi', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator(color: _C.primary, strokeWidth: 2.5));

    if (_error != null) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.wifi_off_rounded, color: _C.muted, size: 48),
          const SizedBox(height: 12),
          Text(_error!, style: const TextStyle(color: _C.muted, fontSize: 14)),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _fetchDonations,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: _cardDecor(),
              child: const Text('Coba Lagi', style: TextStyle(color: _C.primary, fontWeight: FontWeight.w600)),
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
            decoration: BoxDecoration(color: _C.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: _C.border)),
            child: const Icon(Icons.inventory_2_outlined, color: _C.muted, size: 32),
          ),
          const SizedBox(height: 16),
          const Text('Belum ada donasi', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          const Text('Buat donasi pertama Anda dengan beberapa produk', style: TextStyle(color: _C.muted, fontSize: 13)),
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
            decoration: BoxDecoration(color: _C.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: _C.border)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(machineName, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              Text('${donation.totalCredit} kredit', style: const TextStyle(color: _C.muted, fontSize: 13)),
              const SizedBox(height: 12),
              ...donation.products.map((item) {
                final categoryName = _categories
                    .firstWhere((c) => c.categoryId == item.categoryId,
                        orElse: () => const ProductCategory(categoryId: 0, categoryName: 'Kategori Tidak Diketahui', creditPerKg: 0))
                    .categoryName;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(children: [
                    const Icon(Icons.recycling_rounded, color: _C.muted, size: 14),
                    const SizedBox(width: 6),
                    Expanded(child: Text(categoryName, style: const TextStyle(color: Colors.white, fontSize: 13))),
                    Text('${item.weightKg} kg', style: const TextStyle(color: _C.muted, fontSize: 12)),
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

// ── AppBar Builder (shared) ────────────────────────────────────────────────

AppBar _buildAppBar(String title, {List<Widget>? actions}) => AppBar(
      backgroundColor: const Color(0xFF1C1F2E),
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      leading: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Builder(builder: (context) => GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(color: const Color(0xFF2A2D3E), borderRadius: BorderRadius.circular(10), border: Border.all(color: _C.border2)),
            child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 16),
          ),
        )),
      ),
      titleSpacing: 8,
      title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
      actions: actions,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: _C.border),
      ),
    );

// ── Form Page ──────────────────────────────────────────────────────────────

class _DonationItem {
  _DonationItem({this.categoryId}) : weightCtrl = TextEditingController();
  int? categoryId;
  final TextEditingController weightCtrl;
  void dispose() => weightCtrl.dispose();
}

class DonationFormPage extends StatefulWidget {
  const DonationFormPage({super.key, this.autoScan = false});
  final bool autoScan;
  @override
  State<DonationFormPage> createState() => _DonationFormPageState();
}

class _DonationFormPageState extends State<DonationFormPage> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final List<_DonationItem> _items = [_DonationItem()];

  List<ProductCategory> _categories = [];
  List<Machine> _machines = [];
  int? _selectedMachineId;
  Machine? _scannedMachine;
  final MobileScannerController _scannerController = MobileScannerController();
  bool _isScanning = false, _loading = false, _loadingOptions = true;
  String? _error;

  late final AnimationController _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
  late final Animation<double> _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
  late final Animation<Offset> _slideAnim = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
      .animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));

  bool get _isScannerSupported =>
      defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS;

  @override
  void initState() {
    super.initState();
    if (widget.autoScan) {
      _isScanning = _isScannerSupported;
      if (!_isScannerSupported) _error = 'Scanner QR hanya tersedia di Android/iOS.';
    }
    _fetchOptions();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _scannerController.dispose();
    for (final item in _items) item.dispose();
    super.dispose();
  }

  Future<void> _fetchOptions() async {
    await Future.wait([_fetchCategories(), _fetchMachines()]);
    setState(() => _loadingOptions = false);
    _animCtrl.forward();
  }

  Future<void> _fetchCategories() async {
    try {
      final token = await _getToken();
      final res = await http.get(Uri.parse('$apiStoreBaseUrl/categories'), headers: {'Authorization': 'Bearer $token'});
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
        setState(() {
          _machines = data.map((e) => Machine.fromJson(e)).toList();
          if (_selectedMachineId != null) _scannedMachine = _findMachineById(_selectedMachineId!);
        });
      }
    } catch (_) {}
  }

  Machine? _findMachineById(int id) {
    for (final m in _machines) if (m.machineId == id) return m;
    return null;
  }

  void _scanMachineQr() {
    if (!_isScannerSupported) {
      setState(() => _error = 'Scanner QR hanya tersedia di Android/iOS.');
      return;
    }
    setState(() { _isScanning = true; _error = null; });
  }

  int? _parseMachineId(String raw) {
    final direct = int.tryParse(raw.trim());
    if (direct != null) return direct;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map && decoded['machine_id'] != null) return int.tryParse(decoded['machine_id'].toString());
    } catch (_) {}
    return null;
  }

  void _handleScannedMachineId(int machineId) {
    final machine = _findMachineById(machineId);
    if (machine == null) {
      setState(() { _selectedMachineId = null; _scannedMachine = null; _error = 'Mesin tidak ditemukan.'; _isScanning = false; });
      return;
    }
    if (!machine.isActive) {
      setState(() { _selectedMachineId = null; _scannedMachine = null; _error = 'Mesin tidak aktif.'; _isScanning = false; });
      return;
    }
    setState(() { _selectedMachineId = machineId; _scannedMachine = machine; _error = null; _isScanning = false; });
  }

  void _onScannerDetect(BarcodeCapture capture) {
    if (!_isScanning) return;
    final raw = capture.barcodes.first.rawValue;
    if (raw == null || raw.isEmpty) return;
    final machineId = _parseMachineId(raw);
    if (machineId == null) { setState(() => _error = 'QR tidak valid. Coba scan ulang.'); return; }
    _handleScannedMachineId(machineId);
  }

  void _addItem() => setState(() => _items.add(_DonationItem()));

  void _removeItem(int index) {
    if (_items.length <= 1) return;
    setState(() { _items[index].dispose(); _items.removeAt(index); });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedMachineId == null) { setState(() => _error = 'Scan QR mesin dulu.'); return; }

    final products = _items.map((item) => {'category_id': item.categoryId, 'weight_kg': int.tryParse(item.weightCtrl.text) ?? 0}).toList();
    if (products.any((p) => p['category_id'] == null)) { setState(() => _error = 'Semua produk wajib memilih kategori.'); return; }

    setState(() { _loading = true; _error = null; });
    try {
      final token = await _getToken();
      final res = await http.post(
        Uri.parse('$apiStoreBaseUrl/donations'),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
        body: jsonEncode({'machine_id': _selectedMachineId, 'products': products}),
      );
      if (res.statusCode == 201) {
        if (mounted) Navigator.pop(context, true);
      } else {
        final decoded = jsonDecode(res.body);
        setState(() => _error = decoded['message'] ?? 'Gagal membuat donasi.');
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
      backgroundColor: _C.bg,
      appBar: _buildAppBar('Buat Donasi'),
      body: _loadingOptions
          ? const Center(child: CircularProgressIndicator(color: _C.primary, strokeWidth: 2.5))
          : FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      if (_error != null) ...[_errorBanner(_error!), const SizedBox(height: 20)],
                      _sectionLabel('Scan QR Mesin'),
                      const SizedBox(height: 8),
                      _machineScannerCard(),
                      const SizedBox(height: 20),
                      _sectionLabel('Produk Donasi'),
                      const SizedBox(height: 8),
                      if (_selectedMachineId == null)
                        _scanRequiredNotice()
                      else ...[
                        ..._items.asMap().entries.map((e) => _productItemCard(e.key, e.value)),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _addItem,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Tambah Produk'),
                          style: OutlinedButton.styleFrom(foregroundColor: _C.primary, side: const BorderSide(color: _C.primary)),
                        ),
                        const SizedBox(height: 16),
                        _totalCreditPreview(),
                        const SizedBox(height: 32),
                        _submitButton(),
                      ],
                    ]),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _sectionLabel(String label) => Text(label,
      style: const TextStyle(color: _C.muted, fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: 0.5));

  Widget _errorBanner(String msg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: _C.danger.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _C.danger.withOpacity(0.3)),
        ),
        child: Row(children: [
          const Icon(Icons.error_outline_rounded, color: _C.danger, size: 18),
          const SizedBox(width: 10),
          Expanded(child: Text(msg, style: const TextStyle(color: _C.danger, fontSize: 13))),
        ]),
      );

  Widget _scanRequiredNotice() => Container(
        padding: const EdgeInsets.all(14),
        decoration: _cardDecor(),
        child: const Row(children: [
          Icon(Icons.qr_code_rounded, color: _C.muted, size: 18),
          SizedBox(width: 10),
          Expanded(child: Text('Scan QR mesin yang valid dulu untuk mengisi produk.', style: TextStyle(color: _C.muted, fontSize: 13))),
        ]),
      );

  Widget _machineScannerCard() {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      OutlinedButton.icon(
        onPressed: _scanMachineQr,
        icon: const Icon(Icons.qr_code_scanner_rounded),
        label: Text(_isScanning ? 'Scanning...' : 'Scan QR Mesin'),
        style: OutlinedButton.styleFrom(foregroundColor: _C.primary, side: const BorderSide(color: _C.primary), padding: const EdgeInsets.symmetric(vertical: 14)),
      ),
      const SizedBox(height: 12),
      if (_isScanning) ...[
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(height: 260, child: MobileScanner(controller: _scannerController, onDetect: _onScannerDetect)),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => setState(() => _isScanning = false),
          style: OutlinedButton.styleFrom(foregroundColor: _C.muted, side: const BorderSide(color: _C.border), padding: const EdgeInsets.symmetric(vertical: 12)),
          child: const Text('Batal'),
        ),
      ] else
        Container(
          padding: const EdgeInsets.all(14),
          decoration: _cardDecor(),
          child: _scannedMachine == null
              ? const Text('Belum ada mesin dipilih. Scan QR di mesin untuk lanjut.', style: TextStyle(color: _C.muted, fontSize: 13))
              : Row(children: [
                  const Icon(Icons.local_shipping_outlined, color: _C.muted, size: 18),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_scannedMachine!.name, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text('ID ${_scannedMachine!.machineId} · ${_scannedMachine!.city}', style: const TextStyle(color: _C.muted, fontSize: 12)),
                  ])),
                ]),
        ),
    ]);
  }

  Widget _productItemCard(int index, _DonationItem item) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: _C.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: _C.border)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Text('Produk ${index + 1}', style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600))),
            if (_items.length > 1) IconButton(onPressed: () => _removeItem(index), icon: const Icon(Icons.close_rounded), color: _C.danger),
          ]),
          const SizedBox(height: 8),
          DropdownButtonFormField<int>(
            value: item.categoryId,
            dropdownColor: _C.surface,
            iconEnabledColor: _C.muted,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: _fieldDecor(hint: 'Pilih kategori', icon: Icons.category_outlined),
            items: _categories.map((c) => DropdownMenuItem(value: c.categoryId, child: Text(c.categoryName))).toList(),
            onChanged: (value) => setState(() => item.categoryId = value),
            validator: (value) => value == null ? 'Pilih kategori' : null,
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: item.weightCtrl,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            cursorColor: _C.primary,
            decoration: _fieldDecor(hint: 'Berat (kg)', icon: Icons.scale_outlined),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Berat wajib diisi';
              final parsed = int.tryParse(v);
              if (parsed == null || parsed <= 0) return 'Masukkan berat yang valid';
              return null;
            },
          ),
        ]),
      );

  Widget _totalCreditPreview() {
    final total = _items.fold<int>(0, (sum, item) {
      final weight = int.tryParse(item.weightCtrl.text) ?? 0;
      final cat = _categories.firstWhere((c) => c.categoryId == item.categoryId,
          orElse: () => const ProductCategory(categoryId: 0, categoryName: '', creditPerKg: 0));
      return sum + (cat.creditPerKg * weight);
    });

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _C.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _C.primary.withOpacity(0.2)),
      ),
      child: Row(children: [
        const Icon(Icons.stars_rounded, color: _C.primary, size: 18),
        const SizedBox(width: 10),
        Expanded(child: Text('Estimasi total kredit: $total', style: const TextStyle(color: Color(0xFF9D96FF), fontSize: 13))),
      ]),
    );
  }

  Widget _submitButton() => GestureDetector(
        onTap: _loading ? null : _submit,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 54,
          decoration: BoxDecoration(
            gradient: _loading ? null : const LinearGradient(colors: [_C.primary, Color(0xFF3ECFCF)], begin: Alignment.centerLeft, end: Alignment.centerRight),
            color: _loading ? _C.border : null,
            borderRadius: BorderRadius.circular(14),
            boxShadow: _loading ? null : [BoxShadow(color: _C.primary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))],
          ),
          child: Center(
            child: _loading
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: _C.primary))
                : const Text('Kirim Donasi', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 0.3)),
          ),
        ),
      );
}