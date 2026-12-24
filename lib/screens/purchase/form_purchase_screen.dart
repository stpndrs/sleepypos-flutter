import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:sleepypos/controllers/purchase_controller.dart';
import 'package:sleepypos/models/purchase_model.dart';
import 'package:sleepypos/services/currency_format.dart';
import 'package:sleepypos/widgets/buttons/custom_filled_button.dart';
import 'package:sleepypos/widgets/custom_dropdown_menu_item.dart';
import 'package:sleepypos/widgets/custom_image_picker.dart';
import 'package:sleepypos/widgets/custom_snackbar.dart';
import 'package:sleepypos/widgets/custom_text_field.dart';

class _PurchaseItemForm {
  String? id;
  final TextEditingController description = TextEditingController();
  final TextEditingController price = TextEditingController();
  final TextEditingController quantity = TextEditingController(text: '1');
  final TextEditingController subtotal = TextEditingController(text: '0');
  String? unit;
  XFile? image;
  String? existingImage;
  String? uploadedImagePath;

  void dispose() {
    description.dispose();
    price.dispose();
    quantity.dispose();
    subtotal.dispose();
  }
}

class FormPurchaseScreen extends StatefulWidget {
  final PurchaseModel? purchase;
  const FormPurchaseScreen({super.key, this.purchase});

  @override
  State<FormPurchaseScreen> createState() => _FormPurchaseScreenState();
}

class _FormPurchaseScreenState extends State<FormPurchaseScreen> {
  final Map<String, String> errors = {};
  final _nameController = TextEditingController();
  final _dateController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _selectedDate;
  final List<_PurchaseItemForm> _items = [];
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;
  bool _isLoading = false;
  PurchaseModel? _purchase;
  String _code = '';
  XFile? _proofImage;
  String? _existingProof;
  String? _uploadedProofPath;

  final List<Map<String, String>> _unitOptions = const [
    {'value': 'kg', 'label': 'Kg'},
    {'value': 'g', 'label': 'Gram'},
    {'value': 'mg', 'label': 'Mg'},
    {'value': 'pcs', 'label': 'Pcs'},
    {'value': 'pack', 'label': 'Pack'},
  ];

  bool get _isEdit => widget.purchase != null;

  @override
  void initState() {
    super.initState();
    final p = widget.purchase;
    if (p != null) {
      _purchase = p;
      _code = p.code;
      _nameController.text = p.buyerName;
      _selectedDate = p.date;
      _dateController.text = _formatDate(p.date);
      _notesController.text = p.notes;
      _existingProof = p.paymentProof;
      _loadPurchase();
    } else {
      _selectedDate = DateTime.now();
      _dateController.text = _formatDate(_selectedDate!);
      _items.add(_PurchaseItemForm());
      _loadTransactionCode();
    }
    _bindItemListeners();
  }

  void _bindItemListeners() {
    for (final item in _items) {
      item.price.removeListener(_onTotalsChanged);
      item.quantity.removeListener(_onTotalsChanged);
      item.price.addListener(_onTotalsChanged);
      item.quantity.addListener(_onTotalsChanged);
      _syncSubtotal(item);
    }
  }

  Future<void> _loadTransactionCode() async {
    final res = await PurchaseController.getTransactionCode();
    if (!mounted) return;
    if (res.success && res.data != null) {
      final items = res.data!['items'];
      if (items is Map<String, dynamic>) {
        setState(() => _code = items['nextCode']?.toString() ?? '');
      }
    }
  }

