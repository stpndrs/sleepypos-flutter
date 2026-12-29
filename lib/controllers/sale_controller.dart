import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sleepypos/dto/response_dto.dart';
import 'package:sleepypos/models/sale_model.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:sleepypos/dto/sale_detail_dto.dart';


class SaleController {
  static final String _baseUrl = dotenv.get('API_URL');

  static String? resolveImageUrl(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http')) return path;
    return '$_baseUrl$path';
  }

  static MediaType _resolveImageMediaType(XFile file) {
    if (file.mimeType != null && file.mimeType!.startsWith('image/')) {
      return MediaType.parse(file.mimeType!);
    }

    final ext = file.name.split('.').last.toLowerCase();
    switch (ext) {
      case 'jpg':
      case 'jpeg':
        return MediaType('image', 'jpeg');
      case 'png':
        return MediaType('image', 'png');
      case 'webp':
        return MediaType('image', 'webp');
      default:
        return MediaType('image', 'jpeg');
    }
  }

  static Future<ResponseDto> getTransactionCode() async {
    try {
      final response = await http.get(
        Uri.parse("$_baseUrl/sales/transaction-code"),
        headers: {"Content-Type": "application/json"},
      );
      final Map<String, dynamic> decoded = jsonDecode(response.body);
      return ResponseDto.fromJson(decoded);
    } catch (e, stackTrace) {
      debugPrint('ERROR getTransactionCode: $e');
      debugPrint('StackTrace: $stackTrace');
      return ResponseDto(
        success: false,
        message: "Gagal mengambil kode transaksi.",
      );
    }
  }

  static Future<ResponseDto> getProducts({int limit = 100}) async {
    try {
      final uri = Uri.parse(
        "$_baseUrl/products",
      ).replace(queryParameters: {'limit': limit.toString()});

      final response = await http.get(
        uri,
        headers: {"Content-Type": "application/json"},
      );
      return ResponseDto.fromJson(jsonDecode(response.body));
    } catch (e) {
      return ResponseDto(
        success: false,
        message: 'Terjadi kesalahan koneksi: $e',
      );
    }
  }

