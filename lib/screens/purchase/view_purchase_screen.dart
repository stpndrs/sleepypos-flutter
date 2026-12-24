import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:sleepypos/controllers/purchase_controller.dart';
import 'package:sleepypos/models/purchase_model.dart';
import 'package:sleepypos/widgets/buttons/custom_filled_button.dart';
import 'package:sleepypos/widgets/custom_snackbar.dart';
import 'package:sleepypos/widgets/custom_text_field.dart';
import 'package:sleepypos/widgets/empty_data_card.dart';
import 'package:sleepypos/widgets/purchase_card_item.dart';

class ViewPurchaseScreen extends StatefulWidget {
  const ViewPurchaseScreen({super.key});

  @override
  State<ViewPurchaseScreen> createState() => _ViewPurchaseScreenState();
}

class _ViewPurchaseScreenState extends State<ViewPurchaseScreen> {
  final _searchController = TextEditingController();
  String _statusFilter = 'semua';
  bool _isLoading = true;
  String _emptyMessage = 'Data pembelian tidak tersedia';
  List<PurchaseModel> _purchases = [];

  @override
  void initState() {
    super.initState();
    _getData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<PurchaseModel> get _filteredPurchases {
    return _purchases.where((p) {
      final matchStatus =
          _statusFilter == 'semua' || p.status.toLowerCase() == _statusFilter;
      return matchStatus;
    }).toList();
  }

  Future<void> _getData() async {
    setState(() => _isLoading = true);
    try {
      final res = await PurchaseController.getPurchases(
        search: _searchController.text,
      );
      if (!mounted) return;
      if (res.success && res.data != null) {
        final items = res.data!['items'] ?? [];
        setState(() {
          _purchases = (items as List)
              .map((e) => PurchaseModel.fromJson(e as Map<String, dynamic>))
              .toList();
          _emptyMessage = 'Data pembelian tidak tersedia';
          _isLoading = false;
        });
      } else {
        setState(() {
          _purchases = [];
          _emptyMessage = res.message;
          _isLoading = false;
        });
        CustomSnackbar.danger(context, res.message);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _purchases = [];
        _emptyMessage = 'Gagal memuat data pembelian';
        _isLoading = false;
      });
    }
  }

  Future<void> _refresh() async {
    await _getData();
  }

  Widget _buildStatusChip(String value, String label) {
    final selected = _statusFilter == value;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => setState(() => _statusFilter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFF0E6) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? const Color(0xFFFFD4BA) : const Color(0xFFE0E0E0),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: selected ? const Color(0xFFA43D00) : AppTheme.blackColor,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final purchases = _filteredPurchases;

    return Scrollbar(
      thickness: 2,
      child: RefreshIndicator(
        onRefresh: _refresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              spacing: 20.0,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                CustomTextField(
                  controller: _searchController,
                  label: 'Cari transaksi',
                  hintText: 'Nama atau kode transaksi',
                  keyboardType: TextInputType.text,
                  onChanged: (_) => _getData(),
                ),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _buildStatusChip('semua', 'Semua'),
                    _buildStatusChip('draft', 'Draft'),
                    _buildStatusChip('selesai', 'Selesai'),
                  ],
                ),
                CustomFilledButton(
                  label: 'Tambah pembelian',
                  btnWidth: 'full',
                  onPressed: () async {
                    final result = await Navigator.pushNamed(
                      context,
                      '/purchases/create',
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
                      'Daftar transaksi',
                      style: TextStyle(
                        color: AppTheme.blackColor,
                        fontFamily: 'Sora',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${purchases.length} transaksi',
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
                else if (purchases.isEmpty)
                  EmptyDataCard(message: _emptyMessage)
                else
                  Column(
                    spacing: 12.0,
                    children: purchases.map((purchase) {
                      return PurchaseCardItem(
                        purchase: purchase,
                        onDetail: () {
                          Navigator.pushNamed(
                            context,
                            '/purchases/detail',
                            arguments: purchase,
                          );
                        },
                        onEdit: () async {
                          final result = await Navigator.pushNamed(
                            context,
                            '/purchases/edit',
                            arguments: purchase,
                          );
                          if (result == true) {
                            _getData();
                          }
                        },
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
