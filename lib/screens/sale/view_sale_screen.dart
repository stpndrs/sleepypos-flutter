import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:sleepypos/controllers/sale_controller.dart';
import 'package:sleepypos/dto/response_dto.dart';
import 'package:sleepypos/models/sale_model.dart';
import 'package:sleepypos/widgets/buttons/custom_filled_button.dart';
import 'package:sleepypos/widgets/custom_category_filters.dart';
import 'package:sleepypos/widgets/custom_date_picker.dart';
import 'package:sleepypos/widgets/custom_text_field.dart';
import 'package:sleepypos/widgets/empty_data_card.dart';
import 'package:sleepypos/widgets/sale_card_item.dart';

class ViewSaleScreen extends StatefulWidget {
  const ViewSaleScreen({super.key});

  @override
  State<ViewSaleScreen> createState() => _ViewSaleScreenState();
}

class _ViewSaleScreenState extends State<ViewSaleScreen> {
  final _searchController = TextEditingController();
  DateTime? _startDate =
      null; // diisi ketika fetching data (mengambil tgl terendah)
  DateTime? _endDate =
      null; // diisi ketika fetching data (mengambil tgl tertinggi)
  String _selectedStatusFilter = 'all';
  final List<Map<String, String>> _categoryFilterItems = [
    {
      'value': 'all',
      'label': 'Semua',
      'total': '0',
    }, // total diisi ketika fetching data
    {'value': 'po', 'label': 'Pre Order', 'total': '0'},
    {'value': 'draft', 'label': 'Draft', 'total': '0'},
    {'value': 'paid', 'label': 'Dibayarkan', 'total': '0'},
    {'value': 'cancel', 'label': 'Dibatalkan', 'total': '0'},
  ];
  bool _isLoading = true;
  String _emptyMessage = 'Data riwayat penjualan tidak tersedia';

  List<SaleModel> _sales = [];

  @override
  void initState() {
    super.initState();
    _getData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _startDate = null;
    _endDate = null;
    _selectedStatusFilter = 'all';
  }

  Future<void> _getData() async {
    setState(() {
      _isLoading = false;
    });

    try {
      final ResponseDto response = await SaleController.getSales(
        search: _searchController.text,
        startDate: _startDate,
        endDate: _endDate,
      );

      if (!mounted) return;

      if (response.success && response.data != null) {
        final List<dynamic> items = response.data!['items'] ?? [];
        setState(() {
          _sales = items
              .map((item) => SaleModel.fromJson(item as Map<String, dynamic>))
              .toList();

          // set count ke status
          for (var category in _categoryFilterItems) {
            final value = category['value'];

            final total = value == 'all'
                ? _sales.length
                : _sales.where((sale) => sale.status == value).length;

            category['total'] = total.toString();
          }

          // filter data per status
          if (_selectedStatusFilter != 'all') {
            _sales = _sales
                .where((sale) => sale.status == _selectedStatusFilter)
                .toList();
          }

          _emptyMessage = 'Data riwayat penjualan tidak tersedia';
          _isLoading = false;
        });
      } else {
        setState(() {
          _sales = [];
          _emptyMessage = response.message;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _sales = [];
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
              spacing: 20.0,
              children: <Widget>[
                CustomTextField(
                  controller: _searchController,
                  label: "Cari transaksi",
                  keyboardType: TextInputType.text,
                  hintText: "Kode transaksi atau nama pembeli",
                  onChanged: (_) => _getData(),
                ),
                Row(
                  children: [
                    Expanded(
                      child: CustomDatePicker(
                        controller: _startDate,
                        label: "Tanggal awal",
                        // minDate:
                        // maxDate:
                        onPressed: (data) => {
                          setState(() {
                            _startDate = data;
                          }),
                        },
                      ),
                    ),
                    const SizedBox(width: 10.0),
                    Expanded(
                      child: CustomDatePicker(
                        controller: _endDate,
                        label: "Tanggal akhir",
                        // minDate:
                        // maxDate:
                        onPressed: (data) => {
                          setState(() {
                            _endDate = data;
                          }),
                        },
                      ),
                    ),
                  ],
                ),
                CustomCategoryFilters(
                  items: _categoryFilterItems,
                  onTap: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedStatusFilter = value;
                      });
                      _getData();
                    }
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Daftar transaksi",
                      style: TextStyle(
                        color: AppTheme.blackColor,
                        fontFamily: 'Sora',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      "${_sales.length} transaksi",
                      style: TextStyle(
                        color: AppTheme.placeholderColor,
                        fontFamily: 'Sora',
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: CircularProgressIndicator(),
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
                        customerName: sale.customerName ?? "-",
                        date: sale.date,
                        price: sale.totalPrice,
                        status: sale.status,
                        details: sale.saleDetails!,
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
