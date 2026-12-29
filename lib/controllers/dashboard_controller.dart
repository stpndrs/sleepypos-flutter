import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:sleepypos/dto/response_dto.dart';
import 'package:sleepypos/models/dashboard_model.dart';
import 'package:sleepypos/models/sale_model.dart';

class DashboardController {
  static final String _baseUrl = dotenv.get('API_URL');

  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json',
  };

  static String _formatDateParam(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  static Map<String, String> _buildDateQuery({
    DateTime? startDate,
    DateTime? endDate,
  }) {
    final params = <String, String>{};
    if (startDate != null) {
      params['startDate'] = _formatDateParam(startDate);
    }
    if (endDate != null) {
      params['endDate'] = _formatDateParam(endDate);
    }
    return params;
  }

  static Future<ResponseDto> getOverview({
    DateTime? startDate,
    DateTime? endDate,
    String? search,
    int limit = 10,
  }) async {
    try {
      final queryParams = _buildDateQuery(
        startDate: startDate,
        endDate: endDate,
      );
      if (search != null && search.trim().isNotEmpty) {
        queryParams['search'] = search.trim();
      }
      queryParams['limit'] = limit.toString();

      final uri = Uri.parse(
        '$_baseUrl/dashboard',
      ).replace(queryParameters: queryParams);

      final response = await http.get(uri, headers: _jsonHeaders);
      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return ResponseDto(
          success: false,
          message: 'Format respons dashboard tidak valid.',
        );
      }
      return ResponseDto.fromJson(decoded);
    } catch (e, stackTrace) {
      debugPrint('ERROR getOverview: $e');
      debugPrint('StackTrace: $stackTrace');
      return ResponseDto(
        success: false,
        message: 'Gagal memuat data dashboard.',
      );
    }
  }

  static Future<ResponseDto> getCharts({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final queryParams = _buildDateQuery(
        startDate: startDate,
        endDate: endDate,
      );
      final uri = Uri.parse(
        '$_baseUrl/dashboard/charts',
      ).replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

      final response = await http.get(uri, headers: _jsonHeaders);
      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return ResponseDto(
          success: false,
          message: 'Format respons grafik tidak valid.',
        );
      }
      return ResponseDto.fromJson(decoded);
    } catch (e, stackTrace) {
      debugPrint('ERROR getCharts: $e');
      debugPrint('StackTrace: $stackTrace');
      return ResponseDto(
        success: false,
        message: 'Gagal memuat grafik dashboard.',
      );
    }
  }

  static Future<RecentTransactionsResponse> getRecentTransactions({
    String? search,
    int limit = 10,
  }) async {
    try {
      final queryParams = <String, String>{'limit': limit.toString()};
      if (search != null && search.trim().isNotEmpty) {
        queryParams['search'] = search.trim();
      }

      final uri = Uri.parse(
        '$_baseUrl/dashboard/recent-transactions',
      ).replace(queryParameters: queryParams);

      final response = await http.get(uri, headers: _jsonHeaders);
      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return const RecentTransactionsResponse(
          success: false,
          message: 'Format respons transaksi tidak valid.',
          items: [],
          meta: DashboardMeta(total: 0, limit: 10),
        );
      }

      final rawItems = decoded['data'];
      final items = rawItems is List
          ? rawItems
                .whereType()
                .map((e) => SaleModel.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : <SaleModel>[];

      final rawMeta = decoded['meta'];
      final meta = rawMeta is Map
          ? DashboardMeta.fromJson(Map<String, dynamic>.from(rawMeta))
          : DashboardMeta(total: items.length, limit: limit);

      return RecentTransactionsResponse(
        success: decoded['success'] == true,
        message: decoded['message']?.toString() ?? '',
        items: items,
        meta: meta,
      );
    } catch (e, stackTrace) {
      debugPrint('ERROR getRecentTransactions: $e');
      debugPrint('StackTrace: $stackTrace');
      return RecentTransactionsResponse(
        success: false,
        message: 'Gagal memuat transaksi terbaru.',
        items: const [],
        meta: DashboardMeta(total: 0, limit: limit),
      );
    }
  }
}