class ApiResponse<T> {
  const ApiResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  final bool success;
  final String message;
  final T data;

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic data) parseData,
  ) {
    return ApiResponse<T>(
      success: json['success'] as bool? ?? true,
      message: json['message']?.toString() ?? '',
      data: parseData(json['data']),
    );
  }
}
