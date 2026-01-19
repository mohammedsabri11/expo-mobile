import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../core/config/app_theme.dart';
import '../../../data/models/models.dart';
import '../../bloc/events/events_bloc.dart';
import '../../bloc/events/events_event.dart';
import '../../bloc/events/events_state.dart';
import '../../bloc/listings/listings_bloc.dart';
import '../../bloc/listings/listings_event.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';
import '../../widgets/empty_state_widget.dart';

class EventDetailsPage extends StatefulWidget {
  final String eventId;
  const EventDetailsPage({super.key, required this.eventId});

  @override
  State<EventDetailsPage> createState() => _EventDetailsPageState();
}

class _EventDetailsPageState extends State<EventDetailsPage> {
  @override
  void initState() {
    super.initState();
    context.read<EventsBloc>().add(EventDetailsFetchRequested(eventId: widget.eventId));
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocBuilder<EventsBloc, EventsState>(
        builder: (context, state) {
          if (state.status == EventsStatus.loading && state.selectedEvent == null) {
            return Scaffold(
              appBar: AppBar(),
              body: const LoadingWidget(message: 'جاري تحميل تفاصيل الفعالية...'),
            );
          }

          if (state.status == EventsStatus.failure && state.selectedEvent == null) {
            return Scaffold(
              appBar: AppBar(),
              body: AppErrorWidget(
                message: state.errorMessage ?? 'فشل تحميل تفاصيل الفعالية',
                onRetry: () {
                  context.read<EventsBloc>().add(
                    EventDetailsFetchRequested(eventId: widget.eventId),
                  );
                },
              ),
            );
          }

          final event = state.selectedEvent;
          if (event == null) {
            return Scaffold(
              appBar: AppBar(),
              body: const AppErrorWidget(message: 'لم يتم العثور على الفعالية'),
            );
          }

          return _EventDetailsContent(event: event, zones: state.zones);
        },
      ),
    );
  }
}

class _EventDetailsContent extends StatelessWidget {
  final EventModel event;
  final List<ZoneModel> zones;

  const _EventDetailsContent({required this.event, required this.zones});

  Color get _eventColor {
    final colors = [
      AppColors.error,
      AppColors.info,
      AppColors.secondary,
      AppColors.warning,
      AppColors.primary,
    ];
    return colors[event.id.hashCode % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(event.displayName),
              background: Container(
                decoration: BoxDecoration(
                  color: _eventColor,
                  image: event.imageUrl != null
                      ? DecorationImage(
                          image: NetworkImage(event.imageUrl!),
                          fit: BoxFit.cover,
                          colorFilter: ColorFilter.mode(
                            Colors.black.withOpacity(0.3),
                            BlendMode.darken,
                          ),
                        )
                      : null,
                ),
                child: event.imageUrl == null
                    ? Icon(Icons.event, size: 80, color: Colors.white.withOpacity(0.3))
                    : null,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'عن الفعالية',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    event.displayDescription.isNotEmpty
                        ? event.displayDescription
                        : 'لا يوجد وصف متاح',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (event.startDate != null || event.endDate != null)
                        _InfoChip(
                          icon: Icons.calendar_today,
                          label: _formatDateRange(event.startDate, event.endDate),
                        ),
                      _InfoChip(
                        icon: Icons.location_on,
                        label: event.location ?? 'الرياض',
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'المناطق',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          if (zones.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: NoZonesWidget(),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final zone = zones[index];
                  return _ZoneCard(zone: zone, eventId: event.id);
                },
                childCount: zones.length,
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
      floatingActionButton: event.maps != null && event.maps!.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () {
                // Show map dialog or navigate to map view
                _showMapDialog(context, event.maps!);
              },
              icon: const Icon(Icons.map),
              label: const Text('عرض الخريطة'),
            )
          : null,
    );
  }

  String _formatDateRange(DateTime? start, DateTime? end) {
    final dateFormat = DateFormat('d MMMM', 'ar');
    if (start != null && end != null) {
      return '${dateFormat.format(start)} - ${dateFormat.format(end)}';
    } else if (start != null) {
      return 'من ${dateFormat.format(start)}';
    } else if (end != null) {
      return 'حتى ${dateFormat.format(end)}';
    }
    return 'غير محدد';
  }

  void _showMapDialog(BuildContext context, List<String> maps) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('خريطة الفعالية'),
        content: const Text('سيتم فتح الخريطة'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }
}

class _ZoneCard extends StatelessWidget {
  final ZoneModel zone;
  final String eventId;

  const _ZoneCard({required this.zone, required this.eventId});

  Color get _zoneColor {
    if (zone.colorHex != null) {
      try {
        return Color(int.parse(zone.colorHex!.replaceFirst('#', '0xFF')));
      } catch (_) {}
    }

    switch (zone.zoneType) {
      case 'food_court':
        return AppColors.warning;
      case 'retail':
        return AppColors.info;
      case 'entertainment':
        return AppColors.secondary;
      case 'services':
        return AppColors.primary;
      default:
        return AppColors.textSecondary;
    }
  }

  IconData get _zoneIcon {
    switch (zone.zoneType) {
      case 'food_court':
        return Icons.restaurant;
      case 'retail':
        return Icons.store;
      case 'entertainment':
        return Icons.sports_esports;
      case 'services':
        return Icons.miscellaneous_services;
      default:
        return Icons.place;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _zoneColor.withOpacity(0.2),
          child: Icon(_zoneIcon, color: _zoneColor),
        ),
        title: Text(zone.displayName),
        subtitle: Text('${zone.listingsCount ?? 0} موقع متاح'),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          // Navigate to zone listings
          context.read<ListingsBloc>().add(ListingsSearchRequested(
            zoneId: zone.id,
            eventId: eventId,
            refresh: true,
          ));
          context.push('/zone/${zone.id}/listings');
        },
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.border.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
