import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:sleepypos/controllers/product_controller.dart';
import 'package:sleepypos/controllers/sale_controller.dart';
import 'package:sleepypos/dto/response_dto.dart';
import 'package:sleepypos/services/currency_format.dart';
import 'package:sleepypos/widgets/buttons/custom_filled_button.dart';
import 'package:sleepypos/widgets/custom_snackbar.dart';
import 'package:sleepypos/widgets/image_dialog.dart';
import 'package:intl/intl.dart';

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
  State<SaleCardItem> createState() => ProductCardItemState();
}

class ProductCardItemState extends State<SaleCardItem> {
  Future<void> _cancelSale() async {
    ResponseDto response = new ResponseDto(
      success: false,
      message: "Gagal menyimpan data, terjadi kesalahan pada sistem",
    );

    try {
      response = await SaleController.cancel(id: widget.id!);

      if (!mounted) return;

      if (response.success) {
        CustomSnackbar.success(context, response.message);
        widget.onRefresh?.call();
      } else {
        CustomSnackbar.danger(context, response.message);
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    debugPrint(widget.details.toString());
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14.0),
        side: BorderSide(width: .8, color: Color(0xFFE8E4E0)),
      ),
      color: Color(0xFFFFFFFF),
      child: Container(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.code,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.blackColor,
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: widget.status == "cancel"
                        ? Color(0xFFF9D3CF)
                        : widget.status == "draft" || widget.status == "po"
                        ? Color(0xFF6A3A1F)
                        : Color(0xFFD0FFE3),
                    borderRadius: BorderRadius.circular(500.0),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 18.0,
                      vertical: 8.0,
                    ),
                    child: Text(
                      widget.status[0].toUpperCase() +
                          widget.status.substring(1).toLowerCase(),
                      style: TextStyle(
                        fontSize: 11.0,
                        fontFamily: 'Poppins',
                        color: widget.status == "cancel"
                            ? Color(0xFFB42318)
                            : widget.status == "draft" || widget.status == "po"
                            ? Color(0xFFFFFFFF)
                            : Color(0xFF177245),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.customerName,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.blackColor,
                    fontFamily: 'Poppins',
                  ),
                ),
                Text(
                  DateFormat.MMMMEEEEd(
                    'id_ID',
                  ).format(DateTime.parse(widget.date)),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.placeholderColor,
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15.0),
            Column(
              spacing: 10.0,
              children: widget.details.map((d) {
                debugPrint(d.toString());
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      d['product']['name'],
                      style: TextStyle(
                        color: AppTheme.blackColor,
                        fontFamily: 'Poppins',
                        fontSize: 15.0,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      "${d['quantity']} ${d['productUnit']}",
                      style: TextStyle(
                        color: AppTheme.blackColor,
                        fontFamily: 'Poppins',
                        fontSize: 15.0,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
            const SizedBox(height: 20.0),
            const Divider(thickness: 1, color: Color(0xFFE8E4E0)),
            const SizedBox(height: 20.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Total harga",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.placeholderColor,
                    fontFamily: 'Poppins',
                  ),
                ),
                Text(
                  CurrencyFormat.convertToIdr(widget.price),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.blackColor,
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20.0),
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
                              arguments: widget.id.toString(),
                            );

                            if (result == true) {
                              widget.onRefresh?.call();
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (widget.status == 'draft')
                        Expanded(
                          child: CustomFilledButton(
                            label: "Edit",
                            btnWidth: 'full',
                            type: ButtonType.bordered,
                            onPressed: () async {
                              final result = await Navigator.pushNamed(
                                context,
                                '/sales/edit',
                                arguments: widget.id.toString(),
                              );

                              if (result == true) {
                                widget.onRefresh?.call();
                              }
                            },
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (widget.status == 'draft')
                    CustomFilledButton(
                      label: "Batalkan transaksi",
                      btnWidth: 'full',
                      type: ButtonType.bordered,
                      color: ButtonColor.danger,
                      onPressed: () {
                        _cancelSale();
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