  Future<void> _loadPurchase() async {
    final p = widget.purchase;
    if (p == null) return;
    setState(() => _isLoading = true);
    final res = await PurchaseController.getPurchase(id: p.id);
    if (!mounted) return;
    if (res.success && res.data != null) {
      final items = res.data!['items'];
      if (items is Map<String, dynamic>) {
        _purchase = PurchaseModel.fromJson(items);
      }
    }
    final loaded = _purchase ?? p;
    _code = loaded.code;
    _nameController.text = loaded.buyerName;
    _selectedDate = loaded.date;
    _dateController.text = _formatDate(loaded.date);
    _notesController.text = loaded.notes;
    _existingProof = loaded.paymentProof;
    for (final item in _items) {
      item.dispose();
    }
    _items.clear();
    for (final item in loaded.items) {
      final f = _PurchaseItemForm();
      f.id = item.id;
      f.description.text = item.description;
      f.price.text = item.price.toString();
      f.quantity.text = item.quantity.toString();
      f.unit = item.unit;
      f.existingImage = item.image;
      _items.add(f);
    }
    if (_items.isEmpty) _items.add(_PurchaseItemForm());
    _bindItemListeners();
    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dateController.dispose();
    _notesController.dispose();
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  void _syncSubtotal(_PurchaseItemForm item) {
    final subtotal = _parseInt(item.price.text) * _parseInt(item.quantity.text);
    item.subtotal.text = subtotal.toString();
  }

  void _onTotalsChanged() {
    for (final item in _items) {
      _syncSubtotal(item);
    }
    setState(() {});
  }

  String _formatDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final yyyy = d.year.toString();
    return '$dd/$mm/$yyyy';
  }

  int _parseInt(String v) => int.tryParse(v.replaceAll('.', '').trim()) ?? 0;

  int get _total => _items.fold(0, (sum, item) {
        final price = _parseInt(item.price.text);
        final qty = _parseInt(item.quantity.text);
        return sum + (price * qty);
      });

  int get _itemCount => _items.length;

  String? _getError(String field) => errors[field];

