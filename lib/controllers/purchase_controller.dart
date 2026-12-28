import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sleepypos/dto/response_dto.dart';
import 'package:sleepypos/models/purchase_model.dart';
import 'package:sleepypos/services/auth_session.dart';

class PurchaseController {
  static final String _baseUrl = dotenv.get('API_URL');

  static String? resolveImageUrl(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http')) return path;
    return '$_baseUrl$path';
  }

  static Map<String, String> _jsonHeaders() => AuthSession.authHeaders(
        extra: {'Content-Type': 'application/json'},
      );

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

  static Future<ResponseDto> getPurchases({
    String? search,
    int page = 1,
    int limit = 50,
  }) async {
    try {
      final query = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };
      if (search != null && search.trim().isNotEmpty) {
        query['search'] = search.trim();
      }
      final uri = Uri.parse('$_baseUrl/purchases').replace(queryParameters: query);
      final response = await http.get(uri, headers: _jsonHeaders());
      return ResponseDto.fromJson(jsonDecode(response.body));
    } catch (e, st) {
      debugPrint('ERROR getPurchases: $e');
      debugPrint('StackTrace: $st');
      return ResponseDto(success: false, message: 'Gagal memuat data pembelian.');
    }
  }

  static Future<ResponseDto> getPurchase({required String id}) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/purchases/$id'),
        headers: _jsonHeaders(),
      );
      return ResponseDto.fromJson(jsonDecode(response.body));
    } catch (e, st) {
      debugPrint('ERROR getPurchase: $e');
      debugPrint('StackTrace: $st');
      return ResponseDto(success: false, message: 'Gagal memuat detail pembelian.');
    }
  }

  static Future<ResponseDto> getTransactionCode() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/purchases/transaction-code'),
        headers: _jsonHeaders(),
      );
      return ResponseDto.fromJson(jsonDecode(response.body));
    } catch (e, st) {
      debugPrint('ERROR getTransactionCode: $e');
      debugPrint('StackTrace: $st');
      return ResponseDto(success: false, message: 'Gagal mengambil kode transaksi.');
    }
  }

  static Future<ResponseDto> createPurchase({
    required PurchaseModel purchase,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/purchases'),
        headers: _jsonHeaders(),
        body: jsonEncode(purchase.toJson()),
      );
      return ResponseDto.fromJson(jsonDecode(response.body));
    } catch (e, st) {
      debugPrint('ERROR createPurchase: $e');
      debugPrint('StackTrace: $st');
      return ResponseDto(success: false, message: 'Gagal menyimpan pembelian.');
    }
  }

  static Future<ResponseDto> updatePurchase({
    required String id,
    required PurchaseModel purchase,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/purchases/$id'),
        headers: _jsonHeaders(),
        body: jsonEncode(purchase.toJson()),
      );
      return ResponseDto.fromJson(jsonDecode(response.body));
    } catch (e, st) {
      debugPrint('ERROR updatePurchase: $e');
      debugPrint('StackTrace: $st');
      return ResponseDto(success: false, message: 'Gagal memperbarui pembelian.');
    }
  }

  static Future<ResponseDto> deletePurchase({required String id}) async {
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/purchases/$id'),
        headers: _jsonHeaders(),
      );
      return ResponseDto.fromJson(jsonDecode(response.body));
    } catch (e, st) {
      debugPrint('ERROR deletePurchase: $e');
      debugPrint('StackTrace: $st');
      return ResponseDto(success: false, message: 'Gagal menghapus pembelian.');
    }
  }

  // Upload endpoints return raw { message, data: { filename, path } } instead of ResponseDto.
  @visibleForTesting
  static ResponseDto parseUploadResponse(
    http.Response response,
    String fallbackMessage,
  ) {
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      return ResponseDto(success: false, message: fallbackMessage);
    }

    final rawMessage = decoded['message'];
    final message = rawMessage is List
        ? rawMessage.join(', ')
        : rawMessage?.toString() ?? '';
    final rawData = decoded['data'];

    final success = decoded['success'] == true ||
        (decoded['success'] == null &&
            response.statusCode >= 200 &&
            response.statusCode < 300 &&
            rawData is Map<String, dynamic> &&
            rawData['path'] != null);

    if (!success) {
      return ResponseDto(
        success: false,
        message: message.isNotEmpty ? message : fallbackMessage,
      );
    }

    final items = rawData is Map<String, dynamic> && rawData.containsKey('items')
        ? rawData['items']
        : rawData;

    return ResponseDto(
      success: true,
      message: message.isNotEmpty ? message : fallbackMessage,
      data: items is Map<String, dynamic> ? {'items': items} : null,
    );
  }

  static Future<ResponseDto> uploadProductImage({required XFile imageFile}) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/purchases/upload-product-image'),
      );
      request.headers.addAll(AuthSession.authHeaders());
      final bytes = await imageFile.readAsBytes();
      request.files.add(
        http.MultipartFile.fromBytes(
          'productImage',
          bytes,
          filename: imageFile.name,
          contentType: _resolveImageMediaType(imageFile),
        ),
      );
      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);
      return parseUploadResponse(response, 'Gagal mengunggah gambar produk.');
    } catch (e, st) {
      debugPrint('ERROR uploadProductImage: $e');
      debugPrint('StackTrace: $st');
      return ResponseDto(success: false, message: 'Gagal mengunggah gambar produk.');
    }
  }

  static Future<ResponseDto> removeProductImage({required String path}) async {
    try {
      final filename = path.split('/').last;
      final uri = Uri.parse('$_baseUrl/purchases/remove-product-image')
          .replace(queryParameters: {'filename': filename});
      final response = await http.delete(uri, headers: _jsonHeaders());
      return ResponseDto.fromJson(jsonDecode(response.body));
    } catch (e, st) {
      debugPrint('ERROR removeProductImage: $e');
      debugPrint('StackTrace: $st');
      return ResponseDto(success: false, message: 'Gagal menghapus gambar produk.');
    }
  }

  static Future<ResponseDto> uploadPaymentProof({required XFile imageFile}) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/purchases/upload-proof'),
      );
      request.headers.addAll(AuthSession.authHeaders());
      final bytes = await imageFile.readAsBytes();
      request.files.add(
        http.MultipartFile.fromBytes(
          'paymentProof',
          bytes,
          filename: imageFile.name,
          contentType: _resolveImageMediaType(imageFile),
        ),
      );
      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);
      return parseUploadResponse(response, 'Gagal mengunggah bukti pembayaran.');
    } catch (e, st) {
      debugPrint('ERROR uploadPaymentProof: $e');
      debugPrint('StackTrace: $st');
      return ResponseDto(success: false, message: 'Gagal mengunggah bukti pembayaran.');
    }
  }

  static Future<ResponseDto> removePaymentProof({String? id, String? filename}) async {
    try {
      final query = <String, String>{};
      if (id != null && id.isNotEmpty) query['id'] = id;
      if (filename != null && filename.isNotEmpty) query['filename'] = filename;
      final uri = Uri.parse('$_baseUrl/purchases/remove-proof')
          .replace(queryParameters: query);
      final response = await http.delete(uri, headers: _jsonHeaders());
      return ResponseDto.fromJson(jsonDecode(response.body));
    } catch (e, st) {
      debugPrint('ERROR removePaymentProof: $e');
      debugPrint('StackTrace: $st');
      return ResponseDto(success: false, message: 'Gagal menghapus bukti pembayaran.');
    }
  }
}
