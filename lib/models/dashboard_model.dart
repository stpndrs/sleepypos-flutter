import 'package:sleepypos/models/sale_model.dart';

class MonthlyChartItem {
  final String month;
  final String label;
  final int totalAmount;
  final int totalCount;

  const MonthlyChartItem({
    required this.month,
    required this.label,
    required this.totalAmount,
    required this.totalCount,
  });

  factory MonthlyChartItem.fromJson(Map<String, dynamic> json) {
    return MonthlyChartItem(
      month: json['month']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      totalAmount: (json['totalAmount'] as num?)?.toInt() ?? 0,
      totalCount: (json['totalCount'] as num?)?.toInt() ?? 0,
    );
  }
}

class DashboardMeta {
  final int total;
  final int limit;

  const DashboardMeta({required this.total, required this.limit});

  factory DashboardMeta.fromJson(Map<String, dynamic> json) {
    return DashboardMeta(
      total: (json['total'] as num?)?.toInt() ?? 0,
      limit: (json['limit'] as num?)?.toInt() ?? 10,
    );
  }
}

class DashboardData {
  final List<MonthlyChartItem> salesChart;
  final List<MonthlyChartItem> purchasesChart;
  final List<SaleModel> recentTransactions;
  final DashboardMeta meta;

  const DashboardData({
    required this.salesChart,
    required this.purchasesChart,
    required this.recentTransactions,
    required this.meta,
  });

  int get totalSalesAmount =>
      salesChart.fold<int>(0, (sum, item) => sum + item.totalAmount);

  int get totalSalesCount =>
      salesChart.fold<int>(0, (sum, item) => sum + item.totalCount);

  int get totalPurchasesAmount =>
      purchasesChart.fold<int>(0, (sum, item) => sum + item.totalAmount);

  int get totalPurchasesCount =>
      purchasesChart.fold<int>(0, (sum, item) => sum + item.totalCount);

  DashboardData copyWith({
    List<MonthlyChartItem>? salesChart,
    List<MonthlyChartItem>? purchasesChart,
    List<SaleModel>? recentTransactions,
    DashboardMeta? meta,
  }) {
    return DashboardData(
      salesChart: salesChart ?? this.salesChart,
      purchasesChart: purchasesChart ?? this.purchasesChart,
      recentTransactions: recentTransactions ?? this.recentTransactions,
      meta: meta ?? this.meta,
    );
  }

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    final salesChart = _parseChartList(json['salesChart']);
    final purchasesChart = _parseChartList(json['purchasesChart']);
    final recentRaw = json['recentTransactions'];
    final recentTransactions = recentRaw is List
        ? recentRaw
              .whereType()
              .map((e) => SaleModel.fromJson(Map<String, dynamic>.from(e)))
              .toList()
        : <SaleModel>[];

    final metaRaw = json['meta'];
    final meta = metaRaw is Map
        ? DashboardMeta.fromJson(Map<String, dynamic>.from(metaRaw))
        : DashboardMeta(total: recentTransactions.length, limit: 10);

    return DashboardData(
      salesChart: salesChart,
      purchasesChart: purchasesChart,
      recentTransactions: recentTransactions,
      meta: meta,
    );
  }

  static List<MonthlyChartItem> parseChartsList(dynamic raw) =>
      _parseChartList(raw);

  static List<MonthlyChartItem> _parseChartList(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType()
        .map((e) => MonthlyChartItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}

/// Dipakai khusus oleh GET /dashboard/recent-transactions karena `data` berupa List
/// dan `meta` berada di level root (tidak kompatibel dengan ResponseDto.data Map).
class RecentTransactionsResponse {
  final bool success;
  final String message;
  final List<SaleModel> items;
  final DashboardMeta meta;

  const RecentTransactionsResponse({
    required this.success,
    required this.message,
    required this.items,
    required this.meta,
  });
}