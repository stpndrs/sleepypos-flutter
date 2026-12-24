class AuthSession {
  static String? token;
  static String? name;
  static String? role;

  static bool get isLoggedIn => token != null && token!.isNotEmpty;

  static void set({
    required String tokenValue,
    String? userName,
    String? userRole,
  }) {
    token = tokenValue;
    name = userName;
    role = userRole;
  }

  static void clear() {
    token = null;
    name = null;
    role = null;
  }

  static Map<String, String> authHeaders({
    Map<String, String>? extra,
  }) {
    final headers = <String, String>{...?extra};
    if (isLoggedIn) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }
}
