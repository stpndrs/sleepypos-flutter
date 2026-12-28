import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sleepypos/dto/response_dto.dart';
import 'package:sleepypos/models/sale_model.dart';
import 'package:sleepypos/models/product_model.dart';
import 'package:sleepypos/widgets/custom_snackbar.dart';
import 'package:sleepypos/widgets/empty_data_card.dart';
import 'package:sleepypos/services/currency_format.dart';
import 'package:sleepypos/widgets/custom_text_field.dart';
import 'package:sleepypos/controllers/sale_controller.dart';
import 'package:sleepypos/controllers/product_controller.dart';
import 'package:sleepypos/widgets/custom_category_filters.dart';
import 'package:sleepypos/screens/sale/overview_sale_screen.dart';

class FormSaleScreen extends StatefulWidget {
  final String? id;
  const FormSaleScreen({super.key, this.id});

  @override
  State<FormSaleScreen> createState() => _FormSaleScreenState();
}

class _FormSaleScreenState extends State<FormSaleScreen> {
  final _searchController = TextEditingController();

  final List<Map<String, String>> _categoryFilters = [
    {'value': 'all', 'label': 'Semua', 'total': '0'},
    {'value': 'makanan', 'label': 'Makanan', 'total': '0'},
    {'value': 'minuman', 'label': 'Minuman', 'total': '0'},
    {'value': 'pack', 'label': 'Paket', 'total': '0'},
  ];

  String _selectedCategory = 'all';
  bool _isLoading = true;
  String _emptyMessage = 'Produk tidak tersedia';

  List<ProductModel> _allProducts = [];
  List<ProductModel> _filteredProducts = [];

  SaleModel? _existingSale;
  final Map<String, SaleCartItem> _cart = {};

  bool get _isEdit => widget.id != null;

  int get _totalCartItems =>
      _cart.values.fold(0, (sum, item) => sum + item.quantity);

