import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:sleepypos/controllers/product_controller.dart';
import 'package:sleepypos/dto/response_dto.dart';
import 'package:sleepypos/models/product_model.dart';
import 'package:sleepypos/widgets/buttons/custom_filled_button.dart';
import 'package:sleepypos/widgets/custom_dropdown_menu_item.dart';
import 'package:sleepypos/widgets/custom_snackbar.dart';
import 'package:sleepypos/widgets/custom_text_field.dart';
import 'package:sleepypos/widgets/empty_data_card.dart';
import 'package:sleepypos/widgets/product_card_item.dart';

class ViewProductScreen extends StatefulWidget {
  const ViewProductScreen({super.key});

  @override
  State<ViewProductScreen> createState() => _ViewProductScreenState();
}

class _ViewProductScreenState extends State<ViewProductScreen> {
  final _searchController = TextEditingController();
  String _selectedCategory = 'all';
  bool _isLoading = true;
  String _emptyMessage = 'Data produk tidak tersedia';

  final List<Map<String, String>> _categoryOptions = [
    {'value': 'all', 'label': 'Semua kategori'},
    {'value': 'makanan', 'label': 'Makanan'},
    {'value': 'minuman', 'label': 'Minuman'},
    {'value': 'pack', 'label': 'Pack'},
  ];

  List<ProductModel> _products = [];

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

  Future<void> _getData() async {
    setState(() {
      _isLoading = false;
    });

    try {
      final ResponseDto response = await ProductController.getProducts(
        search: _searchController.text,
        category: _selectedCategory == 'all' ? null : _selectedCategory,
      );

      if (!mounted) return;

      if (response.success && response.data != null) {
        final List<dynamic> items = response.data!['items'] ?? [];
        setState(() {
          _products = items
              .map(
                (item) => ProductModel.fromJson(item as Map<String, dynamic>),
              )
              .toList();
          _emptyMessage = 'Data produk tidak tersedia';
          _isLoading = false;
        });
      } else {
        setState(() {
          _products = [];
          _emptyMessage = response.message;
          _isLoading = false;
        });
        CustomSnackbar.danger(context, response.message);
      }
    } catch (e) {
      debugPrint(e.toString());
      if (!mounted) return;
      setState(() {
        _products = [];
        _emptyMessage = 'Gagal memuat data produk';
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
              spacing: 20.0,
              children: <Widget>[
                CustomTextField(
                  controller: _searchController,
                  label: "Cari produk",
                  hintText: "Nama atau kode produk",
                  keyboardType: TextInputType.text,
                  onChanged: (_) => _getData(),
                ),
                CustomDropdownMenuItem(
                  items: _categoryOptions,
                  label: "Kategori produk",
                  hintText: "Pilih kategori",
                  selectedValue: _selectedCategory,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedCategory = value;
                      });
                      _getData();
                    }
                  },
                ),
                CustomFilledButton(
                  label: "Tambah produk",
                  btnWidth: "full",
                  onPressed: () async {
                    final result = await Navigator.pushNamed(
                      context,
                      '/products/create',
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
                      "Daftar Produk",
                      style: TextStyle(
                        color: AppTheme.blackColor,
                        fontFamily: 'Sora',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      "${_products.length} produk",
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
                else if (_products.isEmpty)
                  EmptyDataCard(message: _emptyMessage)
                else
                  Column(
                    spacing: 12.0,
                    children: _products.map((product) {
                      final String currentStock =
                          (product.inventories != null &&
                              product.inventories!.isNotEmpty)
                          ? (product.inventories![0]['currentStock']
                                    ?.toString() ??
                                '0')
                          : '0';
                      return ProductCardItem(
                        id: product.id,
                        code: product.code,
                        category: product.category,
                        name: product.name,
                        unit: product.unit,
                        price: product.price,
                        notes: product.notes ?? '',
                        imagePath: product.images ?? '',
                        status: product.isActive,
                        currentStock: currentStock,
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
