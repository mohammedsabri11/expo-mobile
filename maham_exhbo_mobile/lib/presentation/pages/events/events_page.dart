import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/app_theme.dart';
import '../../../data/models/models.dart';
import '../../bloc/events/events_bloc.dart';
import '../../bloc/events/events_event.dart';
import '../../bloc/events/events_state.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';
import '../../widgets/empty_state_widget.dart';

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<EventsBloc>().add(const EventsLoadMoreRequested());
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('الفعاليات')),
        body: BlocBuilder<EventsBloc, EventsState>(
          builder: (context, state) {
            if (state.status == EventsStatus.loading && state.events.isEmpty) {
              return const LoadingWidget(message: 'جاري تحميل الفعاليات...');
            }

            if (state.status == EventsStatus.failure && state.events.isEmpty) {
              return AppErrorWidget(
                message: state.errorMessage ?? 'فشل تحميل الفعاليات',
                onRetry: () {
                  context.read<EventsBloc>().add(const EventsFetchRequested(refresh: true));
                },
              );
            }

            if (state.events.isEmpty) {
              return NoEventsWidget(
                onRefresh: () {
                  context.read<EventsBloc>().add(const EventsFetchRequested(refresh: true));
                },
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<EventsBloc>().add(const EventsFetchRequested(refresh: true));
              },
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: state.hasReachedMax
                    ? state.events.length
                    : state.events.length + 1,
                itemBuilder: (context, index) {
                  if (index >= state.events.length) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  final event = state.events[index];
                  return _EventCard(event: event);
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final EventModel event;

  const _EventCard({required this.event});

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
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go('/events/${event.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 160,
              decoration: BoxDecoration(
                color: _eventColor,
                image: event.imageUrl != null
                    ? DecorationImage(
                        image: NetworkImage(event.imageUrl!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: event.imageUrl == null
                  ? Center(
                      child: Icon(
                        Icons.event,
                        size: 64,
                        color: Colors.white.withOpacity(0.5),
                      ),
                    )
                  : null,
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.displayName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    event.displayDescription,
                    style: TextStyle(color: AppColors.textSecondary),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 16, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        event.location ?? 'الرياض',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                      const Spacer(),
                      _StatusBadge(status: event.status),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  Color get _color {
    switch (status) {
      case 'active':
        return AppColors.success;
      case 'upcoming':
        return AppColors.info;
      case 'completed':
        return AppColors.textSecondary;
      default:
        return AppColors.warning;
    }
  }

  String get _label {
    switch (status) {
      case 'active':
        return 'نشطة';
      case 'upcoming':
        return 'قادمة';
      case 'completed':
        return 'منتهية';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _label,
        style: TextStyle(color: _color, fontSize: 12),
      ),
    );
  }
}
