import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:sleepypos/dto/response_dto.dart';
import 'package:sleepypos/models/sale_model.dart';
import 'package:sleepypos/widgets/sale_card_item.dart';
import 'package:sleepypos/widgets/empty_data_card.dart';
import 'package:sleepypos/widgets/custom_text_field.dart';
import 'package:sleepypos/widgets/custom_date_picker.dart';
import 'package:sleepypos/controllers/sale_controller.dart';
import 'package:sleepypos/widgets/custom_category_filters.dart';
import 'package:sleepypos/widgets/buttons/custom_filled_button.dart';


class ViewSaleScreen extends StatefulWidget {
  const ViewSaleScreen({super.key});

  @override
  State<ViewSaleScreen> createState() => _ViewSaleScreenState();
}

class _ViewSaleScreenState extends State<ViewSaleScreen> {
  final _searchController = TextEditingController();
  Timer? _searchDebounce;

  DateTime? _startDate;
  DateTime? _endDate;
  String _selectedStatusFilter = 'all';

  final List<Map<String, String>> _categoryFilterItems = [
    {'value': 'all', 'label': 'Semua', 'total': '0'},
    {'value': 'po', 'label': 'Pre Order', 'total': '0'},
    {'value': 'draft', 'label': 'Draft', 'total': '0'},
    {'value': 'paid', 'label': 'Selesai', 'total': '0'},
    {'value': 'cancel', 'label': 'Dibatalkan', 'total': '0'},
  ];

  bool _isLoading = true;
  String _emptyMessage = 'Data riwayat penjualan tidak tersedia';

  List<SaleModel> _allSales = [];
  List<SaleModel> _sales = [];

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
    for (final category in _categoryFilterItems) {
      final value = category['value'];
      final total = value == 'all'
          ? _allSales.length
          : _allSales
                .where((sale) => sale.status.toLowerCase() == value)
                .length;
      category['total'] = total.toString();
    }

    if (_selectedStatusFilter == 'all') {
      _sales = List<SaleModel>.from(_allSales);
    } else {
      _sales = _allSales
          .where((sale) => sale.status.toLowerCase() == _selectedStatusFilter)
          .toList();
    }
  }

  void _onSearchChanged(String _) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), _getData);
  }

  Future<void> _getData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final ResponseDto response = await SaleController.getSales(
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
          _emptyMessage = 'Data riwayat penjualan tidak tersedia';
          _isLoading = false;
        });
      }
      else {
        setState(() {
          _allSales = [];
          _sales = [];
          _applyStatusFilter();
          _emptyMessage = response.message;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _allSales = [];
        _sales = [];
        _applyStatusFilter();
        _emptyMessage = 'Gagal memuat data riwayat penjualan';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      thickness: 2,
      child: RefreshIndicator(
        onRefresh: _getData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16.0,
              children: <Widget>[
                CustomTextField(
                  controller: _searchController,
                  label: "Cari transaksi",
                  keyboardType: TextInputType.text,
                  hintText: "Kode transaksi atau nama pembeli",
                  onChanged: _onSearchChanged,
                ),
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
                              final picked = DateTime(
                                data.year,
                                data.month,
                                data.day,
                              );
                              setState(() {
                                _startDate = picked;
                                if (_endDate != null &&
                                    picked.isAfter(_endDate!)) {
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
                        const SizedBox(width: 10.0),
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
                CustomCategoryFilters(
                  items: _categoryFilterItems,
                  onTap: (value) {
                    setState(() {
                      _selectedStatusFilter = value;
                      _applyStatusFilter();
                    });
                  },
                  selectedValue: _selectedStatusFilter,
                ),
                CustomFilledButton(
                  label: "Tambah transaksi",
                  btnWidth: "full",
                  onPressed: () async {
                    final result = await Navigator.pushNamed(
                      context,
                      '/sales/create',
                    );
                    if (result == true) {
                      _getData();
                    }
                  },
                ),
                CustomFilledButton(
                  label: "Laporan penjualan",
                  btnWidth: "full",
                  type: ButtonType.bordered,
                  onPressed: () {
                    Navigator.pushNamed(context, '/sales/report');
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Daftar transaksi",
                      style: TextStyle(
                        color: AppTheme.blackColor,
                        fontFamily: 'Inter',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      "${_sales.length} transaksi",
                      style: const TextStyle(
                        color: AppTheme.placeholderColor,
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                      ),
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
                else if (_sales.isEmpty)
                  EmptyDataCard(message: _emptyMessage)
                else
                  Column(
                    spacing: 12.0,
                    children: _sales.map((sale) {
                      return SaleCardItem(
                        id: sale.id,
                        code: sale.code,
                        customerName:
                            (sale.customerName != null &&
                                sale.customerName!.trim().isNotEmpty)
                            ? sale.customerName!
                            : "-",
                        date: sale.date,
                        price: sale.totalPrice,
                        status: sale.status,
                        details: sale.saleDetails ?? [],
                        onRefresh: _getData,
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}