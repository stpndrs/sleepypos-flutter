import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:sleepypos/models/purchase_model.dart';
import 'package:sleepypos/services/currency_format.dart';
import 'package:sleepypos/widgets/buttons/custom_filled_button.dart';

class PurchaseCardItem extends StatelessWidget {
  final PurchaseModel purchase;
  final VoidCallback? onDetail;
  final VoidCallback? onEdit;

  const PurchaseCardItem({
    super.key,
    required this.purchase,
    this.onDetail,
    this.onEdit,
  });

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

  String _formatDate(DateTime d) {
    return '${d.day} ${_months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final isDraft = purchase.status.toLowerCase() == 'draft';
    final badgeBg = isDraft ? const Color(0xFF8B5E3C) : const Color(0xFF1F8F5F);
    final badgeText = isDraft ? 'Draft' : 'Selesai';

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14.0),
        side: const BorderSide(width: .8, color: Color(0xFFE8E4E0)),
      ),
      color: const Color(0xFFFFFFFF),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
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
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.placeholderColor,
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
                    badgeText,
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  purchase.buyerName,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.blackColor,
                    fontFamily: 'Onest',
                  ),
                ),
                Text(
                  _formatDate(purchase.date),
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.placeholderColor,
                    fontFamily: 'Inter',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...purchase.items.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      item.description,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.blackColor,
                        fontFamily: 'Inter',
                      ),
                    ),
                    Text(
                      '${item.quantity}',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.blackColor,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              purchase.notes.isEmpty ? '-' : purchase.notes,
              style: TextStyle(
                fontSize: 13,
                fontStyle: FontStyle.italic,
                color: AppTheme.placeholderColor,
                fontFamily: 'Inter',
              ),
            ),
            const SizedBox(height: 14),
            const Divider(thickness: 1, color: Color(0xFFE8E4E0)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total harga',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.blackColor,
                    fontFamily: 'Onest',
                  ),
                ),
                Text(
                  CurrencyFormat.convertToIdr(purchase.total),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.blackColor,
                    fontFamily: 'Onest',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              purchase.paymentProof == null || purchase.paymentProof!.isEmpty
                  ? 'Belum ada bukti pembayaran'
                  : 'Bukti pembayaran tersedia',
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.placeholderColor,
                fontFamily: 'Inter',
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomFilledButton(
                  label: 'Detail transaksi',
                  onPressed: onDetail,
                ),
                CustomFilledButton(
                  label: 'Edit transaksi',
                  type: ButtonType.bordered,
                  onPressed: onEdit,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
