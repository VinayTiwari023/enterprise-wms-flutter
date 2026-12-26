import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../viewmodels/inventory_view_model.dart';
import '../../settings/viewmodels/theme_view_model.dart';
import '../../../shared/widgets/barcode_scanner_view.dart';
import '../../barcode/views/gs1_scanner_modal.dart';

class AddItemView extends ConsumerStatefulWidget {
  const AddItemView({super.key});

  @override
  ConsumerState<AddItemView> createState() => _AddItemViewState();
}

class _AddItemViewState extends ConsumerState<AddItemView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _skuController = TextEditingController();
  final _locationController = TextEditingController();
  final _quantityController = TextEditingController();
  final _lotController = TextEditingController();

  DateTime? _mfgDate;
  DateTime? _expiryDate;

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _locationController.dispose();
    _quantityController.dispose();
    _lotController.dispose();
    super.dispose();
  }

  void _saveItem() {
    if (_formKey.currentState!.validate()) {
      ref
          .read(inventoryViewModelProvider.notifier)
          .addOrUpdateStock(
            _skuController.text.trim(),
            _nameController.text.trim(),
            _locationController.text.trim(),
            int.parse(_quantityController.text.trim()),
            lotNumber: _lotController.text.trim().isNotEmpty
                ? _lotController.text.trim()
                : null,
            mfgDate: _mfgDate,
            expiryDate: _expiryDate,
          );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Item added to inventory successfully")),
      );
      context.pop();
    }
  }

  Future<void> _pickDate(bool isExpiry) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: isExpiry
          ? (_expiryDate ?? now.add(const Duration(days: 180)))
          : (_mfgDate ?? now.subtract(const Duration(days: 30))),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        if (isExpiry) {
          _expiryDate = picked;
        } else {
          _mfgDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeVM = ref.watch(themeViewModelProvider);
    final primaryColor = themeVM.currentThemeColor;
    final dateFormat = DateFormat('dd MMM yyyy');

    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Stock & Lot Entry"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner_rounded),
            tooltip: "Scan GS1-128 Barcode",
            onPressed: () {
              GS1ScannerModal.show(
                context,
                onBarcodeParsed: (parsed) {
                  setState(() {
                    if (parsed.sku.isNotEmpty) _skuController.text = parsed.sku;
                    if (parsed.lotNumber.isNotEmpty) {
                      _lotController.text = parsed.lotNumber;
                    }
                    if (parsed.quantity > 0) {
                      _quantityController.text = "${parsed.quantity}";
                    }
                    if (parsed.expiryDate != null) {
                      _expiryDate = parsed.expiryDate;
                    }
                  });
                },
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTextField(
                controller: _nameController,
                label: "Item Name",
                icon: Icons.inventory_2_outlined,
                validator: (value) =>
                    value == null || value.isEmpty ? "Enter item name" : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _skuController,
                label: "SKU / Barcode",
                icon: Icons.qr_code_scanner_rounded,
                suffixIcon: IconButton(
                  icon: const Icon(Icons.camera_alt_outlined),
                  onPressed: () async {
                    final String? scannedCode = await Navigator.push<String>(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const BarcodeScannerView(title: "Scan Item SKU"),
                      ),
                    );
                    if (scannedCode != null) {
                      setState(() {
                        _skuController.text = scannedCode;
                      });
                    }
                  },
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? "Enter SKU" : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _locationController,
                label: "Storage Bin Location",
                icon: Icons.location_on_outlined,
                validator: (value) =>
                    value == null || value.isEmpty ? "Enter location" : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _quantityController,
                label: "Quantity Units",
                icon: Icons.add_chart_rounded,
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Enter quantity";
                  }
                  if (int.tryParse(value) == null) {
                    return "Enter a valid number";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),
              const Text(
                "BATCH / LOT & EXPIRY DETAILS (FEFO)",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 12),

              _buildTextField(
                controller: _lotController,
                label: "Lot / Batch Number (Optional)",
                icon: Icons.qr_code_2_rounded,
              ),
              const SizedBox(height: 16),

              // Date Pickers Row
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _pickDate(false),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "MFG Date",
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _mfgDate != null
                                  ? dateFormat.format(_mfgDate!)
                                  : "Select Date",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      onTap: () => _pickDate(true),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: _expiryDate != null
                                ? primaryColor
                                : Colors.grey.shade300,
                            width: _expiryDate != null ? 1.5 : 1.0,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Expiry Date (FEFO)",
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _expiryDate != null
                                  ? dateFormat.format(_expiryDate!)
                                  : "Select Date",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: _expiryDate != null
                                    ? primaryColor
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 36),
              ElevatedButton.icon(
                onPressed: _saveItem,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.check_circle_rounded),
                label: const Text(
                  "Save Stock Entry",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    Widget? suffixIcon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
    );
  }
}
