class BaseResponse<T> {
  final int? status;
  final String? message;
  final T? data;

  BaseResponse({this.status, this.message, this.data});

  bool get isSuccess => status == 200 || status == 201;

  factory BaseResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic) fromJsonT,
  ) {
    return BaseResponse(
      status: json['statusCode'] as int? ?? json['status'] as int?,
      message: json['message'] as String?,
      data: json['data'] != null ? fromJsonT(json['data']) : null,
    );
  }
}

class PaginatedData<T> {
  final List<T> items;
  final int totalCount;
  final int pageIndex;
  final int pageSize;

  PaginatedData({
    required this.items,
    required this.totalCount,
    required this.pageIndex,
    required this.pageSize,
  });

  int get totalPages => pageSize > 0 ? (totalCount / pageSize).ceil() : 1;
  bool get hasNextPage => pageIndex < totalPages;

  factory PaginatedData.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    final rawItems = json['items'] as List<dynamic>? ?? [];
    return PaginatedData(
      items: rawItems.map((e) => fromJsonT(e as Map<String, dynamic>)).toList(),
      totalCount: json['totalCount'] as int? ?? 0,
      pageIndex: json['pageIndex'] as int? ?? 1,
      pageSize: json['pageSize'] as int? ?? 12,
    );
  }
}
