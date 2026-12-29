import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:sleepypos/models/sale_model.dart';
import 'package:sleepypos/services/currency_format.dart';

class SaleStatusBadgeStyle {
  final String label;
  final String subtitlePrefix;
  final Color bgColor;
  final Color textColor;

  const SaleStatusBadgeStyle({
    required this.label,
    required this.subtitlePrefix,
    required this.bgColor,
    required this.textColor,
  });
}

// Table-driven lookup berdasarkan enum SaleStatus di sale_model.dart
const Map<SaleStatus, SaleStatusBadgeStyle> _saleStatusStyleMap = {
  SaleStatus.paid: SaleStatusBadgeStyle(
    label: 'Lunas',
    subtitlePrefix: 'Penjualan',
    bgColor: Color(0xFFE2F1EC),
    textColor: Color(0xFF1A845C),
  ),
  SaleStatus.draft: SaleStatusBadgeStyle(
    label: 'Draft',
    subtitlePrefix: 'Draft',
    bgColor: Color(0xFFF3F1EE),
    textColor: AppTheme.placeholderColor,
  ),
  SaleStatus.po: SaleStatusBadgeStyle(
    label: 'PO',
    subtitlePrefix: 'Pre-Order',
    bgColor: Color(0xFFFDEEE5),
    textColor: Color(0xFFC9530A),
  ),
  SaleStatus.cancel: SaleStatusBadgeStyle(
    label: 'Batal',
    subtitlePrefix: 'Dibatalkan',
    bgColor: Color(0xFFFEF2F2),
    textColor: AppTheme.dangerColor,
  ),
};

const Map<String, SaleStatus> _saleStatusKeyMap = {
  'paid': SaleStatus.paid,
  'draft': SaleStatus.draft,
  'po': SaleStatus.po,
  'cancel': SaleStatus.cancel,
};

const Map<String, String> _paymentMethodLabelMap = {
  'cash': 'Tunai',
  'transfer': 'Transfer',
  'qris': 'QRIS',
};

const List<String> _indonesianMonths = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

SaleStatusBadgeStyle resolveSaleStatusStyle(String rawStatus) {
  final status = _saleStatusKeyMap[rawStatus.toLowerCase()];
  if (status != null) return _saleStatusStyleMap[status]!;
  return SaleStatusBadgeStyle(
    label: rawStatus,
    subtitlePrefix: rawStatus,
    bgColor: AppTheme.backgroundColor,
    textColor: AppTheme.placeholderColor,
  );
}

String resolvePaymentMethodLabel(String rawMethod) {
  return _paymentMethodLabelMap[rawMethod.toLowerCase()] ?? rawMethod;
}

String formatTransactionDateTime(String rawIsoDate) {
  final parsed = DateTime.tryParse(rawIsoDate)?.toLocal();
  if (parsed == null) return rawIsoDate;
  final day = parsed.day.toString().padLeft(2, '0');
  final month = _indonesianMonths[parsed.month - 1];
  final hour = parsed.hour.toString().padLeft(2, '0');
  final minute = parsed.minute.toString().padLeft(2, '0');
  return '$day $month ${parsed.year}, $hour:$minute';
}

String _formatTimeDot(String rawIsoDate) {
  final parsed = DateTime.tryParse(rawIsoDate)?.toLocal();
  if (parsed == null) return '';
  final hour = parsed.hour.toString().padLeft(2, '0');
  final minute = parsed.minute.toString().padLeft(2, '0');
  return '$hour.$minute';
}

String _formatRelativeDay(String rawIsoDate) {
  final parsed = DateTime.tryParse(rawIsoDate)?.toLocal();
  if (parsed == null) return '';
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final txDay = DateTime(parsed.year, parsed.month, parsed.day);
  final diffDays = today.difference(txDay).inDays;

  if (diffDays == 0) return 'Hari ini';
  if (diffDays == 1) return 'Kemarin';
  return '${parsed.day} ${_indonesianMonths[parsed.month - 1]}';
}

String _resolveTransactionTitle(SaleModel sale) {
  final details = sale.saleDetails;
  if (details != null && details.isNotEmpty) {
    final first = details.first;
    final qty = (first['quantity'] as num?)?.toInt() ?? 0;
    final productRaw = first['product'];
    final productName = productRaw is Map
        ? productRaw['name']?.toString().trim() ?? ''
        : '';
    if (productName.isNotEmpty) {
      final base = qty > 0 ? '$qty $productName' : productName;
      return details.length > 1 ? '$base +${details.length - 1}' : base;
    }
  }
  final customer = sale.customerName?.trim() ?? '';
  if (customer.isNotEmpty) return customer;
  return sale.code;
}

class RecentTransactionCard extends StatelessWidget {
  final SaleModel sale;
  final VoidCallback? onTap;

  const RecentTransactionCard({super.key, required this.sale, this.onTap});

  @override
  Widget build(BuildContext context) {
    final badge = resolveSaleStatusStyle(sale.status);
    final isPaid = sale.status.toLowerCase() == SaleStatus.paid.name;
    final title = _resolveTransactionTitle(sale);
    final timeStr = _formatTimeDot(sale.date);
    final subtitle = timeStr.isNotEmpty
        ? '${badge.subtitlePrefix} · $timeStr'
        : badge.subtitlePrefix;
    final relativeDay = _formatRelativeDay(sale.date);
    final amountPrefix = isPaid ? '+' : '';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFEFEAE4), width: 1),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: badge.bgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.receipt_long_outlined,
                  size: 21,
                  color: badge.textColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Onest',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.blackColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12.5,
                        color: Color(0xFF8A7F76),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$amountPrefix${CurrencyFormat.convertToIdr(sale.totalPrice)}',
                    style: TextStyle(
                      fontFamily: 'Onest',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isPaid
                          ? const Color(0xFF1A845C)
                          : AppTheme.blackColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    relativeDay,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: Color(0xFF8A7F76),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}