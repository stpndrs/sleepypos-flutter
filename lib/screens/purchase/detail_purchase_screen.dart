import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:sleepypos/controllers/purchase_controller.dart';
import 'package:sleepypos/models/purchase_model.dart';
import 'package:sleepypos/services/currency_format.dart';
import 'package:sleepypos/widgets/buttons/custom_filled_button.dart';
import 'package:sleepypos/widgets/custom_snackbar.dart';
import 'package:sleepypos/widgets/image_dialog.dart';

class DetailPurchaseScreen extends StatefulWidget {
  final PurchaseModel purchase;
  const DetailPurchaseScreen({super.key, required this.purchase});

  @override
  State<DetailPurchaseScreen> createState() => _DetailPurchaseScreenState();
}

class _DetailPurchaseScreenState extends State<DetailPurchaseScreen> {
  late PurchaseModel _purchase;
  bool _isLoading = true;

  static const _months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  @override
  void initState() {
    super.initState();
    _purchase = widget.purchase;
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final res = await PurchaseController.getPurchase(id: widget.purchase.id);
    if (!mounted) return;
    if (res.success && res.data != null) {
      final items = res.data!['items'];
      if (items is Map<String, dynamic>) {
        setState(() {
          _purchase = PurchaseModel.fromJson(items);
          _isLoading = false;
        });
        return;
      }
    }
    setState(() => _isLoading = false);
    if (!res.success) {
      CustomSnackbar.danger(context, res.message);
    }
  }

  String _formatDate(DateTime d) {
    return '${d.day} ${_months[d.month - 1]} ${d.year}';
  }

  String _capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Onest',
              fontSize: 14,
              color: AppTheme.placeholderColor,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: 'Onest',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.blackColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required String trailing,
    required Widget content,
  }) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(width: .8, color: Color(0xFFE8E4E0)),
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
                  title,
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.blackColor,
                  ),
                ),
                Text(
                  trailing,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: AppTheme.placeholderColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            content,
          ],
        ),
      ),
    );
  }

  void _showImage(BuildContext context, String? path, String caption) {
    if (path == null || path.isEmpty) {
      CustomSnackbar.danger(context, 'Gambar tidak tersedia');
      return;
    }
    showDialog(
      context: context,
      builder: (_) => ImageDialog(imageUrl: path, caption: caption),
    );
  }

  @override
  Widget build(BuildContext context) {
    final purchase = _purchase;
    final isDraft = purchase.status.toLowerCase() == 'draft';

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
          'Detail pembelian',
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 20,
            color: AppTheme.blackColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  spacing: 16,
                  children: [
                    Card(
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  purchase.code,
                                  style: TextStyle(
                                    fontFamily: 'Sora',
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
                                    horizontal: 16,
                                    vertical: 6,
                                  ),
                                  child: Text(
                                    isDraft ? 'Draft' : 'Selesai',
                                    style: const TextStyle(
                                      fontFamily: 'Sora',
                                      fontSize: 12,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            _infoRow('Tanggal pembelian', _formatDate(purchase.date)),
                            _infoRow('Dibeli oleh', purchase.buyerName.isEmpty ? '-' : purchase.buyerName),
                          ],
                        ),
                      ),
                    ),
                    _sectionCard(
                      title: 'Detail transaksi',
                      trailing: '${purchase.itemCount} item',
                      content: Column(
                        children: [
                          ...List.generate(purchase.itemCount, (index) {
                            final item = purchase.items[index];
                            return Padding(
                              padding: EdgeInsets.only(
                                bottom: index == purchase.itemCount - 1 ? 0 : 16,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.description,
                                          style: TextStyle(
                                            fontFamily: 'Onest',
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: AppTheme.blackColor,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        CurrencyFormat.convertToIdr(item.subtotal),
                                        style: TextStyle(
                                          fontFamily: 'Onest',
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.blackColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${item.quantity} ${_capitalize(item.unit)} × ${CurrencyFormat.convertToIdr(item.price)}',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 13,
                                      color: AppTheme.placeholderColor,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  SizedBox(
                                    width: double.infinity,
                                    child: CustomFilledButton(
                                      label: 'Lihat gambar',
                                      type: ButtonType.bordered,
                                      onPressed: () => _showImage(
                                        context,
                                        item.image,
                                        item.description,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    _sectionCard(
                      title: 'Detail pembayaran',
                      trailing: '',
                      content: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _infoRow('Jumlah item', '${purchase.itemCount} item'),
                          _infoRow('Total', CurrencyFormat.convertToIdr(purchase.total)),
                          _infoRow('Catatan', purchase.notes.isEmpty ? '-' : purchase.notes),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Bukti pembayaran',
                                style: TextStyle(
                                  fontFamily: 'Onest',
                                  fontSize: 14,
                                  color: AppTheme.placeholderColor,
                                ),
                              ),
                              CustomFilledButton(
                                label: 'Lihat bukti',
                                type: ButtonType.bordered,
                                onPressed: () => _showImage(
                                  context,
                                  purchase.paymentProof,
                                  purchase.code,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
