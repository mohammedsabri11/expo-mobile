import 'package:equatable/equatable.dart';
import '../../../data/models/models.dart';

enum EventsStatus { initial, loading, success, failure }

class EventsState extends Equatable {
  final EventsStatus status;
  final List<EventModel> events;
  final List<EventModel> featuredEvents;
  final EventModel? selectedEvent;
  final List<ZoneModel> zones;
  final String? errorMessage;
  final int currentPage;
  final int totalPages;
  final bool hasReachedMax;
  final String? searchQuery;
  final String? statusFilter;

  const EventsState({
    this.status = EventsStatus.initial,
    this.events = const [],
    this.featuredEvents = const [],
    this.selectedEvent,
    this.zones = const [],
    this.errorMessage,
    this.currentPage = 1,
    this.totalPages = 1,
    this.hasReachedMax = false,
    this.searchQuery,
    this.statusFilter,
  });

  EventsState copyWith({
    EventsStatus? status,
    List<EventModel>? events,
    List<EventModel>? featuredEvents,
    EventModel? selectedEvent,
    List<ZoneModel>? zones,
    String? errorMessage,
    int? currentPage,
    int? totalPages,
    bool? hasReachedMax,
    String? searchQuery,
    String? statusFilter,
    bool clearSelectedEvent = false,
    bool clearError = false,
  }) {
    return EventsState(
      status: status ?? this.status,
      events: events ?? this.events,
      featuredEvents: featuredEvents ?? this.featuredEvents,
      selectedEvent: clearSelectedEvent ? null : (selectedEvent ?? this.selectedEvent),
      zones: zones ?? this.zones,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter: statusFilter ?? this.statusFilter,
    );
  }

  bool get isLoading => status == EventsStatus.loading;
  bool get isSuccess => status == EventsStatus.success;
  bool get isFailure => status == EventsStatus.failure;
  bool get isEmpty => events.isEmpty && status == EventsStatus.success;

  @override
  List<Object?> get props => [
        status,
        events,
        featuredEvents,
        selectedEvent,
        zones,
        errorMessage,
        currentPage,
        totalPages,
        hasReachedMax,
        searchQuery,
        statusFilter,
      ];
}
