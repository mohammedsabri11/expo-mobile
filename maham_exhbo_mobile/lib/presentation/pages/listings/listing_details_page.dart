import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../core/config/app_theme.dart';
import '../../../data/models/models.dart';
import '../../bloc/listings/listings_bloc.dart';
import '../../bloc/listings/listings_event.dart';
import '../../bloc/listings/listings_state.dart';
import '../../bloc/bookings/bookings_bloc.dart';
import '../../bloc/bookings/bookings_event.dart';
import '../../bloc/bookings/bookings_state.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';

class ListingDetailsPage extends StatefulWidget {
  final String listingId;
  const ListingDetailsPage({super.key, required this.listingId});

  @override
  State<ListingDetailsPage> createState() => _ListingDetailsPageState();
}

class _ListingDetailsPageState extends State<ListingDetailsPage> {
  @override
  void initState() {
    super.initState();
    context.read<ListingsBloc>().add(
      ListingDetailsFetchRequested(listingId: widget.listingId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: BlocConsumer<BookingsBloc, BookingsState>(
        listener: (context, bookingsState) {
          if (bookingsState.createdBooking != null) {
            showSuccessSnackBar(context, 'تم إنشاء الحجز بنجاح');
            context.read<BookingsBloc>().add(const BookingsClearCreated());
          }
          if (bookingsState.errorMessage != null && bookingsState.isCreatingBooking == false) {
            showErrorSnackBar(context, bookingsState.errorMessage!);
            context.read<BookingsBloc>().add(const BookingsClearError());
          }
        },
        builder: (context, bookingsState) {
          return BlocBuilder<ListingsBloc, ListingsState>(
            builder: (context, state) {
              if (state.status == ListingsStatus.loading && state.selectedListing == null) {
                return Scaffold(
                  appBar: AppBar(),
                  body: const LoadingWidget(message: 'جاري تحميل تفاصيل الموقع...'),
                );
              }

              if (state.status == ListingsStatus.failure && state.selectedListing == null) {
                return Scaffold(
                  appBar: AppBar(),
                  body: AppErrorWidget(
                    message: state.errorMessage ?? 'فشل تحميل تفاصيل الموقع',
                    onRetry: () {
                      context.read<ListingsBloc>().add(
                        ListingDetailsFetchRequested(listingId: widget.listingId),
                      );
                    },
                  ),
                );
              }

              final listing = state.selectedListing;
              if (listing == null) {
                return Scaffold(
                  appBar: AppBar(),
                  body: const AppErrorWidget(message: 'لم يتم العثور على الموقع'),
                );
              }

              return _ListingDetailsContent(
                listing: listing,
                availabilityResult: state.availabilityResult,
                isCheckingAvailability: state.isCheckingAvailability,
                isCreatingBooking: bookingsState.isCreatingBooking,
              );
            },
          );
        },
      ),
    );
  }
}

class _ListingDetailsContent extends StatelessWidget {
  final ListingModel listing;
  final AvailabilityResult? availabilityResult;
  final bool isCheckingAvailability;
  final bool isCreatingBooking;

