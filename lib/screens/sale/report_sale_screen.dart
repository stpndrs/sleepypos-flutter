import 'dart:async';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:sleepypos/dto/response_dto.dart';
import 'package:sleepypos/models/sale_model.dart';
import 'package:sleepypos/widgets/custom_snackbar.dart';
import 'package:sleepypos/widgets/empty_data_card.dart';
import 'package:sleepypos/services/currency_format.dart';
import 'package:sleepypos/widgets/custom_text_field.dart';
import 'package:sleepypos/widgets/custom_date_picker.dart';
import 'package:sleepypos/controllers/sale_controller.dart';
import 'package:sleepypos/widgets/custom_dropdown_menu_item.dart';
import 'package:sleepypos/widgets/buttons/custom_filled_button.dart';


class ReportSaleScreen extends StatefulWidget {
  const ReportSaleScreen({super.key});

  @override
  State<ReportSaleScreen> createState() => _ReportSaleScreenState();
}

class _ReportSaleScreenState extends State<ReportSaleScreen> {
  final _searchController = TextEditingController();
  Timer? _searchDebounce;

  DateTime? _startDate;
  DateTime? _endDate;
  String _selectedStatus = 'all';

  final List<Map<String, String>> _statusOptions = const [
    {'value': 'all', 'label': 'Semua status'},
    {'value': 'paid', 'label': 'Selesai'},
    {'value': 'draft', 'label': 'Draft'},
    {'value': 'po', 'label': 'Pre Order'},
    {'value': 'cancel', 'label': 'Dibatalkan'},
  ];

  bool _isLoading = true;
  String _emptyMessage = 'Data laporan penjualan tidak tersedia';

  List<SaleModel> _allSales = [];
  List<SaleModel> _filteredSales = [];

  @override
  void initState() {
    super.initState();
    _getData();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  DateTime get _todayEnd {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, 23, 59, 59);
  }

  DateTime _safeStartMaxDate() {
    if (_endDate == null) return _todayEnd;
    final initial = _startDate ?? DateTime.now();
    return _endDate!.isBefore(initial) ? _todayEnd : _endDate!;
  }

  void _applyStatusFilter() {
    if (_selectedStatus == 'all') {
      _filteredSales = List<SaleModel>.from(_allSales);
    } else {
      _filteredSales = _allSales
          .where((sale) => sale.status.toLowerCase() == _selectedStatus)
          .toList();
    }
  }

