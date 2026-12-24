import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:sleepypos/controllers/purchase_controller.dart';

void main() {
  test('parses raw purchase upload response into ResponseDto', () {
    final res = PurchaseController.parseUploadResponse(
      http.Response(
        '{"message":"Gambar produk berhasil diunggah","data":{"filename":"product-1.png","path":"/uploads/products/purchases/product-1.png"}}',
        201,
      ),
      'Gagal mengunggah gambar produk.',
    );

    expect(res.success, isTrue);
    expect(res.data?['items']['path'],
        '/uploads/products/purchases/product-1.png');
  });

  test('keeps standard ResponseDto upload response', () {
    final res = PurchaseController.parseUploadResponse(
      http.Response(
        '{"success":true,"message":"ok","data":{"items":{"path":"/uploads/a.png"}}}',
        200,
      ),
      'fallback',
    );

    expect(res.success, isTrue);
    expect(res.data?['items']['path'], '/uploads/a.png');
  });

  test('surfaces Nest forbidden error message', () {
    final res = PurchaseController.parseUploadResponse(
      http.Response(
        '{"message":"You do not have permission to access this resource","error":"Forbidden","statusCode":403}',
        403,
      ),
      'Gagal mengunggah gambar produk.',
    );

    expect(res.success, isFalse);
    expect(res.message, 'You do not have permission to access this resource');
  });
}
