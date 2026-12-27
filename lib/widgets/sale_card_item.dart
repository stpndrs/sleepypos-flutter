import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:sleepypos/dto/response_dto.dart';
import 'package:sleepypos/widgets/custom_snackbar.dart';
import 'package:sleepypos/services/currency_format.dart';
import 'package:sleepypos/controllers/sale_controller.dart';
import 'package:sleepypos/widgets/buttons/custom_filled_button.dart';

class SaleCardItem extends StatefulWidget {
  final String id;
  final String code;
  final String status;
  final String customerName;
  final String date;
  final int price;
  final List<Map<String, dynamic>> details;
  final VoidCallback? onRefresh;

  const SaleCardItem({
    super.key,
    required this.id,
    required this.code,
    required this.status,
    required this.customerName,
    required this.date,
    required this.price,
    required this.details,
    this.onRefresh,
  });

  @override
  State<SaleCardItem> createState() => _SaleCardItemState();
}

class _SaleCardItemState extends State<SaleCardItem> {
  bool _isCancelling = false;

  String get _normalizedStatus => widget.status.toLowerCase();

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

  String _formatDate(String rawDate) {
    final parsed = DateTime.tryParse(rawDate);
    if (parsed == null) return rawDate;
    return DateFormat('dd MMMM yyyy', 'id_ID').format(parsed.toLocal());
  }

  Future<void> _confirmCancelSale() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text(
            'Batalkan transaksi?',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.blackColor,
            ),
          ),
          content: Text(
            'Apakah kamu yakin ingin membatalkan transaksi ${widget.code}?',
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: AppTheme.placeholderColor,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.dangerColor,
              ),
              child: const Text('Ya, Batalkan'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await _cancelSale();
    }
  }

  Future<void> _cancelSale() async {
    if (_isCancelling) return;
    setState(() => _isCancelling = true);

    try {
      final ResponseDto response = await SaleController.cancel(id: widget.id);

      if (!mounted) return;

      if (response.success) {
        CustomSnackbar.success(context, response.message);
        widget.onRefresh?.call();
      } else {
        CustomSnackbar.danger(context, response.message);
      }
    } catch (e) {
      debugPrint(e.toString());
      if (mounted) {
        CustomSnackbar.danger(
          context,
          'Gagal membatalkan transaksi, terjadi kesalahan pada sistem',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isCancelling = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = _normalizedStatus;
    final bool isDraft = status == 'draft';

    final Color badgeBg = status == 'cancel'
        ? const Color(0xFFFEF3F2)
        : (status == 'draft' || status == 'po')
        ? const Color(0xFF6A3A1F)
        : const Color(0xFFECFDF3);

    final Color badgeTextColor = status == 'cancel'
        ? const Color(0xFFB42318)
        : (status == 'draft' || status == 'po')
        ? const Color(0xFFFFFFFF)
        : const Color(0xFF177245);

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14.0),
        side: const BorderSide(width: 0.8, color: Color(0xFFE8E4E0)),
      ),
      color: const Color(0xFFFFFFFF),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.code,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.blackColor,
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(500.0),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14.0,
                    vertical: 6.0,
                  ),
                  child: Text(
                    _formatStatusLabel(widget.status),
                    style: TextStyle(
                      fontSize: 11.0,
                      fontFamily: 'Poppins',
                      color: badgeTextColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.customerName,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.blackColor,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _formatDate(widget.date),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: AppTheme.placeholderColor,
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12.0),
            if (widget.details.isNotEmpty)
              Column(
                spacing: 6.0,
                children: widget.details.map((d) {
                  final productName =
                      d['product']?['name']?.toString() ?? 'Produk';
                  final qty = d['quantity']?.toString() ?? '0';
                  final unit = d['productUnit']?.toString() ?? '';

                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          productName,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.blackColor,
                            fontFamily: 'Poppins',
                            fontSize: 12.0,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "$qty $unit".trim(),
                        style: const TextStyle(
                          color: AppTheme.blackColor,
                          fontFamily: 'Poppins',
                          fontSize: 12.0,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            const SizedBox(height: 14.0),
            const Divider(thickness: 1, height: 1, color: Color(0xFFE8E4E0)),
            const SizedBox(height: 12.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Total harga",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppTheme.placeholderColor,
                    fontFamily: 'Poppins',
                  ),
                ),
                Text(
                  CurrencyFormat.convertToIdr(widget.price),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.blackColor,
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16.0),
            SizedBox(
              width: double.infinity,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CustomFilledButton(
                          label: "Detail transaksi",
                          btnWidth: 'full',
                          onPressed: () async {
                            final result = await Navigator.pushNamed(
                              context,
                              '/sales/detail',
                              arguments: widget.id,
                            );
                            if (result == true) {
                              widget.onRefresh?.call();
                            }
                          },
                        ),
                      ),
                      if (isDraft) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: CustomFilledButton(
                            label: "Edit transaksi",
                            btnWidth: 'full',
                            type: ButtonType.bordered,
                            onPressed: () async {
                              final result = await Navigator.pushNamed(
                                context,
                                '/sales/edit',
                                arguments: widget.id,
                              );
                              if (result == true) {
                                widget.onRefresh?.call();
                              }
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (isDraft) ...[
                    const SizedBox(height: 8),
                    CustomFilledButton(
                      label: _isCancelling
                          ? "Membatalkan..."
                          : "Batalkan transaksi",
                      btnWidth: 'full',
                      type: ButtonType.bordered,
                      color: ButtonColor.danger,
                      onPressed: _isCancelling ? null : _confirmCancelSale,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}