  void _clearError(String field) {
    if (errors.containsKey(field)) {
      setState(() => errors.remove(field));
      _formKey.currentState?.validate();
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      _selectedDate = picked;
      _dateController.text = _formatDate(picked);
    });
    _clearError('date');
  }

  void _addItem() {
    setState(() {
      final f = _PurchaseItemForm();
      f.price.addListener(_onTotalsChanged);
      f.quantity.addListener(_onTotalsChanged);
      _items.add(f);
      _syncSubtotal(f);
    });
  }

  void _removeItem(int index) {
    if (_items.length <= 1) return;
    setState(() {
      final item = _items.removeAt(index);
      item.dispose();
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (_isSubmitting) return;
    setState(() => errors.clear());

    if (_nameController.text.trim().isEmpty) {
      errors['buyerName'] = 'Nama pembeli wajib diisi';
    }
    if (_selectedDate == null) {
      errors['date'] = 'Tanggal pembelian wajib diisi';
    }
    for (var i = 0; i < _items.length; i++) {
      final item = _items[i];
      if (item.description.text.trim().isEmpty) {
        errors['item_${i}_description'] = 'Keterangan wajib diisi';
      }
      if (_parseInt(item.price.text) <= 0) {
        errors['item_${i}_price'] = 'Harga wajib diisi';
      }
      if (_parseInt(item.quantity.text) <= 0) {
        errors['item_${i}_quantity'] = 'Quantity wajib diisi';
      }
      if (item.unit == null || item.unit!.isEmpty) {
        errors['item_${i}_unit'] = 'Satuan wajib dipilih';
      }

    }

    if (errors.isNotEmpty) {
      setState(() {});
      _formKey.currentState?.validate();
      CustomSnackbar.danger(
        context,
        'Gagal menyimpan data, periksa kembali data yang dimasukkan',
      );
      return;
    }

    if (_code.trim().isEmpty && !_isEdit) {
      await _loadTransactionCode();
    }
    if (!mounted) return;
    if (_code.trim().isEmpty) {
      CustomSnackbar.danger(context, 'Kode transaksi tidak tersedia');
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final detailItems = <PurchaseItemModel>[];
      for (final item in _items) {
        String? imagePath = item.uploadedImagePath ?? item.existingImage;
        if (item.image != null) {
          final upload = await PurchaseController.uploadProductImage(
            imageFile: item.image!,
          );
          if (!upload.success) {
            throw Exception(upload.message);
          }
          final data = upload.data?['items'];
          if (data is Map<String, dynamic>) {
            imagePath = data['path']?.toString();
            item.uploadedImagePath = imagePath;
          }
        }

        detailItems.add(
          PurchaseItemModel(
            id: item.id,
            description: item.description.text.trim(),
            price: _parseInt(item.price.text),
            quantity: _parseInt(item.quantity.text),
            unit: item.unit ?? '',
            image: imagePath,
          ),
        );
      }

      String? proofPath = _uploadedProofPath ?? _existingProof;
      if (_proofImage != null) {
        final upload = await PurchaseController.uploadPaymentProof(
          imageFile: _proofImage!,
        );
        if (!upload.success) {
          throw Exception(upload.message);
        }
        final data = upload.data?['items'];
        if (data is Map<String, dynamic>) {
          proofPath = data['path']?.toString();
          _uploadedProofPath = proofPath;
        }
      }

      final payload = PurchaseModel(
        id: _purchase?.id ?? widget.purchase?.id ?? '',
        code: _code,
        buyerName: _nameController.text.trim(),
        date: _selectedDate!,
        notes: _notesController.text.trim(),
        paymentProof: proofPath,
        totalPayyed: _total,
        items: detailItems,
      );

      final res = _isEdit
          ? await PurchaseController.updatePurchase(
              id: payload.id,
              purchase: payload,
            )
          : await PurchaseController.createPurchase(purchase: payload);

      if (!mounted) return;
      if (res.success) {
        CustomSnackbar.success(context, res.message);
        Navigator.pop(context, true);
        return;
      }

      setState(() {
        if (res.errors != null) {
          res.errors!.forEach((key, messages) {
            if (messages.isNotEmpty) errors[key] = messages.first;
          });
          _formKey.currentState?.validate();
        }
      });
      CustomSnackbar.danger(context, res.message);
    } catch (e) {
      if (!mounted) return;
      CustomSnackbar.danger(context, e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _cancel() {
    Navigator.pop(context, false);
  }

  @override
  Widget build(BuildContext context) {
    final title = _isEdit ? 'Edit Pembelian' : 'Tambah Pembelian';

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 64,
        leading: InkWell(
          borderRadius: BorderRadius.circular(50),
          onTap: () => Navigator.pop(context),
          child: Center(
            child: SvgPicture.asset(
              'assets/icons/arrow-left.svg',
              width: 26,
              height: 26,
            ),
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 20,
            color: AppTheme.blackColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 24,
                      ),
                      child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Manajemen pembelian',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          color: AppTheme.placeholderColor,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 20),
                      CustomTextField(
                        controller: _nameController,
                        label: 'Nama pembeli',
                        isRequired: true,
                        hintText: 'Nama pembeli',
                        onChanged: (_) => _clearError('buyerName'),
                        validator: (_) => _getError('buyerName'),
                        keyboardType: TextInputType.name,
                      ),
                      const SizedBox(height: 20),
                      CustomTextField(
                        controller: _dateController,
                        label: 'Tanggal pembelian',
                        isRequired: true,
                        hintText: 'dd/mm/yyyy',
                        isReadonly: true,
                        onTap: _pickDate,
                        onChanged: (_) => _clearError('date'),
                        validator: (_) => _getError('date'),
                        keyboardType: TextInputType.datetime,
                      ),
                      const SizedBox(height: 20),
                      CustomTextField(
                        controller: _notesController,
                        label: 'Catatan',
                        isRequired: false,
                        hintText: 'Catatan pembelian',
                        onChanged: (_) {},
                        keyboardType: TextInputType.multiline,
                        minLines: 1,
                        maxLines: 5,
                      ),
                      const SizedBox(height: 20),
                      CustomImagePicker(
                        label: 'Bukti pembayaran',
                        isRequired: false,
                        initialImageUrl:
                            PurchaseController.resolveImageUrl(_existingProof),
                        onChanged: (file) {
                          setState(() {
                            _proofImage = file;
                            _uploadedProofPath = null;
                          });
                        },
                        onRemove: () {
                          setState(() {
                            _proofImage = null;
                            _existingProof = null;
                            _uploadedProofPath = null;
                          });
                        },
                      ),
                      const SizedBox(height: 28),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Item pembelian',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.blackColor,
                              fontFamily: 'Onest',
                            ),
                          ),
                          Text(
                            '$_itemCount formulir item',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.placeholderColor,
                              fontFamily: 'Inter',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      ...List.generate(_items.length, (index) {
                        return _buildItemCard(index);
                      }),
                      CustomFilledButton(
                        label: '+ Tambah item',
                        type: ButtonType.bordered,
                        btnWidth: 'full',
                        onPressed: _addItem,
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: TextButton(
                          onPressed: _cancel,
                          child: Text(
                            'Batalkan pembelian',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              color: AppTheme.blackColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ),
            _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildItemCard(int index) {
    final item = _items[index];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8E4E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Item ${index + 1}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.blackColor,
                  fontFamily: 'Onest',
                ),
              ),
              if (_items.length > 1)
                IconButton(
                  onPressed: () => _removeItem(index),
                  icon: const Icon(Icons.close, size: 20),
                  color: AppTheme.placeholderColor,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
            ],
          ),
          const SizedBox(height: 14),
          CustomTextField(
            controller: item.description,
            label: 'Keterangan',
            isRequired: true,
            hintText: 'Nama/ keterangan item',
            onChanged: (_) => _clearError('item_${index}_description'),
            validator: (_) => _getError('item_${index}_description'),
            keyboardType: TextInputType.text,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: item.price,
            label: 'Harga (Rp)',
            isRequired: true,
            hintText: 'Masukkan harga (Rp)',
            onChanged: (_) => _clearError('item_${index}_price'),
            validator: (_) => _getError('item_${index}_price'),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: item.quantity,
            label: 'Quantity',
            isRequired: true,
            hintText: 'Quantity',
            onChanged: (_) => _clearError('item_${index}_quantity'),
            validator: (_) => _getError('item_${index}_quantity'),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          CustomDropdownMenuItem(
            items: _unitOptions,
            label: 'Satuan',
            hintText: 'Pilih satuan',
            isRequired: true,
            selectedValue: item.unit,
            validator: (_) => _getError('item_${index}_unit'),
            onChanged: (value) {
              setState(() => item.unit = value);
              _clearError('item_${index}_unit');
            },
          ),
          const SizedBox(height: 16),
          CustomTextField(
            controller: item.subtotal,
            label: 'Subtotal (Rp)',
            isRequired: true,
            hintText: 'Subtotal (Rp)',
            isReadonly: true,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          CustomImagePicker(
            label: 'Gambar produk',
            isRequired: false,
            initialImageUrl: PurchaseController.resolveImageUrl(item.existingImage),
            onChanged: (file) {
              setState(() {
                item.image = file;
                item.uploadedImagePath = null;
              });
              _clearError('item_${index}_image');
            },
            onRemove: () {
              setState(() {
                item.image = null;
                item.existingImage = null;
                item.uploadedImagePath = null;
              });
            },
            validator: (_) => _getError('item_${index}_image'),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: const BoxDecoration(
        color: Color(0xFF1F1A17),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$_itemCount item',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontFamily: 'Inter',
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    CurrencyFormat.convertToIdr(_total),
                    style: const TextStyle(
                      color: Colors.white,
                      fontFamily: 'Onest',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 120,
              child: FilledButton(
                onPressed: _isSubmitting ? null : _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  minimumSize: const Size(0, 48),
                ),
                child: Text(
                  _isSubmitting ? 'Menyimpan...' : 'Simpan',
                  style: const TextStyle(
                    fontSize: 15,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
