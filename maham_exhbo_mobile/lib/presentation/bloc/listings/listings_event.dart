import 'package:equatable/equatable.dart';

abstract class ListingsEvent extends Equatable {
  const ListingsEvent();

  @override
  List<Object?> get props => [];
}

class ListingsSearchRequested extends ListingsEvent {
  final int page;
  final int limit;
  final String? eventId;
  final String? zoneId;
  final double? minPrice;
  final double? maxPrice;
  final String? status;
  final String? search;
  final bool refresh;

  const ListingsSearchRequested({
    this.page = 1,
    this.limit = 10,
    this.eventId,
    this.zoneId,
    this.minPrice,
    this.maxPrice,
    this.status,
    this.search,
    this.refresh = false,
  });

  @override
  List<Object?> get props => [
        page,
        limit,
        eventId,
        zoneId,
        minPrice,
        maxPrice,
        status,
        search,
        refresh,
      ];
}

class ListingDetailsFetchRequested extends ListingsEvent {
  final String listingId;

  const ListingDetailsFetchRequested({required this.listingId});

  @override
  List<Object?> get props => [listingId];
}

class AvailabilityCheckRequested extends ListingsEvent {
  final String listingId;
  final DateTime startDate;
  final DateTime endDate;
  final double basePrice;

  const AvailabilityCheckRequested({
    required this.listingId,
    required this.startDate,
    required this.endDate,
    required this.basePrice,
  });

  @override
  List<Object?> get props => [listingId, startDate, endDate, basePrice];
}

class ListingsLoadMoreRequested extends ListingsEvent {
  const ListingsLoadMoreRequested();
}

class ListingsClearSelected extends ListingsEvent {
  const ListingsClearSelected();
}

class ListingsClearError extends ListingsEvent {
  const ListingsClearError();
}

class ListingsFiltersUpdated extends ListingsEvent {
  final String? eventId;
  final String? zoneId;
  final double? minPrice;
  final double? maxPrice;
  final String? status;

  const ListingsFiltersUpdated({
    this.eventId,
    this.zoneId,
    this.minPrice,
    this.maxPrice,
    this.status,
  });

  @override
  List<Object?> get props => [eventId, zoneId, minPrice, maxPrice, status];
}
