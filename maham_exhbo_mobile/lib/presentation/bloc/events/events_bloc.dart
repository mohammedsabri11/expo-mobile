import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import '../../../core/services/api_service.dart';
import '../../../core/utils/api_exception.dart';
import '../../../data/models/models.dart';
import '../../../data/mock/mock_data.dart';
import 'events_event.dart';
import 'events_state.dart';

class EventsBloc extends Bloc<EventsEvent, EventsState> {
  final ApiService apiService;

  EventsBloc({required this.apiService}) : super(const EventsState()) {
    on<EventsFetchRequested>(_onEventsFetchRequested);
    on<FeaturedEventsFetchRequested>(_onFeaturedEventsFetchRequested);
    on<EventDetailsFetchRequested>(_onEventDetailsFetchRequested);
    on<EventZonesFetchRequested>(_onEventZonesFetchRequested);
    on<EventsLoadMoreRequested>(_onEventsLoadMoreRequested);
    on<EventsClearError>(_onEventsClearError);
  }

  Future<void> _onEventsFetchRequested(
    EventsFetchRequested event,
    Emitter<EventsState> emit,
  ) async {
    if (event.refresh) {
      emit(state.copyWith(
        status: EventsStatus.loading,
        currentPage: 1,
        hasReachedMax: false,
        searchQuery: event.search,
        statusFilter: event.status,
      ));
    } else if (state.status != EventsStatus.loading) {
      emit(state.copyWith(
        status: EventsStatus.loading,
        searchQuery: event.search,
        statusFilter: event.status,
      ));
    }

    try {
      final response = await apiService.getEvents(
        page: event.page,
        limit: event.limit,
        status: event.status,
        search: event.search,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final paginatedResponse = PaginatedResponse.fromJson(
          data,
          (json) => EventModel.fromJson(json),
        );

        emit(state.copyWith(
          status: EventsStatus.success,
          events: event.refresh || event.page == 1
              ? paginatedResponse.items
              : [...state.events, ...paginatedResponse.items],
          currentPage: paginatedResponse.page,
          totalPages: paginatedResponse.totalPages,
          hasReachedMax: !paginatedResponse.hasNextPage,
          clearError: true,
        ));
      } else {
        emit(state.copyWith(
          status: EventsStatus.failure,
          errorMessage: 'فشل جلب الفعاليات',
        ));
      }
    } on DioException catch (_) {
      // Use mock data when API is not available
      final mockEvents = MockData.getEvents();
      emit(state.copyWith(
        status: EventsStatus.success,
        events: mockEvents,
        hasReachedMax: true,
        clearError: true,
      ));
    } catch (_) {
      // Use mock data when API is not available
      final mockEvents = MockData.getEvents();
      emit(state.copyWith(
        status: EventsStatus.success,
        events: mockEvents,
        hasReachedMax: true,
        clearError: true,
      ));
    }
  }

  Future<void> _onFeaturedEventsFetchRequested(
    FeaturedEventsFetchRequested event,
    Emitter<EventsState> emit,
  ) async {
    try {
      final response = await apiService.getFeaturedEvents(limit: event.limit);

      if (response.statusCode == 200) {
        final data = response.data;
        List<EventModel> featuredEvents;

        if (data['data'] is List) {
          featuredEvents = (data['data'] as List)
              .map((json) => EventModel.fromJson(json))
              .toList();
        } else {
          final paginatedResponse = PaginatedResponse.fromJson(
            data,
            (json) => EventModel.fromJson(json),
          );
          featuredEvents = paginatedResponse.items;
        }

        emit(state.copyWith(
          featuredEvents: featuredEvents,
        ));
      }
    } catch (_) {
      // Use mock data when API is not available
      final mockFeatured = MockData.getFeaturedEvents();
      emit(state.copyWith(featuredEvents: mockFeatured));
    }
  }

  Future<void> _onEventDetailsFetchRequested(
    EventDetailsFetchRequested event,
    Emitter<EventsState> emit,
  ) async {
    emit(state.copyWith(status: EventsStatus.loading));

    try {
      final response = await apiService.getEvent(event.eventId);

      if (response.statusCode == 200) {
        final data = response.data['data'] ?? response.data;
        final eventModel = EventModel.fromJson(data);

        emit(state.copyWith(
          status: EventsStatus.success,
          selectedEvent: eventModel,
          clearError: true,
        ));

        // Also fetch zones
        add(EventZonesFetchRequested(eventId: event.eventId));
      } else {
        emit(state.copyWith(
          status: EventsStatus.failure,
          errorMessage: 'فشل جلب تفاصيل الفعالية',
        ));
      }
    } on DioException catch (_) {
      // Use mock data when API is not available
      final mockEvent = MockData.getEventById(event.eventId);
      if (mockEvent != null) {
        emit(state.copyWith(
          status: EventsStatus.success,
          selectedEvent: mockEvent,
          clearError: true,
        ));
        add(EventZonesFetchRequested(eventId: event.eventId));
      } else {
        emit(state.copyWith(
          status: EventsStatus.failure,
          errorMessage: 'لم يتم العثور على الفعالية',
        ));
      }
    } catch (_) {
      // Use mock data when API is not available
      final mockEvent = MockData.getEventById(event.eventId);
      if (mockEvent != null) {
        emit(state.copyWith(
          status: EventsStatus.success,
          selectedEvent: mockEvent,
          clearError: true,
        ));
        add(EventZonesFetchRequested(eventId: event.eventId));
      } else {
        emit(state.copyWith(
          status: EventsStatus.failure,
          errorMessage: 'لم يتم العثور على الفعالية',
        ));
      }
    }
  }

  Future<void> _onEventZonesFetchRequested(
    EventZonesFetchRequested event,
    Emitter<EventsState> emit,
  ) async {
    try {
      final response = await apiService.getEventWithZones(event.eventId);

      if (response.statusCode == 200) {
        final data = response.data['data'] ?? response.data;
        List<ZoneModel> zones = [];

        // Zones are nested within maps: event.maps[].zones[]
        if (data['maps'] is List) {
          for (final map in data['maps']) {
            if (map['zones'] is List) {
              zones.addAll(
                (map['zones'] as List)
                    .map((json) => ZoneModel.fromJson(json as Map<String, dynamic>))
                    .toList(),
              );
            }
          }
        } else if (data['data'] is List) {
          // Direct zones list
          zones = (data['data'] as List)
              .map((json) => ZoneModel.fromJson(json))
              .toList();
        } else if (data is List) {
          zones = data
              .map((json) => ZoneModel.fromJson(json as Map<String, dynamic>))
              .toList();
        }

        emit(state.copyWith(zones: zones));
      }
    } catch (_) {
      // Use mock data when API is not available
      final mockZones = MockData.getZones(event.eventId);
      emit(state.copyWith(zones: mockZones));
    }
  }

  Future<void> _onEventsLoadMoreRequested(
    EventsLoadMoreRequested event,
    Emitter<EventsState> emit,
  ) async {
    if (state.hasReachedMax || state.status == EventsStatus.loading) return;

    add(EventsFetchRequested(
      page: state.currentPage + 1,
      search: state.searchQuery,
      status: state.statusFilter,
    ));
  }

  void _onEventsClearError(
    EventsClearError event,
    Emitter<EventsState> emit,
  ) {
    emit(state.copyWith(clearError: true));
  }
}
