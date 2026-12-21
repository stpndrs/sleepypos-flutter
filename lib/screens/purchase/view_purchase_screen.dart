import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:sleepypos/models/purchase_model.dart';
import 'package:sleepypos/widgets/buttons/custom_filled_button.dart';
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
  bool _isLoading = false;

  // shortcut: data mock lokal, ganti dengan PurchaseController saat backend siap
  final List<PurchaseModel> _purchases = [
    PurchaseModel(
      id: '1',
      code: 'E0001',
      buyerName: 'Budiman',
      date: DateTime(2026, 9, 10),
      notes: 'Ini contoh catatan',
      status: 'draft',
      items: [
        PurchaseItemModel(
          description: 'Tepung',
          price: 25000,
          quantity: 1,
          unit: 'kg',
        ),
        PurchaseItemModel(
          description: 'Gula',
          price: 25000,
          quantity: 1,
          unit: 'kg',
        ),
      ],
    ),
    PurchaseModel(
      id: '2',
      code: 'E0002',
      buyerName: 'Budiman',
      date: DateTime(2026, 9, 10),
      notes: 'Yang ini enak fiks',
      status: 'selesai',
      paymentMethod: 'Transfer',
      items: [
        PurchaseItemModel(
          description: 'Tepung',
          price: 25000,
          quantity: 1,
          unit: 'kg',
        ),
        PurchaseItemModel(
          description: 'Gula',
          price: 25000,
          quantity: 1,
          unit: 'kg',
        ),
      ],
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<PurchaseModel> get _filteredPurchases {
    final q = _searchController.text.trim().toLowerCase();
    return _purchases.where((p) {
      final matchQuery = q.isEmpty ||
          p.code.toLowerCase().contains(q) ||
          p.buyerName.toLowerCase().contains(q);
      final matchStatus =
          _statusFilter == 'semua' || p.status.toLowerCase() == _statusFilter;
      return matchQuery && matchStatus;
    }).toList();
  }

  Future<void> _refresh() async {
    setState(() => _isLoading = true);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    setState(() => _isLoading = false);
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
                  onChanged: (_) => setState(() {}),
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
                    if (result == true && mounted) {
                      setState(() {});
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
                  const EmptyDataCard(message: 'Data pembelian tidak tersedia')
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
                          if (result == true && mounted) {
                            setState(() {});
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
