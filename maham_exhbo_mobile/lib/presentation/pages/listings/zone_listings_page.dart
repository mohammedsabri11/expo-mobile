import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../core/config/app_theme.dart';
import '../../../data/models/models.dart';
import '../../bloc/listings/listings_bloc.dart';
import '../../bloc/listings/listings_event.dart';
import '../../bloc/listings/listings_state.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';
import '../../widgets/empty_state_widget.dart';

class ZoneListingsPage extends StatefulWidget {
  final String zoneId;
  const ZoneListingsPage({super.key, required this.zoneId});

  @override
  State<ZoneListingsPage> createState() => _ZoneListingsPageState();
}

class _ZoneListingsPageState extends State<ZoneListingsPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<ListingsBloc>().add(ListingsSearchRequested(
      zoneId: widget.zoneId,
      refresh: true,
    ));
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<ListingsBloc>().add(const ListingsLoadMoreRequested());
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
        appBar: AppBar(title: const Text('المواقع المتاحة')),
        body: BlocBuilder<ListingsBloc, ListingsState>(
          builder: (context, state) {
            if (state.status == ListingsStatus.loading && state.listings.isEmpty) {
              return const LoadingWidget(message: 'جاري تحميل المواقع...');
            }

            if (state.status == ListingsStatus.failure && state.listings.isEmpty) {
              return AppErrorWidget(
                message: state.errorMessage ?? 'فشل تحميل المواقع',
                onRetry: () {
                  context.read<ListingsBloc>().add(ListingsSearchRequested(
                    zoneId: widget.zoneId,
                    refresh: true,
                  ));
                },
              );
            }

            if (state.listings.isEmpty) {
              return const NoListingsWidget();
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<ListingsBloc>().add(ListingsSearchRequested(
                  zoneId: widget.zoneId,
                  refresh: true,
                ));
              },
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: state.hasReachedMax
                    ? state.listings.length
                    : state.listings.length + 1,
                itemBuilder: (context, index) {
                  if (index >= state.listings.length) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  final listing = state.listings[index];
                  return _ListingCard(listing: listing);
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  final ListingModel listing;

  const _ListingCard({required this.listing});

  Color get _listingColor {
    final colors = [
      AppColors.info,
      AppColors.secondary,
      AppColors.warning,
      AppColors.primary,
    ];
    return colors[listing.id.hashCode % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final priceFormatted = NumberFormat('#,###', 'ar').format(listing.basePrice);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/listing/${listing.id}'),
        child: Row(
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: _listingColor,
                image: listing.images != null && listing.images!.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(listing.images!.first),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: listing.images == null || listing.images!.isEmpty
                  ? Icon(Icons.storefront, color: Colors.white.withOpacity(0.5))
                  : null,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            listing.displayName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        _StatusBadge(status: listing.status),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (listing.area != null)
                      Text(
                        '${listing.area!.toStringAsFixed(0)} متر مربع',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    const SizedBox(height: 8),
                    Text(
                      '$priceFormatted ريال/شهر',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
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
      case 'available':
        return AppColors.success;
      case 'reserved':
        return AppColors.warning;
      case 'occupied':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  String get _label {
    switch (status) {
      case 'available':
        return 'متاح';
      case 'reserved':
        return 'محجوز';
      case 'occupied':
        return 'مشغول';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        _label,
        style: TextStyle(color: _color, fontSize: 10),
      ),
    );
  }
}
