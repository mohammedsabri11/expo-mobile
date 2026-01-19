import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:url_launcher/url_launcher.dart';
import '../../../core/config/app_theme.dart';
import '../../../data/models/models.dart';
import '../../bloc/bookings/bookings_bloc.dart';
import '../../bloc/bookings/bookings_event.dart';
import '../../bloc/bookings/bookings_state.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';
import '../../widgets/empty_state_widget.dart';

class MyBookingsPage extends StatefulWidget {
  const MyBookingsPage({super.key});

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<BookingsBloc>().add(const BookingsFetchRequested(refresh: true));
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<BookingsBloc>().add(const BookingsLoadMoreRequested());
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
        appBar: AppBar(title: const Text('حجوزاتي')),
        body: BlocConsumer<BookingsBloc, BookingsState>(
          listener: (context, state) {
            if (state.paymentUrl != null && state.paymentUrl!.isNotEmpty) {
              _openPaymentUrl(state.paymentUrl!);
              context.read<BookingsBloc>().add(const BookingsClearPayment());
            }
            if (state.errorMessage != null && !state.isProcessingPayment) {
              showErrorSnackBar(context, state.errorMessage!);
              context.read<BookingsBloc>().add(const BookingsClearError());
            }
            if (state.successMessage != null) {
              showSuccessSnackBar(context, state.successMessage!);
              context.read<BookingsBloc>().add(const BookingsClearCreated());
            }
          },
          builder: (context, state) {
            if (state.status == BookingsStatus.loading && state.bookings.isEmpty) {
              return const LoadingWidget(message: 'جاري تحميل الحجوزات...');
            }

            if (state.status == BookingsStatus.failure && state.bookings.isEmpty) {
              return AppErrorWidget(
                message: state.errorMessage ?? 'فشل تحميل الحجوزات',
                onRetry: () {
                  context.read<BookingsBloc>().add(const BookingsFetchRequested(refresh: true));
                },
              );
            }

            if (state.bookings.isEmpty) {
              return NoBookingsWidget(
                onAction: () => context.go('/events'),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<BookingsBloc>().add(const BookingsFetchRequested(refresh: true));
              },
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: state.hasReachedMax
                    ? state.bookings.length
                    : state.bookings.length + 1,
                itemBuilder: (context, index) {
                  if (index >= state.bookings.length) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  final booking = state.bookings[index];
                  return _BookingCard(
                    booking: booking,
                    isProcessingPayment: state.isProcessingPayment,
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _openPaymentUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

class _BookingCard extends StatelessWidget {
  final BookingModel booking;
  final bool isProcessingPayment;

  const _BookingCard({
    required this.booking,
    this.isProcessingPayment = false,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('yyyy/MM/dd', 'ar');
    final priceFormatted = NumberFormat('#,###', 'ar').format(booking.totalPrice);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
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
                    booking.listingName != null
                        ? 'موقع ${booking.listingName}'
                        : 'حجز #${booking.id.substring(0, 8)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                _StatusBadge(status: booking.status),
              ],
            ),
            const SizedBox(height: 8),
            if (booking.eventName != null)
              Text(
                booking.eventName!,
                style: TextStyle(color: AppColors.textSecondary),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 14, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text(
                  '${dateFormat.format(booking.startDate)} - ${dateFormat.format(booking.endDate)}',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$priceFormatted ريال',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                _buildActionButton(context),
              ],
            ),
            if (booking.isRejected && booking.rejectionReason != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, size: 16, color: AppColors.error),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'سبب الرفض: ${booking.rejectionReason}',
                        style: const TextStyle(color: AppColors.error, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context) {
    if (booking.canPay) {
      return ElevatedButton(
        onPressed: isProcessingPayment
            ? null
            : () {
                context.read<BookingsBloc>().add(
                  PaymentSessionRequested(bookingId: booking.id),
                );
              },
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        child: isProcessingPayment
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('الدفع'),
      );
    }

    if (booking.isPending) {
      return OutlinedButton(
        onPressed: () => _showCancelDialog(context),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.error,
          side: const BorderSide(color: AppColors.error),
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        child: const Text('إلغاء'),
      );
    }

    return const SizedBox.shrink();
  }

  void _showCancelDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('إلغاء الحجز'),
          content: const Text('هل أنت متأكد من إلغاء هذا الحجز؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('لا'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                context.read<BookingsBloc>().add(
                  BookingCancelRequested(bookingId: booking.id),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
              ),
              child: const Text('نعم، إلغاء'),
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
      case 'pending':
        return AppColors.warning;
      case 'approved':
        return AppColors.info;
      case 'paid':
        return AppColors.success;
      case 'rejected':
        return AppColors.error;
      case 'cancelled':
        return AppColors.textSecondary;
      case 'completed':
        return AppColors.success;
      default:
        return AppColors.textSecondary;
    }
  }

  String get _label {
    switch (status) {
      case 'pending':
        return 'قيد المراجعة';
      case 'approved':
        return 'تمت الموافقة';
      case 'paid':
        return 'مدفوع';
      case 'rejected':
        return 'مرفوض';
      case 'cancelled':
        return 'ملغي';
      case 'completed':
        return 'مكتمل';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        _label,
        style: TextStyle(color: _color, fontSize: 12),
      ),
    );
  }
}
