import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:sleepypos/dto/response_dto.dart';
import 'package:sleepypos/services/auth_session.dart';

class AuthController {
  static final String _baseUrl = dotenv.get('API_URL');

  static Future<ResponseDto> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      );

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final dto = ResponseDto.fromJson(decoded);
      if (dto.success && dto.data != null) {
        final items = dto.data!['items'];
        if (items is Map<String, dynamic>) {
          final token = items['accessToken'] as String?;
          final user = items['user'] as Map<String, dynamic>?;
          if (token != null && token.isNotEmpty) {
            AuthSession.set(
              tokenValue: token,
              userName: user?['name'] as String?,
              userRole: user?['role'] as String?,
            );
          }
        }
      }
      return dto;
    } catch (e, stackTrace) {
      debugPrint('ERROR login: $e');
      debugPrint('StackTrace: $stackTrace');
      return ResponseDto(
        success: false,
        message: 'Gagal login, periksa koneksi ke server.',
      );
    }
  }
}
