import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sleepypos/dto/response_dto.dart';
import 'package:sleepypos/models/sale_model.dart';
import 'package:sleepypos/dto/sale_detail_dto.dart';
import 'package:sleepypos/widgets/custom_snackbar.dart';
import 'package:sleepypos/widgets/empty_data_card.dart';
import 'package:sleepypos/services/currency_format.dart';
import 'package:sleepypos/widgets/custom_text_field.dart';
import 'package:sleepypos/controllers/sale_controller.dart';
import 'package:sleepypos/widgets/custom_image_picker.dart';
import 'package:sleepypos/controllers/product_controller.dart';
import 'package:sleepypos/widgets/custom_dropdown_menu_item.dart';
import 'package:sleepypos/widgets/buttons/custom_filled_button.dart';

class SaleCartItem {
  final String? detailId;
  final String productId;
  final String name;
  final String code;
  final String category;
  final String unit;
  final int price;
  final String? imagePath;
  final int? stock;
  int quantity;

  SaleCartItem({
    this.detailId,
    required this.productId,
    required this.name,
    required this.code,
    required this.category,
    required this.unit,
    required this.price,
    this.imagePath,
    this.stock,
    required this.quantity,
  });

  int get subtotal => price * quantity;
}

class SaleOverviewArgs {
  final String? saleId;
  final SaleModel? existingSale;
  final List<SaleCartItem> items;

  SaleOverviewArgs({
    this.saleId,
    this.existingSale,
    required this.items,
  });
}

class OverviewSaleScreen extends StatefulWidget {
  final SaleOverviewArgs? args;
  const OverviewSaleScreen({super.key, this.args});

  @override
  State<OverviewSaleScreen> createState() => _OverviewSaleScreenState();
}

class _OverviewSaleScreenState extends State<OverviewSaleScreen> {
  final _customerNameController = TextEditingController();
  final _customerPhoneController = TextEditingController();
  final _notesController = TextEditingController();
  final _discountController = TextEditingController();

  final List<Map<String, String>> _paymentMethodOptions = const [
    {'value': 'cash', 'label': 'Cash'},
    {'value': 'transfer', 'label': 'Transfer bank'},
    {'value': 'qris', 'label': 'QRIS'},
  ];

  late List<SaleCartItem> _items;
  String _transactionCode = '';
  String _selectedPaymentMethod = 'cash';

  XFile? _selectedProof;
  String? _existingProofPath;
  String? _uploadedProofPath;

  bool _isLoadingCode = false;
  bool _isSubmitting = false;
  bool _isRemovingProof = false;
  SaleStatus? _submittingStatus;

  bool get _isEdit => widget.args?.saleId != null;

  int get _totalItemCount =>
      _items.fold(0, (sum, item) => sum + item.quantity);

  int get _subtotal => _items.fold(0, (sum, item) => sum + item.subtotal);