  static Future<ResponseDto> uploadProof({required XFile imageFile}) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse("$_baseUrl/sales/upload-proof"),
      );

      final bytes = await imageFile.readAsBytes();
      final mediaType = _resolveImageMediaType(imageFile);

      request.files.add(
        http.MultipartFile.fromBytes(
          'paymentProof',
          bytes,
          filename: imageFile.name,
          contentType: mediaType,
        ),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      final Map<String, dynamic> decoded = jsonDecode(response.body);
      return ResponseDto.fromJson(decoded);
    } catch (e, stackTrace) {
      debugPrint('ERROR uploadProof: $e');
      debugPrint('StackTrace: $stackTrace');
      return ResponseDto(
        success: false,
        message: "Gagal mengunggah bukti pembayaran.",
      );
    }
  }

  static Future<ResponseDto> removeProof({
    String? uploadedPath,
    String? saleId,
  }) async {
    try {
      final Map<String, String> queryParams = {};

      if (uploadedPath != null && uploadedPath.isNotEmpty) {
        queryParams['filename'] = uploadedPath.split('/').last;
      } else if (saleId != null && saleId.isNotEmpty) {
        queryParams['id'] = saleId;
      } else {
        return ResponseDto(
          success: false,
          message: "Parameter bukti pembayaran atau ID transaksi tidak valid.",
        );
      }

      final uri = Uri.parse(
        "$_baseUrl/sales/remove-proof",
      ).replace(queryParameters: queryParams);

      final response = await http.delete(uri);
      final Map<String, dynamic> decoded = jsonDecode(response.body);
      return ResponseDto.fromJson(decoded);
    } catch (e, stackTrace) {
      debugPrint('ERROR removeProof: $e');
      debugPrint('StackTrace: $stackTrace');
      return ResponseDto(
        success: false,
        message: "Gagal menghapus bukti pembayaran.",
      );
    }
  }

  static Future<ResponseDto> createSale({
    required String code,
    String? customerName,
    String? customerPhone,
    required int totalPrice,
    String? proofPayment,
    required String paymentMethod,
    int? discount,
    String? notes,
    SaleStatus status = SaleStatus.paid,
    required List<SaleDetailDto> saleDetails,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$_baseUrl/sales"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "code": code,
          "customerName":
              (customerName != null && customerName.trim().isNotEmpty)
              ? customerName.trim()
              : null,
          "customerPhone":
              (customerPhone != null && customerPhone.trim().isNotEmpty)
              ? customerPhone.trim()
              : null,
          "totalPrice": totalPrice,
          "proofPayment":
              (proofPayment != null && proofPayment.trim().isNotEmpty)
              ? proofPayment.trim()
              : null,
          "paymentMethod": paymentMethod,
          "discount": discount,
          "notes": (notes != null && notes.trim().isNotEmpty)
              ? notes.trim()
              : null,
          "status": status.name,
          "saleDetails": saleDetails.map((item) => item.toJson()).toList(),
        }),
      );

      final Map<String, dynamic> decoded = jsonDecode(response.body);
      return ResponseDto.fromJson(decoded);
    } catch (e, stackTrace) {
      debugPrint('ERROR createSale: $e');
      debugPrint('StackTrace: $stackTrace');
      return ResponseDto(
        success: false,
        message: "Gagal menyimpan data, terjadi kesalahan pada sistem.",
      );
    }
  }

  static Future<ResponseDto> getSales({
    String? search,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final Map<String, String> queryParams = {};
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      if (startDate != null) {
        final start = DateTime(startDate.year, startDate.month, startDate.day);
        queryParams['startDate'] = start.toIso8601String();
      }
      if (endDate != null) {
        final end = DateTime(
          endDate.year,
          endDate.month,
          endDate.day,
          23,
          59,
          59,
          999,
        );
        queryParams['endDate'] = end.toIso8601String();
      }

      final uri = Uri.parse(
        "$_baseUrl/sales",
      ).replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

      final response = await http.get(
        uri,
        headers: {"Content-Type": "application/json"},
      );
      return ResponseDto.fromJson(jsonDecode(response.body));
    } catch (e) {
      return ResponseDto(
        success: false,
        message: 'Terjadi kesalahan koneksi: $e',
      );
    }
  }

  static Future<ResponseDto> getSalesReport({
    String? search,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final Map<String, String> queryParams = {};
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      if (startDate != null) {
        final start = DateTime(startDate.year, startDate.month, startDate.day);
        queryParams['startDate'] = start.toIso8601String();
      }
      if (endDate != null) {
        final end = DateTime(
          endDate.year,
          endDate.month,
          endDate.day,
          23,
          59,
          59,
          999,
        );
        queryParams['endDate'] = end.toIso8601String();
      }

      final uri = Uri.parse(
        "$_baseUrl/sales/reports",
      ).replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

      final response = await http.get(
        uri,
        headers: {"Content-Type": "application/json"},
      );
      return ResponseDto.fromJson(jsonDecode(response.body));
    } catch (e) {
      return ResponseDto(
        success: false,
        message: 'Terjadi kesalahan koneksi: $e',
      );
    }
  }

  static Uri buildExportUrl({
    required String format,
    String? search,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    final Map<String, String> queryParams = {'format': format};
    if (search != null && search.trim().isNotEmpty) {
      queryParams['search'] = search.trim();
    }
    if (startDate != null) {
      queryParams['startDate'] = startDate.toIso8601String().split('T').first;
    }
    if (endDate != null) {
      queryParams['endDate'] = endDate.toIso8601String().split('T').first;
    }

    return Uri.parse(
      "$_baseUrl/sales/reports/export",
    ).replace(queryParameters: queryParams);
  }

  static Future<ResponseDto> getSale({required String id}) async {
    try {
      final response = await http.get(Uri.parse("$_baseUrl/sales/$id"));

      final Map<String, dynamic> decoded = jsonDecode(response.body);
      return ResponseDto.fromJson(decoded);
    } catch (e, stackTrace) {
      debugPrint('ERROR getSale: $e');
      debugPrint('StackTrace: $stackTrace');
      return ResponseDto(
        success: false,
        message: "Gagal mengambil data, terjadi kesalahan pada sistem.",
      );
    }
  }

  static Future<ResponseDto> updateSale({
    required String id,
    required String code,
    String? customerName,
    String? customerPhone,
    required int totalPrice,
    String? proofPayment,
    required String paymentMethod,
    int? discount,
    String? notes,
    SaleStatus status = SaleStatus.draft,
    required List<SaleDetailDto> saleDetails,
  }) async {
    try {
      final response = await http.put(
        Uri.parse("$_baseUrl/sales/$id"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "code": code,
          "customerName":
              (customerName != null && customerName.trim().isNotEmpty)
              ? customerName.trim()
              : null,
          "customerPhone":
              (customerPhone != null && customerPhone.trim().isNotEmpty)
              ? customerPhone.trim()
              : null,
          "totalPrice": totalPrice,
          "proofPayment":
              (proofPayment != null && proofPayment.trim().isNotEmpty)
              ? proofPayment.trim()
              : null,
          "paymentMethod": paymentMethod,
          "discount": discount,
          "notes": (notes != null && notes.trim().isNotEmpty)
              ? notes.trim()
              : null,
          "status": status.name,
          "saleDetails": saleDetails.map((item) => item.toJson()).toList(),
        }),
      );

      final Map<String, dynamic> decoded = jsonDecode(response.body);
      return ResponseDto.fromJson(decoded);
    } catch (e, stackTrace) {
      debugPrint('ERROR updateSale: $e');
      debugPrint('StackTrace: $stackTrace');
      return ResponseDto(
        success: false,
        message: "Gagal memperbarui data, terjadi kesalahan pada sistem.",
      );
    }
  }

  static Future<ResponseDto> cancel({required String id}) async {
    try {
      final response = await http.patch(
        Uri.parse("$_baseUrl/sales/$id/cancel"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"status": "cancel"}),
      );

      final Map<String, dynamic> decoded = jsonDecode(response.body);
      return ResponseDto.fromJson(decoded);
    } catch (e, stackTrace) {
      debugPrint('ERROR cancel: $e');
      debugPrint('StackTrace: $stackTrace');
      return ResponseDto(
        success: false,
        message: "Gagal membatalkan transaksi, terjadi kesalahan pada sistem.",
      );
    }
  }
}