import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:sleepypos/dto/response_dto.dart';
import 'package:sleepypos/models/sale_model.dart';
import 'package:sleepypos/widgets/image_dialog.dart';
import 'package:sleepypos/widgets/custom_snackbar.dart';
import 'package:sleepypos/widgets/empty_data_card.dart';
import 'package:sleepypos/services/currency_format.dart';
import 'package:sleepypos/controllers/sale_controller.dart';
import 'package:sleepypos/widgets/buttons/custom_filled_button.dart';

class DetailSaleScreen extends StatefulWidget {
  final String? id;
  final SaleModel? data;

  const DetailSaleScreen({super.key, required this.id, this.data});

  @override
  State<DetailSaleScreen> createState() => _DetailSaleScreenState();
}

class _DetailSaleScreenState extends State<DetailSaleScreen> {
  bool _isLoading = false;
  SaleModel? _sale;
  final String _emptyMessage = 'Data detail transaksi tidak ditemukan';

  @override
  void initState() {
    super.initState();
    _sale = widget.data;
    if (widget.id != null && widget.id!.isNotEmpty) {
      _getData();
    }
  }

  Future<void> _getData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final ResponseDto response = await SaleController.getSale(id: widget.id!);

      if (!mounted) return;

      if (response.success && response.data != null) {
        final rawData = response.data!;
        final Map<String, dynamic> saleJson =
            rawData['items'] is Map<String, dynamic>
            ? rawData['items']
            : rawData;

        setState(() {
          _sale = SaleModel.fromJson(saleJson);
        });
      } else {
        CustomSnackbar.danger(context, response.message);
      }
    } catch (e) {
      debugPrint(e.toString());
      if (mounted) {
        CustomSnackbar.danger(context, 'Gagal memuat detail transaksi');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _formatStatusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
        return 'Selesai';
      case 'draft':
        return 'Draft';
      case 'po':
        return 'Pre Order';
      case 'cancel':
        return 'Dibatalkan';
      default:
        if (status.isEmpty) return '-';
        return status[0].toUpperCase() + status.substring(1).toLowerCase();
    }
  }

  String _formatDate(String rawDate) {
    final parsed = DateTime.tryParse(rawDate);
    if (parsed == null) return rawDate;
    return DateFormat('dd MMMM yyyy', 'id_ID').format(parsed.toLocal());
  }

  String _formatPaymentMethod(String method) {
    switch (method.toLowerCase()) {
      case 'cash':
        return 'Cash';
      case 'transfer':
        return 'Transfer';
      case 'qris':
        return 'QRIS';
      default:
        return method.toUpperCase();
    }
  }

  Widget _buildSectionCard({required Widget child}) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14.0),
        side: const BorderSide(width: 0.8, color: Color(0xFFE8E4E0)),
      ),
      color: const Color(0xFFFFFFFF),
      child: Padding(padding: const EdgeInsets.all(16.0), child: child),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: bold ? 13.0 : 12.0,
            fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
            color: bold ? AppTheme.blackColor : AppTheme.placeholderColor,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: bold ? 16.0 : 12.0,
              color: AppTheme.blackColor,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _sale == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40.0),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_sale == null) {
      return EmptyDataCard(message: _emptyMessage);
    }

    final sale = _sale!;
    final String status = sale.status.toLowerCase();
    final List<Map<String, dynamic>> items = sale.saleDetails ?? [];
    final int totalQuantity = items.fold<int>(
      0,
      (sum, item) => sum + (int.tryParse(item['quantity']?.toString() ?? '0') ?? 0),
    );
    final int discount = sale.discount ?? 0;
    final int subtotalItems = items.isNotEmpty
        ? items.fold<int>(
            0,
            (sum, item) =>
                sum +
                (int.tryParse(item['subtotal']?.toString() ?? '0') ?? 0),
          )
        : sale.totalPrice + discount;
    final bool hasProof =
        sale.proofPayment != null && sale.proofPayment!.trim().isNotEmpty;

    final Color badgeBg = status == 'cancel'
        ? const Color(0xFFFEF3F2)
        : (status == 'draft' || status == 'po')
        ? const Color(0xFF6A3A1F)
        : const Color(0xFFECFDF3);

    final Color badgeTextColor = status == 'cancel'
        ? const Color(0xFFB42318)
        : (status == 'draft' || status == 'po')
        ? const Color(0xFFFFFFFF)
        : const Color(0xFF166534);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20.0,
      children: [
        // Card Informasi Transaksi
        _buildSectionCard(
          child: Column(
            spacing: 12.0,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    sale.code,
                    style: const TextStyle(
                      fontSize: 16.0,
                      color: AppTheme.blackColor,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Inter',
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(500.0),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 6.0,
                    ),
                    child: Text(
                      _formatStatusLabel(sale.status),
                      style: TextStyle(
                        fontSize: 11.0,
                        fontFamily: 'Inter',
                        color: badgeTextColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              _buildInfoRow("Tanggal transaksi", _formatDate(sale.date)),
            ],
          ),
        ),

        // Card Data Pembeli
        _buildSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12.0,
            children: [
              const Text(
                "Data pembeli",
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13.0,
                  color: AppTheme.blackColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              _buildInfoRow(
                "Nama",
                (sale.customerName != null &&
                        sale.customerName!.trim().isNotEmpty)
                    ? sale.customerName!
                    : '-',
              ),
              _buildInfoRow(
                "Nomor telepon",
                (sale.customerPhone != null &&
                        sale.customerPhone!.trim().isNotEmpty)
                    ? sale.customerPhone!
                    : '-',
              ),
              if (sale.notes != null && sale.notes!.trim().isNotEmpty)
                _buildInfoRow("Catatan", sale.notes!),
            ],
          ),
        ),

        // Card Detail Item Transaksi
        _buildSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12.0,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Detail transaksi",
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13.0,
                      color: AppTheme.blackColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    "$totalQuantity item",
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11.0,
                      color: AppTheme.placeholderColor,
                    ),
                  ),
                ],
              ),
              if (items.isEmpty)
                const Text(
                  "Tidak ada item",
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12.0,
                    color: AppTheme.placeholderColor,
                  ),
                )
              else
                Column(
                  children: List.generate(items.length, (index) {
                    final item = items[index];
                    final String name =
                        item['product']?['name']?.toString() ?? '-';
                    final int quantity =
                        int.tryParse(item['quantity']?.toString() ?? '0') ?? 0;
                    final String productUnit =
                        item['productUnit']?.toString() ?? 'pcs';
                    final dynamic price = item['unitPrice'] ?? 0;
                    final dynamic subtotal =
                        item['subtotal'] ??
                        (quantity * (int.tryParse(price.toString()) ?? 0));

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                name,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 12.0,
                                  color: AppTheme.blackColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              CurrencyFormat.convertToIdr(subtotal),
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12.0,
                                color: AppTheme.blackColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "$quantity $productUnit × ${CurrencyFormat.convertToIdr(price)}",
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11.0,
                            color: AppTheme.placeholderColor,
                          ),
                        ),
                        if (index < items.length - 1)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 10.0),
                            child: Divider(
                              height: 1,
                              thickness: 1,
                              color: Color(0xFFE8E4E0),
                            ),
                          ),
                      ],
                    );
                  }),
                ),
            ],
          ),
        ),

        // Card Detail Pembayaran
        _buildSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12.0,
            children: [
              const Text(
                "Detail pembayaran",
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13.0,
                  color: AppTheme.blackColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              _buildInfoRow("Jumlah item", "$totalQuantity Item"),
              _buildInfoRow(
                "Metode pembayaran",
                _formatPaymentMethod(sale.paymentMethod),
              ),
              _buildInfoRow("Subtotal", CurrencyFormat.convertToIdr(subtotalItems)),
              _buildInfoRow(
                "Diskon",
                discount > 0
                    ? "- ${CurrencyFormat.convertToIdr(discount)}"
                    : "Rp 0",
              ),
              const Divider(height: 1, thickness: 1, color: Color(0xFFE8E4E0)),
              _buildInfoRow(
                "Dibayarkan",
                CurrencyFormat.convertToIdr(sale.totalPrice),
                bold: true,
              ),
              if (hasProof) ...[
                const SizedBox(height: 4),
                CustomFilledButton(
                  label: "Lihat bukti pembayaran",
                  btnWidth: "full",
                  type: ButtonType.bordered,
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => ImageDialog(
                        imageUrl: sale.proofPayment!,
                        caption: "Bukti Pembayaran ${sale.code}",
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}