  int get _parsedDiscount {
    final digitsOnly = _discountController.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) return 0;
    return int.tryParse(digitsOnly) ?? 0;
  }

  int get _grandTotal {
    final result = _subtotal - _parsedDiscount;
    return result < 0 ? 0 : result;
  }

  @override
  void initState() {
    super.initState();
    _items = widget.args?.items ?? [];

    final existing = widget.args?.existingSale;
    if (existing != null) {
      _transactionCode = existing.code;
      _customerNameController.text = existing.customerName ?? '';
      _customerPhoneController.text = existing.customerPhone ?? '';
      _notesController.text = existing.notes ?? '';
      if (existing.discount != null && existing.discount! > 0) {
        _discountController.text = existing.discount.toString();
      }

      final method = existing.paymentMethod.toLowerCase();
      if (_paymentMethodOptions.any((opt) => opt['value'] == method)) {
        _selectedPaymentMethod = method;
      }

      _existingProofPath = existing.proofPayment;
    } else {
      _fetchTransactionCode();
    }
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _customerPhoneController.dispose();
    _notesController.dispose();
    _discountController.dispose();
    super.dispose();
  }

  String _formatCategory(String raw) {
    switch (raw.toLowerCase()) {
      case 'makanan':
        return 'Makanan';
      case 'minuman':
        return 'Minuman';
      case 'pack':
        return 'Paket';
      default:
        if (raw.isEmpty) return '-';
        return raw[0].toUpperCase() + raw.substring(1).toLowerCase();
    }
  }

  Future<void> _fetchTransactionCode() async {
    setState(() => _isLoadingCode = true);
    try {
      final ResponseDto res = await SaleController.getTransactionCode();
      if (!mounted) return;
      if (res.success && res.data != null) {
        final nextCode = res.data!['items']?['nextCode']?.toString() ?? '';
        setState(() {
          _transactionCode = nextCode;
        });
      }
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      if (mounted) {
        setState(() => _isLoadingCode = false);
      }
    }
  }

  void _incrementItem(int index) {
    final item = _items[index];
    if (item.stock != null && item.quantity + 1 > item.stock!) {
      CustomSnackbar.warning(
        context,
        'Stok ${item.name} tidak mencukupi (tersisa ${item.stock} ${item.unit})',
      );
      return;
    }
    setState(() {
      item.quantity += 1;
    });
  }

  void _decrementItem(int index) {
    setState(() {
      if (_items[index].quantity > 1) {
        _items[index].quantity -= 1;
      } else {
        _items.removeAt(index);
      }
    });
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
    });
  }

  void _onProofChanged(XFile? file) {
    setState(() {
      _selectedProof = file;
      if (file != null) {
        _uploadedProofPath = null;
      }
    });
  }

  Future<String?> _uploadProofIfNeeded() async {
    if (_uploadedProofPath != null) return _uploadedProofPath;
    if (_selectedProof == null) return _existingProofPath;

    final ResponseDto res = await SaleController.uploadProof(
      imageFile: _selectedProof!,
    );
    if (res.success && res.data != null) {
      final items = res.data!['items'] as Map<String, dynamic>?;
      _uploadedProofPath = items?['path']?.toString();
      return _uploadedProofPath;
    } else {
      throw Exception(res.message);
    }
  }

  Future<void> _handleRemoveProof() async {
    if (_selectedProof != null && _uploadedProofPath == null) {
      setState(() => _selectedProof = null);
      return;
    }

    if (_uploadedProofPath != null) {
      setState(() => _isRemovingProof = true);
      try {
        final res = await SaleController.removeProof(
          uploadedPath: _uploadedProofPath!,
        );
        if (!mounted) return;
        if (res.success) {
          setState(() {
            _selectedProof = null;
            _uploadedProofPath = null;
          });
          CustomSnackbar.success(context, res.message);
        } else {
          CustomSnackbar.danger(context, res.message);
        }
      } finally {
        if (mounted) setState(() => _isRemovingProof = false);
      }
      return;
    }

    if (_existingProofPath != null && _isEdit) {
      setState(() => _isRemovingProof = true);
      try {
        final res = await SaleController.removeProof(
          saleId: widget.args!.saleId!,
        );
        if (!mounted) return;
        if (res.success) {
          setState(() {
            _existingProofPath = null;
            _selectedProof = null;
          });
          CustomSnackbar.success(context, res.message);
        } else {
          CustomSnackbar.danger(context, res.message);
        }
      } finally {
        if (mounted) setState(() => _isRemovingProof = false);
      }
    }
  }

  Future<void> _submitSale(SaleStatus targetStatus) async {
    FocusScope.of(context).unfocus();

    if (_isSubmitting || _isRemovingProof) return;

    if (_items.isEmpty) {
      CustomSnackbar.warning(context, 'Pilih minimal 1 produk terlebih dahulu');
      return;
    }

    if (_parsedDiscount > _subtotal) {
      CustomSnackbar.warning(
        context,
        'Nominal diskon tidak boleh melebihi subtotal',
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
      _submittingStatus = targetStatus;
    });

    try {
      String codeToSend = _transactionCode.trim();
      if (codeToSend.isEmpty) {
        final codeRes = await SaleController.getTransactionCode();
        if (codeRes.success && codeRes.data != null) {
          codeToSend = codeRes.data!['items']?['nextCode']?.toString() ?? '';
          _transactionCode = codeToSend;
        }
      }

      if (codeToSend.isEmpty) {
        if (mounted) {
          CustomSnackbar.danger(
            context,
            'Kode transaksi gagal diambil, silakan coba lagi',
          );
        }
        return;
      }

      final String? finalProofPath = await _uploadProofIfNeeded();

      final List<SaleDetailDto> details = _items
          .map(
            (item) => SaleDetailDto(
              id: _isEdit ? item.detailId : null,
              productId: item.productId,
              unitPrice: item.price,
              quantity: item.quantity,
              productUnit: item.unit,
              subtotal: item.subtotal,
            ),
          )
          .toList();

      final int? discountValue = _parsedDiscount > 0 ? _parsedDiscount : null;

      final ResponseDto response = _isEdit
          ? await SaleController.updateSale(
              id: widget.args!.saleId!,
              code: codeToSend,
              customerName: _customerNameController.text,
              customerPhone: _customerPhoneController.text,
              totalPrice: _grandTotal,
              proofPayment: finalProofPath,
              paymentMethod: _selectedPaymentMethod,
              discount: discountValue,
              notes: _notesController.text,
              status: targetStatus,
              saleDetails: details,
            )
          : await SaleController.createSale(
              code: codeToSend,
              customerName: _customerNameController.text,
              customerPhone: _customerPhoneController.text,
              totalPrice: _grandTotal,
              proofPayment: finalProofPath,
              paymentMethod: _selectedPaymentMethod,
              discount: discountValue,
              notes: _notesController.text,
              status: targetStatus,
              saleDetails: details,
            );

      if (!mounted) return;

      if (response.success) {
        CustomSnackbar.success(context, response.message);
        Navigator.pop(context, true);
      } else {
        CustomSnackbar.danger(context, response.message);
      }
    } catch (e) {
      debugPrint(e.toString());
      if (mounted) {
        CustomSnackbar.danger(
          context,
          e.toString().replaceFirst('Exception: ', ''),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _submittingStatus = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isBusy = _isSubmitting || _isRemovingProof;

    if (_items.isEmpty) {
      return Column(
        spacing: 16,
        children: [
          const EmptyDataCard(
            message: 'Keranjang kosong. Silakan pilih produk terlebih dahulu.',
          ),
          CustomFilledButton(
            label: 'Kembali pilih produk',
            btnWidth: 'full',
            onPressed: () => Navigator.pop(context, false),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${_items.length} jenis produk • $_totalItemCount item',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppTheme.placeholderColor,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0E6),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFFFD4BA)),
              ),
              child: Text(
                _isLoadingCode
                    ? 'Memuat kode...'
                    : (_transactionCode.isNotEmpty ? _transactionCode : '-'),
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFA43D00),
                ),
              ),
            ),
          ],
        ),
        Column(
          spacing: 12,
          children: List.generate(_items.length, (index) {
            final item = _items[index];
            final imageUrl = ProductController.resolveImageUrl(item.imagePath);

            return Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE8E4E0), width: 1),
              ),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: 56,
                          height: 56,
                          color: const Color(0xFFF4F4F4),
                          child: imageUrl != null
                              ? Image.network(
                                  imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.inventory_2_outlined,
                                    color: AppTheme.placeholderColor,
                                  ),
                                )
                              : const Icon(
                                  Icons.inventory_2_outlined,
                                  color: AppTheme.placeholderColor,
                                ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.blackColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${_formatCategory(item.category)} • ${item.code}',
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 11,
                                color: AppTheme.placeholderColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${item.quantity} ${item.unit} × ${CurrencyFormat.convertToIdr(item.price)}',
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFFA43D00),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: isBusy ? null : () => _removeItem(index),
                        icon: const Icon(
                          Icons.delete_outline,
                          size: 20,
                          color: AppTheme.dangerColor,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: Color(0xFFECECEC)),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          _QtyIconButton(
                            icon: Icons.remove,
                            onTap: isBusy ? null : () => _decrementItem(index),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              '${item.quantity}',
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.blackColor,
                              ),
                            ),
                          ),
                          _QtyIconButton(
                            icon: Icons.add,
                            onTap: isBusy ? null : () => _incrementItem(index),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'Total harga',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 10,
                              color: AppTheme.placeholderColor,
                            ),
                          ),
                          Text(
                            CurrencyFormat.convertToIdr(item.subtotal),
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.blackColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE8E4E0), width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 14,
            children: [
              const Text(
                'Informasi pembeli (opsional)',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.blackColor,
                ),
              ),
              CustomTextField(
                controller: _customerNameController,
                label: 'Nama pembeli',
                hintText: 'Contoh: Budi Santoso',
                keyboardType: TextInputType.name,
              ),
              CustomTextField(
                controller: _customerPhoneController,
                label: 'Nomor telepon',
                hintText: 'Contoh: 081234567890',
                keyboardType: TextInputType.phone,
              ),
              CustomTextField(
                controller: _notesController,
                label: 'Catatan',
                hintText: 'Tambahkan catatan transaksi',
                minLines: 1,
                maxLines: 4,
                keyboardType: TextInputType.multiline,
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE8E4E0), width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              const Text(
                'Ringkasan pembayaran',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.blackColor,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Subtotal ($_totalItemCount item)',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      color: AppTheme.placeholderColor,
                    ),
                  ),
                  Text(
                    CurrencyFormat.convertToIdr(_subtotal),
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.blackColor,
                    ),
                  ),
                ],
              ),
              CustomTextField(
                controller: _discountController,
                label: 'Diskon (Rp)',
                hintText: '0',
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
              ),
              const Text(
                'Ketik nominal diskon, mis. 1000',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  color: AppTheme.placeholderColor,
                ),
              ),
              const Divider(height: 1, color: Color(0xFFECECEC)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.blackColor,
                    ),
                  ),
                  Text(
                    CurrencyFormat.convertToIdr(_grandTotal),
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFA43D00),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE8E4E0), width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              CustomDropdownMenuItem(
                label: 'Metode pembayaran',
                isRequired: true,
                hintText: 'Pilih metode pembayaran',
                items: _paymentMethodOptions,
                selectedValue: _selectedPaymentMethod,
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedPaymentMethod = value);
                  }
                },
              ),
              CustomImagePicker(
                label: 'Bukti pembayaran (opsional)',
                initialImageUrl: SaleController.resolveImageUrl(
                  _existingProofPath,
                ),
                onChanged: _onProofChanged,
                onRemove: _handleRemoveProof,
                isDisabled: isBusy,
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: FilledButton(
            onPressed: isBusy ? null : () => _submitSale(SaleStatus.paid),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF262626),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            child: Text(
              _isSubmitting && _submittingStatus == SaleStatus.paid
                  ? 'Menyimpan...'
                  : 'Simpan transaksi',
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        CustomFilledButton(
          label: _isSubmitting && _submittingStatus == SaleStatus.draft
              ? 'Menyimpan draft...'
              : 'Simpan sebagai Draft',
          btnWidth: 'full',
          type: ButtonType.bordered,
          onPressed: isBusy ? null : () => _submitSale(SaleStatus.draft),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _QtyIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _QtyIconButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: const Color(0xFFFFF0E6),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFFFBC93)),
        ),
        child: Icon(icon, size: 16, color: const Color(0xFFA43D00)),
      ),
    );
  }
}