import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sleepypos/dto/response_dto.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:sleepypos/dto/sale_detail_dto.dart';
import 'package:sleepypos/models/sale_detail_model.dart';
import 'package:sleepypos/models/sale_model.dart';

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

  static Future<ResponseDto> uploadImage({required XFile imageFile}) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse("$_baseUrl/sales/upload-image"),
      );

      final bytes = await imageFile.readAsBytes();
      final mediaType = _resolveImageMediaType(imageFile);

      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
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
      debugPrint('ERROR uploadImage: $e');
      debugPrint('StackTrace: $stackTrace');
      return ResponseDto(success: false, message: "Gagal mengunggah gambar.");
    }
  }

  static Future<ResponseDto> removeImage({
    String? uploadedPath,
    String? productId,
  }) async {
    try {
      final Map<String, String> queryParams = {};

      if (uploadedPath != null && uploadedPath.isNotEmpty) {
        queryParams['filename'] = uploadedPath.split('/').last;
      } else if (productId != null && productId.isNotEmpty) {
        queryParams['id'] = productId;
      } else {
        return ResponseDto(
          success: false,
          message: "Parameter gambar atau ID produk tidak valid.",
        );
      }

      final uri = Uri.parse(
        "$_baseUrl/sales/remove-image",
      ).replace(queryParameters: queryParams);

      final response = await http.delete(uri);
      final Map<String, dynamic> decoded = jsonDecode(response.body);
      return ResponseDto.fromJson(decoded);
    } catch (e, stackTrace) {
      debugPrint('ERROR removeImage: $e');
      debugPrint('StackTrace: $stackTrace');
      return ResponseDto(
        success: false,
        message: "Gagal menghapus gambar produk.",
      );
    }
  }

  static Future<ResponseDto> createProduct({
    required String code,
    String? customerName,
    String? customerPhone,
    required String totalPrice,
    String? proofPayment,
    required String paymentMethod,
    String? discount,
    String? notes,
    SaleStatus status = SaleStatus.draft,
    required SaleDetailDto saleDetails,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$_baseUrl/sales"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "code": code,
          "customerName": customerName,
          "customerPhone": customerPhone,
          "totalPrice": int.tryParse(totalPrice) ?? totalPrice,
          "proofPayment": proofPayment,
          "paymentMethod": paymentMethod,
          "discount": int.tryParse(discount!) ?? discount,
          "notes": (notes != null && notes.isNotEmpty) ? notes : null,
          "status": status,
          "saleDetails": saleDetails,
        }),
      );

      final Map<String, dynamic> decoded = jsonDecode(response.body);
      return ResponseDto.fromJson(decoded);
    } catch (e, stackTrace) {
      debugPrint('ERROR createProduct: $e');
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
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (startDate != null) {
        queryParams['startDate'] = startDate.toString();
      }
      if (endDate != null) {
        queryParams['endDate'] = endDate.toString();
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

  static Future<ResponseDto> updateProduct({
    required String id,
    required String code,
    String? customerName,
    String? customerPhone,
    required String totalPrice,
    String? proofPayment,
    required String paymentMethod,
    String? discount,
    String? notes,
    SaleStatus status = SaleStatus.draft,
    required SaleDetailDto saleDetails,
  }) async {
    try {
      final response = await http.put(
        Uri.parse("$_baseUrl/sales/$id"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "code": code,
          "customerName": customerName,
          "customerPhone": customerPhone,
          "totalPrice": int.tryParse(totalPrice) ?? totalPrice,
          "proofPayment": proofPayment,
          "paymentMethod": paymentMethod,
          "discount": int.tryParse(discount!) ?? discount,
          "notes": (notes != null && notes.isNotEmpty) ? notes : null,
          "status": status,
          "saleDetails": saleDetails,
        }),
      );

      final Map<String, dynamic> decoded = jsonDecode(response.body);
      return ResponseDto.fromJson(decoded);
    } catch (e, stackTrace) {
      debugPrint('ERROR updateProduct: $e');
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
      debugPrint('ERROR updateStatus: $e');
      debugPrint('StackTrace: $stackTrace');
      return ResponseDto(
        success: false,
        message: "Gagal menyimpan data, terjadi kesalahan pada sistem.",
      );
    }
  }
}
