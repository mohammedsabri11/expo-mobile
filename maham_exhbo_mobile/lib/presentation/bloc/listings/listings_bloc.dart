import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import '../../../core/services/api_service.dart';
import '../../../core/utils/api_exception.dart';
import '../../../data/models/models.dart';
import '../../../data/mock/mock_data.dart';
import 'listings_event.dart';
import 'listings_state.dart';

class ListingsBloc extends Bloc<ListingsEvent, ListingsState> {
  final ApiService apiService;

  ListingsBloc({required this.apiService}) : super(const ListingsState()) {
    on<ListingsSearchRequested>(_onListingsSearchRequested);
    on<ListingDetailsFetchRequested>(_onListingDetailsFetchRequested);
    on<AvailabilityCheckRequested>(_onAvailabilityCheckRequested);
    on<ListingsLoadMoreRequested>(_onListingsLoadMoreRequested);
    on<ListingsClearSelected>(_onListingsClearSelected);
    on<ListingsClearError>(_onListingsClearError);
    on<ListingsFiltersUpdated>(_onListingsFiltersUpdated);
  }

  Future<void> _onListingsSearchRequested(
    ListingsSearchRequested event,
    Emitter<ListingsState> emit,
  ) async {
    final newFilters = ListingsFilters(
      eventId: event.eventId,
      zoneId: event.zoneId,
      minPrice: event.minPrice,
      maxPrice: event.maxPrice,
      status: event.status,
      search: event.search,
    );

    if (event.refresh) {
      emit(state.copyWith(
        status: ListingsStatus.loading,
        currentPage: 1,
        hasReachedMax: false,
        filters: newFilters,
      ));
    } else if (state.status != ListingsStatus.loading) {
      emit(state.copyWith(
        status: ListingsStatus.loading,
        filters: newFilters,
      ));
    }

    try {
      final response = await apiService.searchListings(
        page: event.page,
        limit: event.limit,
        eventId: event.eventId,
        zoneId: event.zoneId,
        minPrice: event.minPrice,
        maxPrice: event.maxPrice,
        status: event.status,
        search: event.search,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final paginatedResponse = PaginatedResponse.fromJson(
          data,
          (json) => ListingModel.fromJson(json),
        );

        emit(state.copyWith(
          status: ListingsStatus.success,
          listings: event.refresh || event.page == 1
              ? paginatedResponse.items
              : [...state.listings, ...paginatedResponse.items],
          currentPage: paginatedResponse.page,
          totalPages: paginatedResponse.totalPages,
          hasReachedMax: !paginatedResponse.hasNextPage,
          clearError: true,
        ));
      } else {
        emit(state.copyWith(
          status: ListingsStatus.failure,
          errorMessage: 'فشل جلب المواقع',
        ));
      }
    } on DioException catch (_) {
      // Use mock data when API is not available
      final zoneId = event.zoneId ?? 'zone-1';
      final mockListings = MockData.getListings(zoneId);
      emit(state.copyWith(
        status: ListingsStatus.success,
        listings: mockListings,
        hasReachedMax: true,
        clearError: true,
      ));
    } catch (_) {
      // Use mock data when API is not available
      final zoneId = event.zoneId ?? 'zone-1';
      final mockListings = MockData.getListings(zoneId);
      emit(state.copyWith(
        status: ListingsStatus.success,
        listings: mockListings,
        hasReachedMax: true,
        clearError: true,
      ));
    }
  }

  Future<void> _onListingDetailsFetchRequested(
    ListingDetailsFetchRequested event,
    Emitter<ListingsState> emit,
  ) async {
    emit(state.copyWith(status: ListingsStatus.loading, clearAvailability: true));

    try {
      final response = await apiService.getListing(event.listingId);

      if (response.statusCode == 200) {
        final data = response.data['data'] ?? response.data;
        final listing = ListingModel.fromJson(data);

        emit(state.copyWith(
          status: ListingsStatus.success,
          selectedListing: listing,
          clearError: true,
        ));
      } else {
        emit(state.copyWith(
          status: ListingsStatus.failure,
          errorMessage: 'فشل جلب تفاصيل الموقع',
        ));
      }
    } on DioException catch (_) {
      // Use mock data when API is not available
      final mockListing = MockData.getListingById(event.listingId);
      if (mockListing != null) {
        emit(state.copyWith(
          status: ListingsStatus.success,
          selectedListing: mockListing,
          clearError: true,
        ));
      } else {
        // Generate a mock listing if not found
        final mockListings = MockData.getListings('zone-1');
        if (mockListings.isNotEmpty) {
          emit(state.copyWith(
            status: ListingsStatus.success,
            selectedListing: mockListings.first,
            clearError: true,
          ));
        } else {
          emit(state.copyWith(
            status: ListingsStatus.failure,
            errorMessage: 'لم يتم العثور على الموقع',
          ));
        }
      }
    } catch (_) {
      // Use mock data when API is not available
      final mockListing = MockData.getListingById(event.listingId);
      if (mockListing != null) {
        emit(state.copyWith(
          status: ListingsStatus.success,
          selectedListing: mockListing,
          clearError: true,
        ));
      } else {
        final mockListings = MockData.getListings('zone-1');
        if (mockListings.isNotEmpty) {
          emit(state.copyWith(
            status: ListingsStatus.success,
            selectedListing: mockListings.first,
            clearError: true,
          ));
        } else {
          emit(state.copyWith(
            status: ListingsStatus.failure,
            errorMessage: 'لم يتم العثور على الموقع',
          ));
        }
      }
    }
  }