  int get _totalCartPrice =>
      _cart.values.fold(0, (sum, item) => sum + item.subtotal);

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);

    try {
    final ResponseDto productsRes = await SaleController.getProducts(
        limit: 100,
      );
      if (!mounted) return;

      if (productsRes.success && productsRes.data != null) {
        final List<dynamic> rawItems = productsRes.data!['items'] ?? [];
        _allProducts = rawItems
            .map((item) => ProductModel.fromJson(item as Map<String, dynamic>))
            .where((product) => product.isActive)
            .toList();
      } else {
        _allProducts = [];
        _emptyMessage = productsRes.message;
      }

      if (_isEdit && _existingSale == null) {
        final ResponseDto saleRes = await SaleController.getSale(
          id: widget.id!,
        );
        if (!mounted) return;

        if (saleRes.success && saleRes.data != null) {
          final rawSale = saleRes.data!['items'];
          if (rawSale is Map<String, dynamic>) {
            _existingSale = SaleModel.fromJson(rawSale);
            _cart.clear();

            for (final detail in _existingSale!.saleDetails ?? []) {
              final productId = detail['productId']?.toString() ?? '';
              if (productId.isEmpty) continue;

              final productMap = detail['product'] as Map<String, dynamic>?;
              final matchedProduct = _allProducts.where(
                (p) => p.id == productId,
              );
              final fallbackProduct = matchedProduct.isNotEmpty
                  ? matchedProduct.first
                  : null;

              _cart[productId] = SaleCartItem(
                detailId: detail['id']?.toString(),
                productId: productId,
                name:
                    productMap?['name']?.toString() ??
                    fallbackProduct?.name ??
                    'Produk',
                code:
                    productMap?['code']?.toString() ??
                    fallbackProduct?.code ??
                    '-',
                category:
                    productMap?['category']?.toString() ??
                    fallbackProduct?.category ??
                    '',
                unit:
                    detail['productUnit']?.toString() ??
                    fallbackProduct?.unit ??
                    'pcs',
                price:
                    int.tryParse(detail['unitPrice']?.toString() ?? '') ??
                    fallbackProduct?.price ??
                    0,
                imagePath:
                    productMap?['images']?.toString() ?? fallbackProduct?.images,
                stock: fallbackProduct != null
                    ? _getProductStock(fallbackProduct)
                    : null,
                quantity:
                    int.tryParse(detail['quantity']?.toString() ?? '1') ?? 1,
              );
            }
          }
        } else {
          CustomSnackbar.danger(context, saleRes.message);
        }
      }

      setState(() {
        _applyFilters();
        _isLoading = false;
      });
    } catch (e) {
      debugPrint(e.toString());
      if (!mounted) return;
      setState(() {
        _allProducts = [];
        _filteredProducts = [];
        _emptyMessage = 'Gagal memuat data produk';
        _isLoading = false;
      });
    }
  }

  void _applyFilters() {
    final query = _searchController.text.trim().toLowerCase();

    final searchFiltered = query.isEmpty
        ? _allProducts
        : _allProducts.where((p) {
            return p.name.toLowerCase().contains(query) ||
                p.code.toLowerCase().contains(query);
          }).toList();

    for (final cat in _categoryFilters) {
      final value = cat['value'];
      final count = value == 'all'
          ? searchFiltered.length
          : searchFiltered
                .where((p) => p.category.toLowerCase() == value)
                .length;
      cat['total'] = count.toString();
    }

    if (_selectedCategory == 'all') {
      _filteredProducts = searchFiltered;
    } else {
      _filteredProducts = searchFiltered
          .where((p) => p.category.toLowerCase() == _selectedCategory)
          .toList();
    }

    _emptyMessage = query.isNotEmpty
        ? 'Produk "$query" tidak ditemukan'
        : 'Produk tidak tersedia';
  }

  int _getProductStock(ProductModel product) {
    if (product.inventories == null || product.inventories!.isEmpty) return 0;
    final raw = product.inventories!.first['currentStock'];
    return int.tryParse(raw?.toString() ?? '0') ?? 0;
  }

  String _formatCategory(String raw) {
    switch (raw.toLowerCase()) {
      case 'makanan':
        return 'Makanan';
      case 'minuman':
        return 'Minuman';
      case 'pack':
        return 'Paket';
      default:
        if (raw.isEmpty) return '-';
        return raw[0].toUpperCase() + raw.substring(1).toLowerCase();
    }
  }

    void _addToCart(ProductModel product) {
    final stock = _getProductStock(product);
    final currentQty = _cart[product.id]?.quantity ?? 0;

    if (stock <= 0) {
      CustomSnackbar.warning(
        context,
        'Stok ${product.name} sedang habis (0 ${product.unit})',
      );
      return;
    }

    if (currentQty + 1 > stock) {
      CustomSnackbar.warning(
        context,
        'Stok ${product.name} tidak mencukupi (tersisa $stock ${product.unit})',
      );
      return;
    }

    setState(() {
      if (_cart.containsKey(product.id)) {
        _cart[product.id]!.quantity += 1;
      } else {
        _cart[product.id] = SaleCartItem(
          productId: product.id,
          name: product.name,
          code: product.code,
          category: product.category,
          unit: product.unit,
          price: product.price,
          imagePath: product.images,
          stock: stock,
          quantity: 1,
        );
      }
    });
  }

  void _decrementFromCart(String productId) {
    if (!_cart.containsKey(productId)) return;
    setState(() {
      if (_cart[productId]!.quantity > 1) {
        _cart[productId]!.quantity -= 1;
      } else {
        _cart.remove(productId);
      }
    });
  }

  Future<void> _goToOverview() async {
    if (_cart.isEmpty) {
      CustomSnackbar.warning(context, 'Pilih minimal 1 produk terlebih dahulu');
      return;
    }

    final List<SaleCartItem> cartList = _cart.values.toList();

    final result = await Navigator.pushNamed(
      context,
      '/sales/overview',
      arguments: SaleOverviewArgs(
        saleId: widget.id,
        existingSale: _existingSale,
        items: cartList,
      ),
    );

    if (!mounted) return;

    if (result == true) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _cart
          ..clear()
          ..addEntries(
            cartList
                .where((item) => item.quantity > 0)
                .map((item) => MapEntry(item.productId, item)),
          );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 64,
        scrolledUnderElevation: 0,
        leading: InkWell(
          borderRadius: BorderRadius.circular(50),
          onTap: () => Navigator.pop(context),
          child: Center(
            child: SvgPicture.asset(
              "assets/icons/arrow-left.svg",
              width: 26,
              height: 26,
            ),
          ),
        ),
        title: Text(
          _isEdit ? "Edit Penjualan" : "Tambah Penjualan",
          style: const TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 20,
            color: AppTheme.blackColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            RefreshIndicator(
              onRefresh: _loadInitialData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  20,
                  16,
                  20,
                  _cart.isNotEmpty ? 110 : 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 16,
                  children: [
                    CustomTextField(
                      controller: _searchController,
                      label: "Cari produk",
                      hintText: "Ketik nama atau kode produk",
                      keyboardType: TextInputType.text,
                      onChanged: (_) => setState(_applyFilters),
                    ),
                    CustomCategoryFilters(
                      items: _categoryFilters,
                      selectedValue: _selectedCategory,
                      onTap: (value) {
                        setState(() {
                          _selectedCategory = value;
                          _applyFilters();
                        });
                      },
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Produk",
                          style: TextStyle(
                            color: AppTheme.blackColor,
                            fontFamily: 'Inter',
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          "${_filteredProducts.length} produk tersedia",
                          style: const TextStyle(
                            color: AppTheme.placeholderColor,
                            fontFamily: 'Inter',
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                    if (_isLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 48),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (_filteredProducts.isEmpty)
                      EmptyDataCard(message: _emptyMessage)
                    else
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _filteredProducts.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              mainAxisExtent: 276,
                            ),
                        itemBuilder: (context, index) {
                          final product = _filteredProducts[index];
                          final qtyInCart = _cart[product.id]?.quantity ?? 0;
                          final stock = _getProductStock(product);
                          final imageUrl = ProductController.resolveImageUrl(
                            product.images,
                          );

                          return Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: qtyInCart > 0
                                    ? const Color(0xFFFFBC93)
                                    : const Color(0xFFECECEC),
                                width: qtyInCart > 0 ? 1.2 : 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    width: double.infinity,
                                    height: 105,
                                    color: const Color(0xFFF4F4F4),
                                    child: imageUrl != null
                                        ? Image.network(
                                            imageUrl,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                const Center(
                                                  child: Icon(
                                                    Icons.inventory_2_outlined,
                                                    color: AppTheme
                                                        .placeholderColor,
                                                    size: 30,
                                                  ),
                                                ),
                                          )
                                        : const Center(
                                            child: Icon(
                                              Icons.inventory_2_outlined,
                                              color: AppTheme.placeholderColor,
                                              size: 30,
                                            ),
                                          ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  "${product.code} • ${_formatCategory(product.category)}",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 10,
                                    color: AppTheme.placeholderColor,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  product.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.blackColor,
                                    height: 1.25,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  CurrencyFormat.convertToIdr(product.price),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFFA43D00),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  "Stok: $stock ${product.unit}",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 10,
                                    color: stock > 0
                                        ? AppTheme.placeholderColor
                                        : AppTheme.dangerColor,
                                  ),
                                ),
                                const Spacer(),
                                if (qtyInCart == 0)
                                  SizedBox(
                                    width: double.infinity,
                                    height: 34,
                                    child: OutlinedButton(
                                      onPressed: () => _addToCart(product),
                                      style: OutlinedButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFFFFF0E6,
                                        ),
                                        foregroundColor: const Color(
                                          0xFFA43D00,
                                        ),
                                        side: const BorderSide(
                                          color: Color(0xFFFFBC93),
                                        ),
                                        padding: EdgeInsets.zero,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                      ),
                                      child: const Text(
                                        "Tambah",
                                        style: TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  )
                                else
                                  Container(
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFF0E6),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: const Color(0xFFFFBC93),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        InkWell(
                                          onTap: () =>
                                              _decrementFromCart(product.id),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          child: const SizedBox(
                                            width: 34,
                                            height: 34,
                                            child: Icon(
                                              Icons.remove,
                                              size: 16,
                                              color: Color(0xFFA43D00),
                                            ),
                                          ),
                                        ),
                                        Text(
                                          "$qtyInCart",
                                          style: const TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFFA43D00),
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () => _addToCart(product),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          child: const SizedBox(
                                            width: 34,
                                            height: 34,
                                            child: Icon(
                                              Icons.add,
                                              size: 16,
                                              color: Color(0xFFA43D00),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
            if (_cart.isNotEmpty)
              Positioned(
                left: 20,
                right: 20,
                bottom: 20,
                child: Material(
                  color: const Color(0xFF262626),
                  borderRadius: BorderRadius.circular(34),
                  elevation: 6,
                  shadowColor: Colors.black.withValues(alpha: 0.25),
                  child: InkWell(
                    onTap: _goToOverview,
                    borderRadius: BorderRadius.circular(34),
                    child: Container(
                      height: 68,
                      padding: const EdgeInsets.only(left: 22, right: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "$_totalCartItems item dipilih",
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                const Text(
                                  "Ketuk untuk pembayaran",
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 11,
                                    color: Color(0xFFB5B0AC),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: Text(
                              CurrencyFormat.convertToIdr(_totalCartPrice),
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 1.5,
                              ),
                            ),
                            child: const Icon(
                              Icons.shopping_bag_outlined,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}