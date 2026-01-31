class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final int? totalCount;

  ApiResponse({
    required this.success,
    this.message = '',
    this.data,
    this.totalCount,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromJsonT,
  ) {
    return ApiResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : null,
      totalCount: json['totalCount'],
    );
  }
}