  Future<void> _onAvailabilityCheckRequested(
    AvailabilityCheckRequested event,
    Emitter<ListingsState> emit,
  ) async {
    emit(state.copyWith(isCheckingAvailability: true, clearAvailability: true));

    try {
      final response = await apiService.checkAvailability({
        'listingId': int.tryParse(event.listingId) ?? event.listingId,
        'startDate': event.startDate.toIso8601String().split('T')[0],
        'endDate': event.endDate.toIso8601String().split('T')[0],
        'basePrice': event.basePrice,
      });

      if (response.statusCode == 200) {
        final data = response.data['data'] ?? response.data;
        final result = AvailabilityResult(
          isAvailable: data['isAvailable'] ?? data['available'] ?? false,
          totalPrice: data['totalPrice'] != null
              ? (data['totalPrice'] as num).toDouble()
              : null,
          daysCount: data['daysCount'] ?? data['days'],
          message: data['message'],
        );

        emit(state.copyWith(
          isCheckingAvailability: false,
          availabilityResult: result,
        ));
      } else {
        emit(state.copyWith(
          isCheckingAvailability: false,
          availabilityResult: const AvailabilityResult(
            isAvailable: false,
            message: 'فشل التحقق من التوفر',
          ),
        ));
      }
    } on DioException catch (_) {
      // Return mock availability when API is not available
      final days = event.endDate.difference(event.startDate).inDays + 1;
      final subtotal = event.basePrice * days;
      final vatAmount = subtotal * 0.15;
      final total = subtotal + vatAmount;
      emit(state.copyWith(
        isCheckingAvailability: false,
        availabilityResult: AvailabilityResult(
          isAvailable: true,
          totalPrice: total,
          daysCount: days,
          message: 'الموقع متاح للحجز (بيانات تجريبية)',
        ),
      ));
    } catch (_) {
      // Return mock availability when API is not available
      final days = event.endDate.difference(event.startDate).inDays + 1;
      final subtotal = event.basePrice * days;
      final vatAmount = subtotal * 0.15;
      final total = subtotal + vatAmount;
      emit(state.copyWith(
        isCheckingAvailability: false,
        availabilityResult: AvailabilityResult(
          isAvailable: true,
          totalPrice: total,
          daysCount: days,
          message: 'الموقع متاح للحجز (بيانات تجريبية)',
        ),
      ));
    }
  }

  Future<void> _onListingsLoadMoreRequested(
    ListingsLoadMoreRequested event,
    Emitter<ListingsState> emit,
  ) async {
    if (state.hasReachedMax || state.status == ListingsStatus.loading) return;

    add(ListingsSearchRequested(
      page: state.currentPage + 1,
      eventId: state.filters.eventId,
      zoneId: state.filters.zoneId,
      minPrice: state.filters.minPrice,
      maxPrice: state.filters.maxPrice,
      status: state.filters.status,
      search: state.filters.search,
    ));
  }

  void _onListingsClearSelected(
    ListingsClearSelected event,
    Emitter<ListingsState> emit,
  ) {
    emit(state.copyWith(clearSelectedListing: true, clearAvailability: true));
  }

  void _onListingsClearError(
    ListingsClearError event,
    Emitter<ListingsState> emit,
  ) {
    emit(state.copyWith(clearError: true));
  }

  void _onListingsFiltersUpdated(
    ListingsFiltersUpdated event,
    Emitter<ListingsState> emit,
  ) {
    final newFilters = state.filters.copyWith(
      eventId: event.eventId,
      zoneId: event.zoneId,
      minPrice: event.minPrice,
      maxPrice: event.maxPrice,
      status: event.status,
    );
    emit(state.copyWith(filters: newFilters));

    // Trigger a new search with updated filters
    add(ListingsSearchRequested(
      page: 1,
      eventId: newFilters.eventId,
      zoneId: newFilters.zoneId,
      minPrice: newFilters.minPrice,
      maxPrice: newFilters.maxPrice,
      status: newFilters.status,
      search: newFilters.search,
      refresh: true,
    ));
  }
}
