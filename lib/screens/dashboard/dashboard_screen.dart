import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sleepypos/app/theme.dart';
import 'package:sleepypos/controllers/dashboard_controller.dart';
import 'package:sleepypos/models/dashboard_model.dart';
import 'package:sleepypos/models/sale_model.dart';
import 'package:sleepypos/services/currency_format.dart';
import 'package:sleepypos/widgets/custom_snackbar.dart';
import 'package:sleepypos/widgets/business_summary_card.dart';
import 'package:sleepypos/widgets/chat_transaction_bar.dart';
import 'package:sleepypos/widgets/recent_transaction_card.dart';

const List<String> _shortMonths = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

class _GreetingContent {
  final String title;
  final String subtitle;

  const _GreetingContent({required this.title, required this.subtitle});
}

_GreetingContent _resolveGreeting(int hour) {
  if (hour >= 4 && hour < 11) {
    return const _GreetingContent(
      title: 'Seeelamat Paagiiee 🌞',
      subtitle: 'Yukk mulai jualan hari ini',
    );
  }
  if (hour >= 11 && hour < 15) {
    return const _GreetingContent(
      title: 'Seeelamat Siaang ☀️',
      subtitle: 'Semangat jualannya hari ini',
    );
  }
  if (hour >= 15 && hour < 18) {
    return const _GreetingContent(
      title: 'Seeelamat Soree 🌤️',
      subtitle: 'Cek lagi penjualan sore ini',
    );
  }
  return const _GreetingContent(
    title: 'Seeelamat Malaam 🌙',
    subtitle: 'Waktunya rekap transaksi hari ini',
  );
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const int _recentLimit = 20;
  static const String _exampleChatPrompt = 'jual 6 kopi susu 180k';
  static const Color _greetingColor = Color(0xFFB84A08);
  static const Color _pillBg = Color(0xFFF3F1EE);
  static const Color _pillText = Color(0xFF6E665F);
  static const Color _cardBorder = Color(0xFFEFEAE4);

  final TextEditingController _chatController = TextEditingController();
  final FocusNode _chatFocusNode = FocusNode();
  Timer? _savedStatusTimer;

  DashboardData? _data;
  bool _isLoading = true;
  bool _isSubmittingChat = false;
  bool _showSavedStatus = false;
  bool _showOnlyToday = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _chatFocusNode.addListener(_onChatFocusChanged);
    _loadOverview();
  }

  @override
  void dispose() {
    _savedStatusTimer?.cancel();
    _chatFocusNode.removeListener(_onChatFocusChanged);
    _chatFocusNode.dispose();
    _chatController.dispose();
    super.dispose();
  }

  void _onChatFocusChanged() {
    if (mounted) setState(() {});
  }

  String _formatTodayPill(DateTime date) {
    return '${date.day} ${_shortMonths[date.month - 1]} ${date.year}';
  }

  bool _isSameCalendarDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  List<SaleModel> _filterTodaySales(List<SaleModel> sales) {
    final now = DateTime.now();
    return sales.where((sale) {
      final parsed = DateTime.tryParse(sale.date)?.toLocal();
      return parsed != null && _isSameCalendarDay(parsed, now);
    }).toList();
  }

  int _computeTodaySalesTotal(List<SaleModel> todaySales) {
    return todaySales
        .where((s) => s.status.toLowerCase() == SaleStatus.paid.name)
        .fold<int>(0, (sum, sale) => sum + sale.totalPrice);
  }

  int _computeCurrentMonthPurchases(List<MonthlyChartItem> purchasesChart) {
    final now = DateTime.now();
    final key = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    for (final item in purchasesChart) {
      if (item.month == key || item.month.startsWith(key)) {
        return item.totalAmount;
      }
    }
    return 0;
  }

  Future<void> _loadOverview({bool showFullLoader = true}) async {
    if (showFullLoader) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    final now = DateTime.now();
    final response = await DashboardController.getOverview(
      startDate: DateTime(now.year, 1, 1),
      endDate: DateTime(now.year, 12, 31),
      limit: _recentLimit,
    );

    if (!mounted) return;

    if (response.success && response.data != null) {
      setState(() {
        _data = DashboardData.fromJson(response.data!);
        _isLoading = false;
        _errorMessage = null;
      });
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = response.message.isNotEmpty
            ? response.message
            : 'Gagal memuat data dashboard.';
      });
    }
  }

  Future<void> _handleSubmitChat() async {
    final parsed = ParsedChatTransaction.parse(_chatController.text);
    if (parsed == null) return;

    if (!parsed.isReadyToSubmit) {
      CustomSnackbar.danger(
        context,
        'Format belum lengkap. Contoh: $_exampleChatPrompt',
      );
      return;
    }

    setState(() => _isSubmittingChat = true);

    // TODO: Sambungkan ke endpoint chat/LLM backend atau POST /sales & /purchases.
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;

    setState(() => _isSubmittingChat = false);

    CustomSnackbar.danger(
      context,
      'Preview terbaca (${parsed.meta.label}: ${parsed.itemSummary} • '
      '${CurrencyFormat.convertToIdr(parsed.amount!)}), '
      'tapi endpoint simpan chat belum disambungkan.',
    );

    // Panggil _markChatSaved() setelah response API simpan benar-benar sukses:
    // _markChatSaved();
  }

  // Disiapkan untuk dipanggil setelah integrasi endpoint simpan chat selesai
  // ignore: unused_element
  void _markChatSaved() {
    _chatController.clear();
    _chatFocusNode.unfocus();
    setState(() => _showSavedStatus = true);
    _savedStatusTimer?.cancel();
    _savedStatusTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _showSavedStatus = false);
    });
    _loadOverview(showFullLoader: false);
  }

  void _fillExamplePrompt() {
    _chatController.text = _exampleChatPrompt;
    _chatController.selection = TextSelection.fromPosition(
      TextPosition(offset: _chatController.text.length),
    );
    _chatFocusNode.requestFocus();
    setState(() {});
  }

  void _showTransactionDetailSheet(SaleModel sale) {
    final badge = resolveSaleStatusStyle(sale.status);
    final details = sale.saleDetails ?? const [];
    final cashierName = sale.cashier is Map
        ? sale.cashier['name']?.toString()
        : null;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          minChildSize: 0.35,
          maxChildSize: 0.9,
          builder: (_, scrollController) {
            return ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.borderColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        sale.code,
                        style: const TextStyle(
                          fontFamily: 'Onest',
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.blackColor,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: badge.bgColor,
                        borderRadius: BorderRadius.circular(500),
                      ),
                      child: Text(
                        badge.label,
                        style: TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: badge.textColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _DetailInfoRow(
                  label: 'Tanggal',
                  value: formatTransactionDateTime(sale.date),
                ),
                _DetailInfoRow(
                  label: 'Pelanggan',
                  value: (sale.customerName?.trim().isNotEmpty ?? false)
                      ? sale.customerName!
                      : 'Pelanggan Umum',
                ),
                _DetailInfoRow(
                  label: 'Pembayaran',
                  value: resolvePaymentMethodLabel(sale.paymentMethod),
                ),
                if (cashierName != null && cashierName.isNotEmpty)
                  _DetailInfoRow(label: 'Kasir', value: cashierName),
                if (sale.notes?.trim().isNotEmpty ?? false)
                  _DetailInfoRow(label: 'Catatan', value: sale.notes!),
                const SizedBox(height: 14),
                const Divider(color: _cardBorder),
                const SizedBox(height: 12),
                const Text(
                  'Item Transaksi',
                  style: TextStyle(
                    fontFamily: 'Onest',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.blackColor,
                  ),
                ),
                const SizedBox(height: 10),
                if (details.isEmpty)
                  const Text(
                    'Tidak ada rincian item.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: AppTheme.placeholderColor,
                    ),
                  )
                else
                  ...details.map((detail) {
                    final productRaw = detail['product'];
                    final productName = productRaw is Map
                        ? productRaw['name']?.toString() ?? 'Produk'
                        : 'Produk';
                    final qty = (detail['quantity'] as num?)?.toInt() ?? 0;
                    final unit = detail['productUnit']?.toString() ?? '';
                    final unitPrice = (detail['unitPrice'] as num?)?.toInt() ?? 0;
                    final subtotal = (detail['subtotal'] as num?)?.toInt() ?? 0;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  productName,
                                  style: const TextStyle(
                                    fontFamily: 'Onest',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.blackColor,
                                  ),
                                ),
                                Text(
                                  '$qty $unit × ${CurrencyFormat.convertToIdr(unitPrice)}',
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 12.5,
                                    color: AppTheme.placeholderColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            CurrencyFormat.convertToIdr(subtotal),
                            style: const TextStyle(
                              fontFamily: 'Onest',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.blackColor,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                const Divider(color: _cardBorder),
                const SizedBox(height: 8),
                if ((sale.discount ?? 0) > 0)
                  _DetailInfoRow(
                    label: 'Diskon',
                    value: '- ${CurrencyFormat.convertToIdr(sale.discount!)}',
                  ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(
                        fontFamily: 'Onest',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.blackColor,
                      ),
                    ),
                    Text(
                      CurrencyFormat.convertToIdr(sale.totalPrice),
                      style: const TextStyle(
                        fontFamily: 'Onest',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final greeting = _resolveGreeting(now.hour);
    final allRecent = _data?.recentTransactions ?? const <SaleModel>[];
    final todaySales = _filterTodaySales(allRecent);
    final displayedSales = _showOnlyToday ? todaySales : allRecent;
    final hasTransactionsToday = todaySales.isNotEmpty;
    final todaySalesAmount = _computeTodaySalesTotal(todaySales);
    final monthlyPurchasesAmount = _computeCurrentMonthPurchases(
      _data?.purchasesChart ?? const [],
    );

    final isChatTypingOrFocused =
        _chatFocusNode.hasFocus || _chatController.text.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                color: AppTheme.primaryColor,
                onRefresh: () => _loadOverview(showFullLoader: false),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                  children: [
                    Text(
                      greeting.title,
                      style: const TextStyle(
                        fontFamily: 'Onest',
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: _greetingColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      greeting.subtitle,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                        color: Color(0xFF473E37),
                      ),
                    ),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 14),
                      _ErrorBanner(
                        message: _errorMessage!,
                        onRetry: () => _loadOverview(),
                      ),
                    ],
                    const SizedBox(height: 22),

                    // Section: Ringkasan usaha
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Ringkasan usaha',
                          style: TextStyle(
                            fontFamily: 'Onest',
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.blackColor,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: _pillBg,
                            borderRadius: BorderRadius.circular(500),
                          ),
                          child: Text(
                            _formatTodayPill(now),
                            style: const TextStyle(
                              fontFamily: 'Onest',
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: _pillText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    BusinessSummaryCard(
                      todaySalesAmount: todaySalesAmount,
                      monthlyPurchasesAmount: monthlyPurchasesAmount,
                    ),
                    const SizedBox(height: 24),

                    // Section: Riwayat transaksi
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Riwayat transaksi',
                          style: TextStyle(
                            fontFamily: 'Onest',
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.blackColor,
                          ),
                        ),
                        InkWell(
                          borderRadius: BorderRadius.circular(500),
                          onTap: () => setState(
                            () => _showOnlyToday = !_showOnlyToday,
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: _pillBg,
                              borderRadius: BorderRadius.circular(500),
                            ),
                            child: Text(
                              _showOnlyToday ? 'Hari ini' : 'Terbaru',
                              style: const TextStyle(
                                fontFamily: 'Onest',
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: _pillText,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_isLoading)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 28),
                        child: Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      )
                    else if (displayedSales.isEmpty)
                      _EmptyTransactionCard(
                        compact: isChatTypingOrFocused,
                        label: _showOnlyToday
                            ? 'Belum ada transaksi hari ini'
                            : 'Belum ada transaksi',
                      )
                    else
                      ...displayedSales.map(
                        (sale) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: RecentTransactionCard(
                            sale: sale,
                            onTap: () => _showTransactionDetailSheet(sale),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Sticky Chat transaksi bar
            ChatTransactionBar(
              controller: _chatController,
              focusNode: _chatFocusNode,
              hasTransactionsToday: hasTransactionsToday,
              showSavedStatus: _showSavedStatus,
              isSubmitting: _isSubmittingChat,
              examplePrompt: _exampleChatPrompt,
              onSubmit: _handleSubmitChat,
              onChanged: (_) => setState(() {}),
              onTapExample: _fillExamplePrompt,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyTransactionCard extends StatelessWidget {
  final bool compact;
  final String label;

  const _EmptyTransactionCard({required this.compact, required this.label});

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFEFEAE4), width: 1),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.receipt_long_outlined,
              size: 18,
              color: Color(0xFFD96A27),
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 13.5,
                color: Color(0xFF8A7F76),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEFEAE4), width: 1),
      ),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFFDEEE5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.receipt_long_outlined,
              size: 22,
              color: Color(0xFFD96A27),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Onest',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppTheme.blackColor,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Catat penjualan atau pembelian lewat chat di bawah.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12.5,
              color: Color(0xFF8A7F76),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorBanner({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 18,
            color: AppTheme.dangerColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 12.5,
                color: AppTheme.dangerColor,
              ),
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.dangerColor,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(0, 32),
            ),
            onPressed: onRetry,
            child: const Text(
              'Coba Lagi',
              style: TextStyle(
                fontFamily: 'Onest',
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailInfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailInfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                color: AppTheme.placeholderColor,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontFamily: 'Onest',
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppTheme.blackColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}