  const _ListingDetailsContent({
    required this.listing,
    this.availabilityResult,
    this.isCheckingAvailability = false,
    this.isCreatingBooking = false,
  });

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

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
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
                    ? Icon(Icons.storefront, size: 80, color: Colors.white.withOpacity(0.3))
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          listing.displayName,
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                      ),
                      _StatusBadge(status: listing.status),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${listing.zoneName ?? 'منطقة غير محددة'} - ${listing.eventName ?? 'فعالية غير محددة'}',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Price
                  Row(
                    children: [
                      const Text('السعر', style: TextStyle(fontWeight: FontWeight.w600)),
                      const Spacer(),
                      Text(
                        priceFormatted,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const Text(' ريال/شهر', style: TextStyle(color: AppColors.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Details
                  const Text('التفاصيل', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  if (listing.area != null)
                    _DetailRow(
                      icon: Icons.square_foot,
                      label: 'المساحة',
                      value: '${listing.area!.toStringAsFixed(0)} متر مربع',
                    ),
                  _DetailRow(
                    icon: Icons.numbers,
                    label: 'رقم الموقع',
                    value: listing.unitNumber,
                  ),
                  const SizedBox(height: 24),

                  // Amenities
                  if (listing.amenities != null && listing.amenities!.isNotEmpty) ...[
                    const Text('المرافق', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: listing.amenities!.map((amenity) {
                        return _AmenityChip(amenity: amenity);
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Description
                  if (listing.displayDescription.isNotEmpty) ...[
                    const Text('الوصف', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(
                      listing.displayDescription,
                      style: TextStyle(color: AppColors.textSecondary, height: 1.5),
                    ),
                  ],
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'السعر الإجمالي',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                  Text(
                    '$priceFormatted ريال',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: listing.isAvailable && !isCreatingBooking
                  ? () => _showBookingDialog(context)
                  : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: isCreatingBooking
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('طلب حجز'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showBookingDialog(BuildContext context) {
    DateTime? startDate;
    DateTime? endDate;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                  left: 16,
                  right: 16,
                  top: 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'طلب حجز',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      listing.displayName,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 24),

                    // Start Date
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.calendar_today),
                      title: const Text('تاريخ البداية'),
                      subtitle: Text(
                        startDate != null
                            ? DateFormat('yyyy/MM/dd', 'ar').format(startDate!)
                            : 'اختر التاريخ',
                        style: TextStyle(
                          color: startDate != null ? AppColors.primary : AppColors.textSecondary,
                        ),
                      ),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (date != null) {
                          setState(() {
                            startDate = date;
                            if (endDate != null && endDate!.isBefore(date)) {
                              endDate = null;
                            }
                          });
                        }
                      },
                    ),

                    // End Date
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.calendar_today),
                      title: const Text('تاريخ النهاية'),
                      subtitle: Text(
                        endDate != null
                            ? DateFormat('yyyy/MM/dd', 'ar').format(endDate!)
                            : 'اختر التاريخ',
                        style: TextStyle(
                          color: endDate != null ? AppColors.primary : AppColors.textSecondary,
                        ),
                      ),
                      onTap: startDate == null
                          ? null
                          : () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: startDate!.add(const Duration(days: 1)),
                                firstDate: startDate!.add(const Duration(days: 1)),
                                lastDate: DateTime.now().add(const Duration(days: 365)),
                              );
                              if (date != null) {
                                setState(() => endDate = date);
                              }
                            },
                    ),

                    const SizedBox(height: 24),

                    // Availability Status
                    BlocBuilder<ListingsBloc, ListingsState>(
                      builder: (context, state) {
                        if (state.isCheckingAvailability) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        if (state.availabilityResult != null) {
                          final result = state.availabilityResult!;
                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: result.isAvailable
                                  ? AppColors.success.withOpacity(0.1)
                                  : AppColors.error.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  result.isAvailable ? Icons.check_circle : Icons.cancel,
                                  color: result.isAvailable ? AppColors.success : AppColors.error,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        result.isAvailable ? 'متاح للحجز' : 'غير متاح',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: result.isAvailable
                                              ? AppColors.success
                                              : AppColors.error,
                                        ),
                                      ),
                                      if (result.totalPrice != null)
                                        Text(
                                          'الإجمالي: ${NumberFormat('#,###', 'ar').format(result.totalPrice)} ريال',
                                          style: TextStyle(color: AppColors.textSecondary),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return const SizedBox.shrink();
                      },
                    ),

                    const SizedBox(height: 24),

                    // Actions
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: startDate != null && endDate != null
                                ? () {
                                    context.read<ListingsBloc>().add(
                                      AvailabilityCheckRequested(
                                        listingId: listing.id,
                                        startDate: startDate!,
                                        endDate: endDate!,
                                        basePrice: listing.basePrice,
                                      ),
                                    );
                                  }
                                : null,
                            child: const Text('تحقق من التوفر'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: BlocBuilder<ListingsBloc, ListingsState>(
                            builder: (context, state) {
                              final canBook = startDate != null &&
                                  endDate != null &&
                                  state.availabilityResult?.isAvailable == true;

                              return ElevatedButton(
                                onPressed: canBook
                                    ? () {
                                        Navigator.pop(context);
                                        context.read<BookingsBloc>().add(
                                          BookingCreateRequested(
                                            listingId: listing.id,
                                            startDate: startDate!,
                                            endDate: endDate!,
                                            totalPrice: state.availabilityResult?.totalPrice,
                                          ),
                                        );
                                      }
                                    : null,
                                child: const Text('تأكيد الحجز'),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          },
        );
      },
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(_label, style: TextStyle(color: _color)),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _DetailRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: AppColors.textSecondary)),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _AmenityChip extends StatelessWidget {
  final String amenity;
  const _AmenityChip({required this.amenity});

  IconData get _icon {
    switch (amenity.toLowerCase()) {
      case 'wifi':
        return Icons.wifi;
      case 'electricity':
      case 'power':
        return Icons.power;
      case 'water':
        return Icons.water_drop;
      case 'ac':
      case 'air_conditioning':
        return Icons.ac_unit;
      case 'storage':
        return Icons.warehouse;
      case 'parking':
        return Icons.local_parking;
      default:
        return Icons.check_circle;
    }
  }

  String get _label {
    switch (amenity.toLowerCase()) {
      case 'wifi':
        return 'واي فاي';
      case 'electricity':
      case 'power':
        return 'كهرباء';
      case 'water':
        return 'مياه';
      case 'ac':
      case 'air_conditioning':
        return 'تكييف';
      case 'storage':
        return 'مستودع';
      case 'parking':
        return 'موقف';
      default:
        return amenity;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(_label, style: const TextStyle(color: AppColors.primary, fontSize: 12)),
        ],
      ),
    );
  }
}
