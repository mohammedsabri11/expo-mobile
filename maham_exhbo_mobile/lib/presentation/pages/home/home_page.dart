import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../core/config/app_theme.dart';
import '../../../data/models/models.dart';
import '../../../data/mock/mock_data.dart';
import '../../bloc/events/events_bloc.dart';
import '../../bloc/events/events_event.dart';
import '../../bloc/events/events_state.dart';
import '../../widgets/loading_widget.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Maham Exhbo'),
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () {},
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            context.read<EventsBloc>().add(const FeaturedEventsFetchRequested());
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome Section
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryLight],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'مرحباً بك',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'اكتشف أفضل المواقع في الفعاليات',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.primary,
                          ),
                          onPressed: () => context.go('/events'),
                          child: const Text('استعرض الفعاليات'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Featured Events Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'الفعاليات المميزة',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    TextButton(
                      onPressed: () => context.go('/events'),
                      child: const Text('عرض الكل'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                BlocBuilder<EventsBloc, EventsState>(
                  builder: (context, state) {
                    if (state.status == EventsStatus.loading && state.featuredEvents.isEmpty) {
                      return const SizedBox(
                        height: 200,
                        child: LoadingWidget(),
                      );
                    }

                    if (state.featuredEvents.isEmpty) {
                      return SizedBox(
                        height: 200,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.event_busy,
                                size: 48,
                                color: AppColors.textSecondary.withOpacity(0.5),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'لا توجد فعاليات متاحة',
                                style: TextStyle(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return SizedBox(
                      height: 200,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: state.featuredEvents.length,
                        itemBuilder: (context, index) {
                          final event = state.featuredEvents[index];
                          return _FeaturedEventCard(event: event);
                        },
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),

                // Featured Listings Section (Premium Carousel)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.star, color: AppColors.warning, size: 20),
                        const SizedBox(width: 4),
                        const Text(
                          'المواقع المميزة',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Premium',
                        style: TextStyle(
                          color: AppColors.warning,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 220,
                  child: _FeaturedListingsCarousel(),
                ),
                const SizedBox(height: 24),

                // Quick Stats
                const Text(
                  'إحصائيات سريعة',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                BlocBuilder<EventsBloc, EventsState>(
                  builder: (context, state) {
                    final totalListings = state.events.fold<int>(
                      0,
                      (sum, event) => sum + (event.listingsCount ?? 0),
                    );
                    final activeEvents = state.events.where((e) => e.isActive).length;

                    return Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            icon: Icons.storefront,
                            title: totalListings > 0 ? '+$totalListings' : '+500',
                            subtitle: 'موقع متاح',
                            color: AppColors.secondary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.event,
                            title: activeEvents > 0 ? '$activeEvents' : '12',
                            subtitle: 'فعالية نشطة',
                            color: AppColors.info,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeaturedEventCard extends StatelessWidget {
  final EventModel event;

  const _FeaturedEventCard({required this.event});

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
    return Container(
      width: 280,
      margin: const EdgeInsets.only(left: 12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.go('/events/${event.id}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 120,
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
                          size: 48,
                          color: Colors.white.withOpacity(0.5),
                        ),
                      )
                    : null,
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.displayName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      event.location ?? 'الرياض',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedListingsCarousel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final featuredListings = MockData.getFeaturedListings();

    if (featuredListings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.star_outline,
              size: 48,
              color: AppColors.textSecondary.withOpacity(0.5),
            ),
            const SizedBox(height: 8),
            Text(
              'لا توجد مواقع مميزة حالياً',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: featuredListings.length > 6 ? 6 : featuredListings.length,
      itemBuilder: (context, index) {
        final listing = featuredListings[index];
        return _FeaturedListingCard(listing: listing);
      },
    );
  }
}

class _FeaturedListingCard extends StatelessWidget {
  final ListingModel listing;

  const _FeaturedListingCard({required this.listing});

  Color get _cardColor {
    final colors = [
      AppColors.warning,
      AppColors.info,
      AppColors.secondary,
      AppColors.primary,
    ];
    return colors[listing.id.hashCode % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final priceFormatted = NumberFormat('#,###', 'ar').format(listing.basePrice);

    return Container(
      width: 200,
      margin: const EdgeInsets.only(left: 12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        elevation: 4,
        shadowColor: _cardColor.withOpacity(0.3),
        child: InkWell(
          onTap: () => context.push('/listing/${listing.id}'),
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image with gradient overlay
                  Container(
                    height: 100,
                    decoration: BoxDecoration(
                      color: _cardColor,
                      image: listing.images != null && listing.images!.isNotEmpty
                          ? DecorationImage(
                              image: NetworkImage(listing.images!.first),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.3),
                          ],
                        ),
                      ),
                      child: listing.images == null || listing.images!.isEmpty
                          ? Center(
                              child: Icon(
                                Icons.storefront,
                                size: 40,
                                color: Colors.white.withOpacity(0.5),
                              ),
                            )
                          : null,
                    ),
                  ),
                  // Content
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          listing.displayName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          listing.eventName ?? '',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '$priceFormatted ر.س',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: _cardColor,
                                fontSize: 13,
                              ),
                            ),
                            if (listing.rating != null)
                              Row(
                                children: [
                                  const Icon(Icons.star, color: AppColors.warning, size: 14),
                                  const SizedBox(width: 2),
                                  Text(
                                    listing.rating!.toStringAsFixed(1),
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              // Featured Badge
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.warning,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.warning.withOpacity(0.4),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star, color: Colors.white, size: 12),
                      SizedBox(width: 2),
                      Text(
                        'مميز',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
