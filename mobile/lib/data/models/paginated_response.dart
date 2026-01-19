import 'package:equatable/equatable.dart';

class PaginatedResponse<T> extends Equatable {
  final List<T> items;
  final int total;
  final int page;
  final int limit;
  final int totalPages;
  final bool hasNextPage;
  final bool hasPreviousPage;

  const PaginatedResponse({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
    required this.hasNextPage,
    required this.hasPreviousPage,
  });

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    final data = json['data'];
    final meta = json['meta'] ?? json['pagination'] ?? json;

    List<dynamic> itemsList;
    if (data is List) {
      itemsList = data;
    } else if (data is Map && data['items'] is List) {
      itemsList = data['items'];
    } else if (json['items'] is List) {
      itemsList = json['items'];
    } else {
      itemsList = [];
    }

    final total = meta['total'] ?? meta['totalItems'] ?? itemsList.length;
    final page = meta['page'] ?? meta['currentPage'] ?? 1;
    final limit = meta['limit'] ?? meta['perPage'] ?? meta['pageSize'] ?? 10;
    final totalPages = meta['totalPages'] ?? meta['lastPage'] ??
        (total / limit).ceil();

    return PaginatedResponse(
      items: itemsList.map((item) => fromJsonT(item as Map<String, dynamic>)).toList(),
      total: total is int ? total : int.tryParse(total.toString()) ?? 0,
      page: page is int ? page : int.tryParse(page.toString()) ?? 1,
      limit: limit is int ? limit : int.tryParse(limit.toString()) ?? 10,
      totalPages: totalPages is int ? totalPages : int.tryParse(totalPages.toString()) ?? 1,
      hasNextPage: meta['hasNextPage'] ?? (page < totalPages),
      hasPreviousPage: meta['hasPreviousPage'] ?? (page > 1),
    );
  }

  factory PaginatedResponse.empty() {
    return const PaginatedResponse(
      items: [],
      total: 0,
      page: 1,
      limit: 10,
      totalPages: 0,
      hasNextPage: false,
      hasPreviousPage: false,
    );
  }

  PaginatedResponse<T> copyWith({
    List<T>? items,
    int? total,
    int? page,
    int? limit,
    int? totalPages,
    bool? hasNextPage,
    bool? hasPreviousPage,
  }) {
    return PaginatedResponse<T>(
      items: items ?? this.items,
      total: total ?? this.total,
      page: page ?? this.page,
      limit: limit ?? this.limit,
      totalPages: totalPages ?? this.totalPages,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      hasPreviousPage: hasPreviousPage ?? this.hasPreviousPage,
    );
  }

  bool get isEmpty => items.isEmpty;
  bool get isNotEmpty => items.isNotEmpty;

  @override
  List<Object?> get props => [
        items,
        total,
        page,
        limit,
        totalPages,
        hasNextPage,
        hasPreviousPage,
      ];
}
