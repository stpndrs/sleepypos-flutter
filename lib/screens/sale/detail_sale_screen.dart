import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:sleepypos/controllers/sale_controller.dart';
import 'package:sleepypos/dto/response_dto.dart';
import 'package:sleepypos/models/sale_model.dart';
import 'package:sleepypos/services/currency_format.dart';
import 'package:sleepypos/widgets/custom_snackbar.dart';
import 'package:sleepypos/widgets/empty_data_card.dart';
import 'package:intl/intl.dart';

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
  String _emptyMessage = 'Data detail transaksi tidak ditemukan';

  @override
  void initState() {
    super.initState();
    _sale = widget.data;
    if (widget.id != null) {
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

  String _formatStatus(String status) {
    if (status.isEmpty) return '-';
    return status[0].toUpperCase() + status.substring(1).toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _sale == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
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
    final int discount = sale.discount ?? 0;
    final int finalTotal = sale.totalPrice - discount;

    return SingleChildScrollView(
      child: Column(
        spacing: 20.0,
        children: [
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14.0),
              side: const BorderSide(width: .8, color: Color(0xFFE8E4E0)),
            ),
            color: const Color(0xFFFFFFFF),
            child: Container(
              padding: const EdgeInsets.all(16.0),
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
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Inter',
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: status == "cancel"
                              ? const Color(0xFFF9D3CF)
                              : status == "draft" || status == "po"
                              ? const Color(0xFF6A3A1F)
                              : const Color(0xFFD0FFE3),
                          borderRadius: BorderRadius.circular(500.0),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18.0,
                            vertical: 8.0,
                          ),
                          child: Text(
                            _formatStatus(sale.status),
                            style: TextStyle(
                              fontSize: 14.0,
                              fontFamily: 'Poppins',
                              color: status == "cancel"
                                  ? const Color(0xFFB42318)
                                  : status == "draft" || status == "po"
                                  ? const Color(0xFFFFFFFF)
                                  : const Color(0xFF177245),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Tanggal transaksi",
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14.0,
                          color: AppTheme.placeholderColor,
                        ),
                      ),
                      Text(
                        DateFormat.MMMMEEEEd(
                          'id_ID',
                        ).format(DateTime.parse(sale.date)),
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14.0,
                          color: AppTheme.blackColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Card Data Pembeli
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14.0),
              side: const BorderSide(width: .8, color: Color(0xFFE8E4E0)),
            ),
            color: const Color(0xFFFFFFFF),
            child: Container(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                spacing: 12.0,
                children: [
                  const Row(
                    children: [
                      Text(
                        "Data pembeli",
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16.0,
                          color: AppTheme.blackColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Nama",
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14.0,
                          color: AppTheme.placeholderColor,
                        ),
                      ),
                      Text(
                        sale.customerName ?? '-',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14.0,
                          color: AppTheme.blackColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Nomor telepon",
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14.0,
                          color: AppTheme.placeholderColor,
                        ),
                      ),
                      Text(
                        sale.customerPhone ?? '-',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14.0,
                          color: AppTheme.blackColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14.0),
              side: const BorderSide(width: .8, color: Color(0xFFE8E4E0)),
            ),
            color: const Color(0xFFFFFFFF),
            child: Container(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                spacing: 12.0,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Detail transaksi",
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16.0,
                          color: AppTheme.blackColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "${items.length} item",
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14.0,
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
                        fontSize: 14.0,
                        color: AppTheme.placeholderColor,
                      ),
                    )
                  else
                    Column(
                      children: List.generate(items.length, (index) {
                        final item = items[index];
                        final String name =
                            item['product']['name']?.toString() ?? '-';
                        final int quantity =
                            int.tryParse(item['quantity']?.toString() ?? '0') ??
                            0;
                        final String productUnit =
                            item['productUnit']?.toString() ?? 'Pcs';
                        final dynamic price = item['unitPrice'] ?? 0;
                        final dynamic subtotal =
                            item['subtotal'] ??
                            (quantity * (int.tryParse(price.toString()) ?? 0));

                        return Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 14.0,
                                    color: AppTheme.blackColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  CurrencyFormat.convertToIdr(subtotal),
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 14.0,
                                    color: AppTheme.blackColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Text(
                                  "$quantity $productUnit × ${CurrencyFormat.convertToIdr(price)}",
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 14.0,
                                    color: AppTheme.placeholderColor,
                                  ),
                                ),
                              ],
                            ),
                            if (index < items.length - 1)
                              const Divider(
                                thickness: 1,
                                color: Color(0xFFE8E4E0),
                              ),
                          ],
                        );
                      }),
                    ),
                ],
              ),
            ),
          ),

          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14.0),
              side: const BorderSide(width: .8, color: Color(0xFFE8E4E0)),
            ),
            color: const Color(0xFFFFFFFF),
            child: Container(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                spacing: 12.0,
                children: [
                  const Row(
                    children: [
                      Text(
                        "Detail pembayaran",
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16.0,
                          color: AppTheme.blackColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Jumlah item",
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14.0,
                          color: AppTheme.placeholderColor,
                        ),
                      ),
                      Text(
                        "${items.length} item",
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14.0,
                          color: AppTheme.blackColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Metode pembayaran",
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14.0,
                          color: AppTheme.placeholderColor,
                        ),
                      ),
                      Text(
                        sale.paymentMethod.toUpperCase(),
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14.0,
                          color: AppTheme.blackColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Total",
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14.0,
                          color: AppTheme.placeholderColor,
                        ),
                      ),
                      Text(
                        CurrencyFormat.convertToIdr(sale.totalPrice),
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14.0,
                          color: AppTheme.blackColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Diskon",
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14.0,
                          color: AppTheme.placeholderColor,
                        ),
                      ),
                      Text(
                        CurrencyFormat.convertToIdr(discount),
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14.0,
                          color: AppTheme.blackColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const Divider(thickness: 1, color: Color(0xFFE8E4E0)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Dibayarkan",
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16.0,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.blackColor,
                        ),
                      ),
                      Text(
                        CurrencyFormat.convertToIdr(
                          finalTotal < 0 ? 0 : finalTotal,
                        ),
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16.0,
                          color: AppTheme.blackColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
