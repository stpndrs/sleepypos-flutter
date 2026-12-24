import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:sleepypos/controllers/purchase_controller.dart';
import 'package:sleepypos/models/purchase_model.dart';
import 'package:sleepypos/services/currency_format.dart';
import 'package:sleepypos/widgets/buttons/custom_filled_button.dart';
import 'package:sleepypos/widgets/custom_dropdown_menu_item.dart';
import 'package:sleepypos/widgets/custom_snackbar.dart';
import 'package:sleepypos/widgets/custom_text_field.dart';
import 'package:sleepypos/widgets/empty_data_card.dart';

class ReportPurchaseScreen extends StatefulWidget {
  const ReportPurchaseScreen({super.key});

  @override
  State<ReportPurchaseScreen> createState() => _ReportPurchaseScreenState();
}

class _ReportPurchaseScreenState extends State<ReportPurchaseScreen> {
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();
  final _searchController = TextEditingController();
  String? _status;
  bool _isLoading = true;
  List<PurchaseModel> _purchases = [];

  final _statusOptions = const [
    {'value': '', 'label': 'Semua status'},
    {'value': 'draft', 'label': 'Draft'},
    {'value': 'selesai', 'label': 'Selesai'},
  ];

  @override
  void initState() {
    super.initState();
    _getData();
  }

  @override
  void dispose() {
    _startDateController.dispose();
    _endDateController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    final dd = picked.day.toString().padLeft(2, '0');
    final mm = picked.month.toString().padLeft(2, '0');
    setState(() {
      controller.text = '$dd/$mm/${picked.year}';
    });
  }

  DateTime? _parseDate(String value) {
    final parts = value.split('/');
    if (parts.length != 3) return null;
    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;
    return DateTime(year, month, day);
  }

  List<PurchaseModel> get _filtered {
    final q = _searchController.text.trim().toLowerCase();
    final start = _parseDate(_startDateController.text.trim());
    final end = _parseDate(_endDateController.text.trim());
    return _purchases.where((p) {
      final matchQuery = q.isEmpty ||
          p.buyerName.toLowerCase().contains(q) ||
          p.notes.toLowerCase().contains(q) ||
          p.code.toLowerCase().contains(q) ||
          p.items.any((i) => i.description.toLowerCase().contains(q));
      final matchStatus =
          _status == null || _status!.isEmpty || p.status == _status;
      final purchaseDate = DateTime(p.date.year, p.date.month, p.date.day);
      final matchStart = start == null || !purchaseDate.isBefore(start);
      final matchEnd = end == null || !purchaseDate.isAfter(end);
      return matchQuery && matchStatus && matchStart && matchEnd;
    }).toList();
  }

  Future<void> _getData() async {
    setState(() => _isLoading = true);
    final res = await PurchaseController.getPurchases(
      search: _searchController.text,
      limit: 100,
    );
    if (!mounted) return;
    if (res.success && res.data != null) {
      final items = res.data!['items'] ?? [];
      setState(() {
        _purchases = (items as List)
            .map((e) => PurchaseModel.fromJson(e as Map<String, dynamic>))
            .toList();
        _isLoading = false;
      });
    } else {
      setState(() {
        _purchases = [];
        _isLoading = false;
      });
      CustomSnackbar.danger(context, res.message);
    }
  }

  void _export(String format) {
    CustomSnackbar.info(context, 'Export $format belum tersedia');
  }

  @override
  Widget build(BuildContext context) {
    final results = _filtered;

    return Scrollbar(
      thickness: 2,
      child: RefreshIndicator(
        onRefresh: _getData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              spacing: 20,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: _startDateController,
                        label: 'Tanggal awal',
                        hintText: 'dd/mm/yyyy',
                        isReadonly: true,
                        onTap: () => _pickDate(_startDateController),
                        keyboardType: TextInputType.datetime,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        controller: _endDateController,
                        label: 'Tanggal akhir',
                        hintText: 'dd/mm/yyyy',
                        isReadonly: true,
                        onTap: () => _pickDate(_endDateController),
                        keyboardType: TextInputType.datetime,
                      ),
                    ),
                  ],
                ),
                CustomTextField(
                  controller: _searchController,
                  label: 'Cari pembelian',
                  hintText: 'Keterangan atau nama pembeli',
                  keyboardType: TextInputType.text,
                  onChanged: (_) => _getData(),
                ),
                CustomDropdownMenuItem(
                  items: _statusOptions,
                  label: 'Status transaksi',
                  hintText: 'Semua status',
                  selectedValue: _status,
                  onChanged: (value) => setState(() => _status = value),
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
                    Text(
                      'Hasil laporan',
                      style: TextStyle(
                        color: AppTheme.blackColor,
                        fontFamily: 'Sora',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${results.length} transaksi',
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
                else if (results.isEmpty)
                  const EmptyDataCard(message: 'Data laporan tidak tersedia')
                else
                  Column(
                    spacing: 12,
                    children: results.map((p) {
                      final isDraft = p.status.toLowerCase() == 'draft';
                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: const BorderSide(
                            width: .8,
                            color: Color(0xFFE8E4E0),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    p.code,
                                    style: TextStyle(
                                      fontFamily: 'Sora',
                                      fontSize: 14,
                                      color: AppTheme.placeholderColor,
                                    ),
                                  ),
                                  Text(
                                    '${p.date.day}/${p.date.month}/${p.date.year}',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 12,
                                      color: AppTheme.placeholderColor,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    p.buyerName,
                                    style: TextStyle(
                                      fontFamily: 'Onest',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.blackColor,
                                    ),
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: isDraft
                                          ? const Color(0xFF8B5E3C)
                                          : const Color(0xFF1F8F5F),
                                      borderRadius: BorderRadius.circular(500),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 5,
                                    ),
                                    child: Text(
                                      isDraft ? 'Draft' : 'Selesai',
                                      style: const TextStyle(
                                        fontFamily: 'Sora',
                                        fontSize: 11,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                p.notes.isEmpty ? '-' : p.notes,
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 13,
                                  fontStyle: FontStyle.italic,
                                  color: AppTheme.placeholderColor,
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Divider(
                                thickness: 1,
                                color: Color(0xFFE8E4E0),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Total harga',
                                    style: TextStyle(
                                      fontFamily: 'Onest',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.blackColor,
                                    ),
                                  ),
                                  Text(
                                    CurrencyFormat.convertToIdr(p.total),
                                    style: TextStyle(
                                      fontFamily: 'Onest',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.blackColor,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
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