  void _onSearchChanged(String _) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), _getData);
  }

  Future<void> _getData() async {
    setState(() => _isLoading = true);

    try {
      final ResponseDto response = await SaleController.getSalesReport(
        search: _searchController.text.trim(),
        startDate: _startDate,
        endDate: _endDate,
      );

      if (!mounted) return;

      if (response.success && response.data != null) {
        final List<dynamic> items = response.data!['items'] ?? [];
        final parsedSales = items
            .map((item) => SaleModel.fromJson(item as Map<String, dynamic>))
            .toList()
          ..sort((a, b) {
            final dateA =
                DateTime.tryParse(a.date) ??
                DateTime.fromMillisecondsSinceEpoch(0);
            final dateB =
                DateTime.tryParse(b.date) ??
                DateTime.fromMillisecondsSinceEpoch(0);
            return dateB.compareTo(dateA);
          });
        setState(() {
          _allSales = parsedSales;
          _applyStatusFilter();
          _emptyMessage = 'Data laporan penjualan tidak tersedia';
          _isLoading = false;
        });
      } else {
        setState(() {
          _allSales = [];
          _filteredSales = [];
          _emptyMessage = response.message;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint(e.toString());
      if (!mounted) return;
      setState(() {
        _allSales = [];
        _filteredSales = [];
        _emptyMessage = 'Gagal memuat data laporan penjualan';
        _isLoading = false;
      });
    }
  }

  void _export(String format) {
    CustomSnackbar.info(context, 'Export $format belum tersedia');
  }

  String _formatDate(String rawDate) {
    final parsed = DateTime.tryParse(rawDate);
    if (parsed == null) return rawDate;
    return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(parsed.toLocal());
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

  String _formatPaymentMethod(String method) {
    switch (method.toLowerCase()) {
      case 'cash':
        return 'Cash';
      case 'transfer':
        return 'Transfer bank';
      case 'qris':
        return 'QRIS';
      default:
        return method.isEmpty ? '-' : method;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              children: [
                Expanded(
                  child: CustomDatePicker(
                    controller: _startDate,
                    label: "Tanggal awal",
                    maxDate: _safeStartMaxDate(),
                    onPressed: (data) {
                      final picked = DateTime(data.year, data.month, data.day);
                      setState(() {
                        _startDate = picked;
                        if (_endDate != null && picked.isAfter(_endDate!)) {
                          _endDate = DateTime(
                            picked.year,
                            picked.month,
                            picked.day,
                            23,
                            59,
                            59,
                          );
                        }
                      });
                      _getData();
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CustomDatePicker(
                    controller: _endDate,
                    label: "Tanggal akhir",
                    minDate: _startDate,
                    maxDate: _todayEnd,
                    onPressed: (data) {
                      setState(() {
                        _endDate = DateTime(
                          data.year,
                          data.month,
                          data.day,
                          23,
                          59,
                          59,
                        );
                      });
                      _getData();
                    },
                  ),
                ),
              ],
            ),
            if (_startDate != null || _endDate != null)
              TextButton(
                onPressed: () {
                  setState(() {
                    _startDate = null;
                    _endDate = null;
                  });
                  _getData();
                },
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.primaryColor,
                  padding: const EdgeInsets.only(top: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  "Reset tanggal",
                  style: TextStyle(fontFamily: 'Inter', fontSize: 12),
                ),
              ),
          ],
        ),
        CustomTextField(
          controller: _searchController,
          label: "Cari transaksi",
          hintText: "Kode transaksi atau nama pembeli",
          keyboardType: TextInputType.text,
          onChanged: _onSearchChanged,
        ),
        CustomDropdownMenuItem(
          label: "Status transaksi",
          hintText: "Pilih status",
          items: _statusOptions,
          selectedValue: _selectedStatus,
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _selectedStatus = value;
                _applyStatusFilter();
              });
            }
          },
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              flex: 5,
              child: CustomFilledButton(
                label: 'Export Excel',
                onPressed: () => _export('Excel'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 5,
              child: CustomFilledButton(
                label: 'Export PDF',
                onPressed: () => _export('PDF'),
              ),
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Hasil laporan",
              style: TextStyle(
                color: AppTheme.blackColor,
                fontFamily: 'Sora',
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            Row(
              children: [
                Text(
                  "${_filteredSales.length} transaksi",
                  style: const TextStyle(
                    color: AppTheme.placeholderColor,
                    fontFamily: 'Sora',
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: _getData,
                  borderRadius: BorderRadius.circular(20),
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.refresh,
                      size: 18,
                      color: AppTheme.placeholderColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        if (_isLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: CircularProgressIndicator(),
            ),
          )
        else if (_filteredSales.isEmpty)
          EmptyDataCard(message: _emptyMessage)
        else
          Column(
            spacing: 12,
            children: _filteredSales.map((sale) {
              final status = sale.status.toLowerCase();
              final Color badgeBg = status == 'cancel'
                  ? const Color(0xFFFEF3F2)
                  : (status == 'draft' || status == 'po')
                  ? const Color(0xFF6A3A1F)
                  : const Color(0xFFECFDF3);
              final Color badgeTextColor = status == 'cancel'
                  ? const Color(0xFFB42318)
                  : (status == 'draft' || status == 'po')
                  ? Colors.white
                  : const Color(0xFF177245);

              final customerLabel =
                  (sale.customerName != null &&
                      sale.customerName!.trim().isNotEmpty)
                  ? sale.customerName!
                  : 'Umum';
              final details = sale.saleDetails ?? [];

              return InkWell(
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    '/sales/detail',
                    arguments: sale.id,
                  );
                },
                borderRadius: BorderRadius.circular(14),
                child: Card(
                  elevation: 0,
                  margin: EdgeInsets.zero,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(
                      width: 0.8,
                      color: Color(0xFFE8E4E0),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              sale.code,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.blackColor,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: badgeBg,
                                borderRadius: BorderRadius.circular(500),
                              ),
                              child: Text(
                                _formatStatusLabel(sale.status),
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: badgeTextColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                customerLabel,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.blackColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _formatDate(sale.date),
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 11,
                                color: AppTheme.placeholderColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Metode: ${_formatPaymentMethod(sale.paymentMethod)} • ${details.length} jenis produk",
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11,
                            color: AppTheme.placeholderColor,
                          ),
                        ),
                        if (details.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Column(
                            spacing: 4,
                            children: details.map((d) {
                              final name =
                                  d['product']?['name']?.toString() ?? 'Produk';
                              final qty = d['quantity']?.toString() ?? '0';
                              final unit = d['productUnit']?.toString() ?? '';
                              return Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      name,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 12,
                                        color: AppTheme.blackColor,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    "$qty $unit".trim(),
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 12,
                                      color: AppTheme.blackColor,
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        ],
                        const SizedBox(height: 12),
                        const Divider(
                          thickness: 1,
                          height: 1,
                          color: Color(0xFFE8E4E0),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              (sale.discount != null && sale.discount! > 0)
                                  ? "Total (Diskon ${CurrencyFormat.convertToIdr(sale.discount!)})"
                                  : "Total harga",
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                color: AppTheme.placeholderColor,
                              ),
                            ),
                            Text(
                              CurrencyFormat.convertToIdr(sale.totalPrice),
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.blackColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }
}