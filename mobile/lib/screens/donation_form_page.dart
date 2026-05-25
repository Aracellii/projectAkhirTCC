import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../api_config.dart';
import 'product_list_page.dart'; // Digunakan untuk referensi model data jika diperlukan

Future<String?> _getToken() async =>
    (await SharedPreferences.getInstance()).getString('token');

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
        setState(() => _error = decoded['message'] ?? 'Gagal memproses setoran.');
      }
    } catch (_) {
      setState(() => _error = 'Tidak dapat terhubung ke server.');
    } finally {
      setState(() => _loading = false);
    }
  }

  InputDecoration _fieldDecor(ColorScheme scheme, {required String hint, required IconData icon}) =>
      InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
        prefixIcon: Icon(icon, color: scheme.primary.withOpacity(0.6), size: 18),
        filled: true,
        fillColor: scheme.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: scheme.primary.withOpacity(0.15))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: scheme.primary, width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.red[300]!)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.red, width: 1.5)),
      );

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.grey[50], // Sesuai tema light background alternatif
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
        title: Text('Setor Sampah', style: TextStyle(color: colorScheme.primary, fontSize: 17, fontWeight: FontWeight.w700)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: colorScheme.primary.withOpacity(0.1)),
        ),
      ),
      body: _loadingOptions
          ? Center(child: CircularProgressIndicator(color: colorScheme.primary, strokeWidth: 2.5))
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
                      _sectionLabel('LANGKAH 1: PINDAI QR MESIN'),
                      const SizedBox(height: 8),
                      _machineScannerCard(colorScheme),
                      const SizedBox(height: 24),
                      _sectionLabel('LANGKAH 2: DETAIL DATA SAMPAH'),
                      const SizedBox(height: 8),
                      if (_selectedMachineId == null)
                        _scanRequiredNotice(colorScheme)
                      else ...[
                        ..._items.asMap().entries.map((e) => _productItemCard(colorScheme, e.key, e.value)),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _addItem,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Tambah Jenis Sampah'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colorScheme.primary,
                            side: BorderSide(color: colorScheme.primary),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(vertical: 12)
                          ),
                        ),
                        const SizedBox(height: 20),
                        _totalCreditPreview(colorScheme),
                        const SizedBox(height: 32),
                        _submitButton(colorScheme),
                      ],
                    ]),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _sectionLabel(String label) => Text(label,
      style: TextStyle(color: Colors.grey[600], fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.8));

  Widget _errorBanner(String msg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.red[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red[100]!),
        ),
        child: Row(children: [
          const Icon(Icons.error_outline_rounded, color: Colors.red, size: 18),
          const SizedBox(width: 10),
          Expanded(child: Text(msg, style: const TextStyle(color: Colors.red, fontSize: 13, fontWeight: FontWeight.w500))),
        ]),
      );

  Widget _scanRequiredNotice(ColorScheme scheme) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: scheme.primary.withOpacity(0.1)),
        ),
        child: Row(children: [
          Icon(Icons.qr_code_scanner_rounded, color: scheme.primary.withOpacity(0.4), size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text('Silakan scan QR mesin terlebih dahulu sebelum memasukkan berat sampah.', style: TextStyle(color: Colors.grey[600], fontSize: 13))),
        ]),
      );

  Widget _machineScannerCard(ColorScheme scheme) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (_isScanning) ...[
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(height: 240, child: MobileScanner(controller: _scannerController, onDetect: _onScannerDetect)),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => setState(() => _isScanning = false),
          style: OutlinedButton.styleFrom(foregroundColor: Colors.grey[700], side: BorderSide(color: Colors.grey[300]!), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          child: const Text('Batalkan Kamera'),
        ),
      ] else ...[
        ElevatedButton.icon(
          onPressed: _scanMachineQr,
          icon: const Icon(Icons.qr_code_scanner_rounded, color: Colors.white),
          label: const Text('Buka Kamera Scan QR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          style: ElevatedButton.styleFrom(
            backgroundColor: scheme.primary,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: scheme.primary.withOpacity(0.1)),
          ),
          child: _scannedMachine == null
              ? Text('Status: Belum terhubung ke mesin.', style: TextStyle(color: Colors.grey[500], fontSize: 13))
              : Row(children: [
                  const Icon(Icons.check_circle_rounded, color: Colors.green, size: 20),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_scannedMachine!.name, style: TextStyle(color: scheme.primary, fontSize: 14, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text('Lokasi: ${_scannedMachine!.city} (ID: ${_scannedMachine!.machineId})', style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                  ])),
                ]),
        ),
      ]
    ]);
  }

  Widget _productItemCard(ColorScheme scheme, int index, _DonationItem item) => Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: scheme.primary.withOpacity(0.08)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Text('Sampah #${index + 1}', style: TextStyle(color: scheme.primary, fontSize: 14, fontWeight: FontWeight.w700))),
            if (_items.length > 1) IconButton(onPressed: () => _removeItem(index), icon: const Icon(Icons.delete_outline_rounded), color: Colors.red[400]),
          ]),
          const SizedBox(height: 8),
          DropdownButtonFormField<int>(
            value: item.categoryId,
            dropdownColor: scheme.surface,
            iconEnabledColor: scheme.primary,
            style: TextStyle(color: scheme.primary, fontSize: 14, fontWeight: FontWeight.w600),
            decoration: _fieldDecor(scheme, hint: 'Pilih jenis kategori sampah', icon: Icons.category_rounded),
            items: _categories.map((c) => DropdownMenuItem(value: c.categoryId, child: Text(c.categoryName, style: const TextStyle(color: Colors.black87)))).toList(),
            onChanged: (value) => setState(() => item.categoryId = value),
            validator: (value) => value == null ? 'Wajib memilih kategori' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: item.weightCtrl,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: Colors.black87, fontSize: 14, fontWeight: FontWeight.w600),
            cursorColor: scheme.primary,
            decoration: _fieldDecor(scheme, hint: 'Berat timbangan mesin (kg)', icon: Icons.scale_rounded),
            onChanged: (_) => setState(() {}), // Memicu update perhitungan live estimasi saldo
            validator: (v) {
              if (v == null || v.isEmpty) return 'Masukkan berat sampah';
              final parsed = int.tryParse(v);
              if (parsed == null || parsed <= 0) return 'Berat tidak valid';
              return null;
            },
          ),
        ]),
      );

  Widget _totalCreditPreview(ColorScheme scheme) {
    final total = _items.fold<int>(0, (sum, item) {
      final weight = int.tryParse(item.weightCtrl.text) ?? 0;
      final cat = _categories.firstWhere((c) => c.categoryId == item.categoryId,
          orElse: () => const ProductCategory(categoryId: 0, categoryName: '', creditPerKg: 0));
      return sum + (cat.creditPerKg * weight);
    });

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green[100]!),
      ),
      child: Row(children: [
        const Icon(Icons.stars_rounded, color: Colors.green, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text('Estimasi Saldo Masuk: Rp $total', style: TextStyle(color: Colors.green[800], fontSize: 14, fontWeight: FontWeight.w700))),
      ]),
    );
  }

  Widget _submitButton(ColorScheme scheme) => GestureDetector(
        onTap: _loading ? null : _submit,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 50,
          decoration: BoxDecoration(
            gradient: _loading ? null : LinearGradient(colors: [scheme.primary, scheme.secondary], begin: Alignment.centerLeft, end: Alignment.centerRight),
            color: _loading ? Colors.grey[300] : null,
            borderRadius: BorderRadius.circular(12),
            boxShadow: _loading ? null : [BoxShadow(color: scheme.primary.withOpacity(0.2), blurRadius: 12, offset: const Offset(0, 6))],
          ),
          child: Center(
            child: _loading
                ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: scheme.primary))
                : const Text('Konfirmasi Tukar Sampah', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
          ),
        ),
      );
}