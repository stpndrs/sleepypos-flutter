import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:sleepypos/controllers/product_controller.dart';
import 'package:sleepypos/dto/response_dto.dart';
import 'package:sleepypos/services/currency_format.dart';
import 'package:sleepypos/widgets/buttons/custom_filled_button.dart';
import 'package:sleepypos/widgets/custom_snackbar.dart';
import 'package:sleepypos/widgets/image_dialog.dart';

class ProductCardItem extends StatefulWidget {
  final String id;
  final String code;
  final String category;
  final String name;
  final String unit;
  final int price;
  final String notes;
  final String imagePath;
  final bool status;
  final String currentStock;
  final VoidCallback? onRefresh;

  const ProductCardItem({
    super.key,
    required this.id,
    required this.code,
    required this.category,
    required this.name,
    required this.unit,
    required this.price,
    required this.notes,
    required this.imagePath,
    required this.status,
    required this.currentStock,
    this.onRefresh,
  });

  @override
  State<ProductCardItem> createState() => ProductCardItemState();
}

class ProductCardItemState extends State<ProductCardItem> {
  Future<void> _updateStatus(bool status) async {
    ResponseDto response = new ResponseDto(
      success: false,
      message: "Gagal menyimpan data, terjadi kesalahan pada sistem",
    );

    try {
      response = await ProductController.updateStatus(
        id: widget.id!,
        isActive: status,
      );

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
                    fontFamily: 'Sora',
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.placeholderColor,
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Color(0xFFFFF0E6),
                    borderRadius: BorderRadius.circular(500.0),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 18.0,
                      vertical: 8.0,
                    ),
                    child: Text(
                      widget.category,
                      style: TextStyle(
                        fontFamily: 'Sora',
                        color: Color(0xFFA43D00),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4.0),
            Row(
              children: [
                Text(
                  widget.name,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.blackColor,
                    fontFamily: 'Onest',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Satuan : " + widget.unit,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppTheme.placeholderColor,
                    fontFamily: 'Inter',
                  ),
                ),
                Text(
                  "Stok Sekarang : " + widget.currentStock,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppTheme.placeholderColor,
                    fontFamily: 'Inter',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4.0),
            Row(
              children: [
                Text(
                  CurrencyFormat.convertToIdr(widget.price),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.blackColor,
                    fontFamily: 'Onest',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 1.0),
            Row(
              children: [
                Text(
                  "Ini contoh cattan",
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.placeholderColor,
                    fontFamily: 'Inter',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20.0),
            const Divider(
              thickness: 1,
              // indent: 20,
              // endIndent: 0,
              color: Color(0xFFE8E4E0),
            ),
            const SizedBox(height: 20.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomFilledButton(
                  label: "Lihat foto",
                  type: ButtonType.bordered,
                  onPressed: () {
                    if (widget.imagePath.isEmpty) {
                      CustomSnackbar.danger(
                        context,
                        "Foto produk tidak tersedia",
                      );
                    } else {
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          print(widget.imagePath);
                          return ImageDialog(
                            imageUrl: widget.imagePath,
                            caption: widget.name,
                          );
                        },
                      );
                    }
                  },
                ),
                CustomFilledButton(
                  label: "Edit",
                  onPressed: () async {
                    final result = await Navigator.pushNamed(
                      context,
                      '/products/edit',
                      arguments: widget.id.toString(),
                    );

                    if (result == true) {
                      widget.onRefresh?.call();
                    }
                  },
                ),
                CustomFilledButton(
                  label: widget.status == false ? "Aktifkan" : "Nonaktifkan",
                  type: widget.status == false
                      ? ButtonType.filled
                      : ButtonType.bordered,
                  onPressed: () {
                    _updateStatus(!widget.status);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
