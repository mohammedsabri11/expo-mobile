import 'package:equatable/equatable.dart';

abstract class EventsEvent extends Equatable {
  const EventsEvent();

  @override
  List<Object?> get props => [];
}

class EventsFetchRequested extends EventsEvent {
  final int page;
  final int limit;
  final String? status;
  final String? search;
  final bool refresh;

  const EventsFetchRequested({
    this.page = 1,
    this.limit = 10,
    this.status,
    this.search,
    this.refresh = false,
  });

  @override
  List<Object?> get props => [page, limit, status, search, refresh];
}

class FeaturedEventsFetchRequested extends EventsEvent {
  final int limit;

  const FeaturedEventsFetchRequested({this.limit = 5});

  @override
  List<Object?> get props => [limit];
}

class EventDetailsFetchRequested extends EventsEvent {
  final String eventId;

  const EventDetailsFetchRequested({required this.eventId});

  @override
  List<Object?> get props => [eventId];
}

class EventZonesFetchRequested extends EventsEvent {
  final String eventId;

  const EventZonesFetchRequested({required this.eventId});

  @override
  List<Object?> get props => [eventId];
}

class EventsLoadMoreRequested extends EventsEvent {
  const EventsLoadMoreRequested();
}

class EventsClearError extends EventsEvent {
  const EventsClearError();
}
