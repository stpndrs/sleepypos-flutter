class ResponseDto {
  bool success;
  String message;
  Map<String, dynamic>? data;
  Map<String, List<String>>? errors;

  ResponseDto({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  factory ResponseDto.fromJson(Map<String, dynamic> json) {
    return ResponseDto(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null
          ? Map<String, dynamic>.from(json['data'])
          : null,
      errors: json['errors'] != null
          ? (json['errors'] as Map<String, dynamic>).map(
              (key, value) => MapEntry(key, List<String>.from(value)),
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data,
      'errors': errors,
    };
  }
}
