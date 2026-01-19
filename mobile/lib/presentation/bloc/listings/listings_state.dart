import 'package:equatable/equatable.dart';
import '../../../data/models/models.dart';

enum ListingsStatus { initial, loading, success, failure }

class ListingsFilters extends Equatable {
  final String? eventId;
  final String? zoneId;
  final double? minPrice;
  final double? maxPrice;
  final String? status;
  final String? search;

  const ListingsFilters({
    this.eventId,
    this.zoneId,
    this.minPrice,
    this.maxPrice,
    this.status,
    this.search,
  });

  ListingsFilters copyWith({
    String? eventId,
    String? zoneId,
    double? minPrice,
    double? maxPrice,
    String? status,
    String? search,
    bool clearEventId = false,
    bool clearZoneId = false,
    bool clearMinPrice = false,
    bool clearMaxPrice = false,
    bool clearStatus = false,
    bool clearSearch = false,
  }) {
    return ListingsFilters(
      eventId: clearEventId ? null : (eventId ?? this.eventId),
      zoneId: clearZoneId ? null : (zoneId ?? this.zoneId),
      minPrice: clearMinPrice ? null : (minPrice ?? this.minPrice),
      maxPrice: clearMaxPrice ? null : (maxPrice ?? this.maxPrice),
      status: clearStatus ? null : (status ?? this.status),
      search: clearSearch ? null : (search ?? this.search),
    );
  }

  bool get hasFilters =>
      eventId != null ||
      zoneId != null ||
      minPrice != null ||
      maxPrice != null ||
      status != null ||
      (search != null && search!.isNotEmpty);

  @override
  List<Object?> get props => [eventId, zoneId, minPrice, maxPrice, status, search];
}

class AvailabilityResult extends Equatable {
  final bool isAvailable;
  final double? totalPrice;
  final int? daysCount;
  final String? message;

  const AvailabilityResult({
    required this.isAvailable,
    this.totalPrice,
    this.daysCount,
    this.message,
  });

  @override
  List<Object?> get props => [isAvailable, totalPrice, daysCount, message];
}

class ListingsState extends Equatable {
  final ListingsStatus status;
  final List<ListingModel> listings;
  final ListingModel? selectedListing;
  final ListingsFilters filters;
  final AvailabilityResult? availabilityResult;
  final String? errorMessage;
  final int currentPage;
  final int totalPages;
  final bool hasReachedMax;
  final bool isCheckingAvailability;

  const ListingsState({
    this.status = ListingsStatus.initial,
    this.listings = const [],
    this.selectedListing,
    this.filters = const ListingsFilters(),
    this.availabilityResult,
    this.errorMessage,
    this.currentPage = 1,
    this.totalPages = 1,
    this.hasReachedMax = false,
    this.isCheckingAvailability = false,
  });

  ListingsState copyWith({
    ListingsStatus? status,
    List<ListingModel>? listings,
    ListingModel? selectedListing,
    ListingsFilters? filters,
    AvailabilityResult? availabilityResult,
    String? errorMessage,
    int? currentPage,
    int? totalPages,
    bool? hasReachedMax,
    bool? isCheckingAvailability,
    bool clearSelectedListing = false,
    bool clearAvailability = false,
    bool clearError = false,
  }) {
    return ListingsState(
      status: status ?? this.status,
      listings: listings ?? this.listings,
      selectedListing: clearSelectedListing ? null : (selectedListing ?? this.selectedListing),
      filters: filters ?? this.filters,
      availabilityResult: clearAvailability ? null : (availabilityResult ?? this.availabilityResult),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isCheckingAvailability: isCheckingAvailability ?? this.isCheckingAvailability,
    );
  }

  bool get isLoading => status == ListingsStatus.loading;
  bool get isSuccess => status == ListingsStatus.success;
  bool get isFailure => status == ListingsStatus.failure;
  bool get isEmpty => listings.isEmpty && status == ListingsStatus.success;

  @override
  List<Object?> get props => [
        status,
        listings,
        selectedListing,
        filters,
        availabilityResult,
        errorMessage,
        currentPage,
        totalPages,
        hasReachedMax,
        isCheckingAvailability,
      ];
}
