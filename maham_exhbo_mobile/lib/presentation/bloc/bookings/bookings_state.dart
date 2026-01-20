import 'package:equatable/equatable.dart';
import '../../../data/models/models.dart';

enum BookingsStatus { initial, loading, success, failure }

class BookingsState extends Equatable {
  final BookingsStatus status;
  final List<BookingModel> bookings;
  final BookingModel? selectedBooking;
  final BookingModel? createdBooking;
  final String? paymentUrl;
  final String? paymentSessionId;
  final String? errorMessage;
  final String? successMessage;
  final int currentPage;
  final int totalPages;
  final bool hasReachedMax;
  final bool isCreatingBooking;
  final bool isProcessingPayment;
  final String? statusFilter;

  const BookingsState({
    this.status = BookingsStatus.initial,
    this.bookings = const [],
    this.selectedBooking,
    this.createdBooking,
    this.paymentUrl,
    this.paymentSessionId,
    this.errorMessage,
    this.successMessage,
    this.currentPage = 1,
    this.totalPages = 1,
    this.hasReachedMax = false,
    this.isCreatingBooking = false,
    this.isProcessingPayment = false,
    this.statusFilter,
  });

  BookingsState copyWith({
    BookingsStatus? status,
    List<BookingModel>? bookings,
    BookingModel? selectedBooking,
    BookingModel? createdBooking,
    String? paymentUrl,
    String? paymentSessionId,
    String? errorMessage,
    String? successMessage,
    int? currentPage,
    int? totalPages,
    bool? hasReachedMax,
    bool? isCreatingBooking,
    bool? isProcessingPayment,
    String? statusFilter,
    bool clearSelectedBooking = false,
    bool clearCreatedBooking = false,
    bool clearPayment = false,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return BookingsState(
      status: status ?? this.status,
      bookings: bookings ?? this.bookings,
      selectedBooking: clearSelectedBooking ? null : (selectedBooking ?? this.selectedBooking),
      createdBooking: clearCreatedBooking ? null : (createdBooking ?? this.createdBooking),
      paymentUrl: clearPayment ? null : (paymentUrl ?? this.paymentUrl),
      paymentSessionId: clearPayment ? null : (paymentSessionId ?? this.paymentSessionId),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isCreatingBooking: isCreatingBooking ?? this.isCreatingBooking,
      isProcessingPayment: isProcessingPayment ?? this.isProcessingPayment,
      statusFilter: statusFilter ?? this.statusFilter,
    );
  }

  bool get isLoading => status == BookingsStatus.loading;
  bool get isSuccess => status == BookingsStatus.success;
  bool get isFailure => status == BookingsStatus.failure;
  bool get isEmpty => bookings.isEmpty && status == BookingsStatus.success;
  bool get hasPaymentUrl => paymentUrl != null && paymentUrl!.isNotEmpty;

  @override
  List<Object?> get props => [
        status,
        bookings,
        selectedBooking,
        createdBooking,
        paymentUrl,
        paymentSessionId,
        errorMessage,
        successMessage,
        currentPage,
        totalPages,
        hasReachedMax,
        isCreatingBooking,
        isProcessingPayment,
        statusFilter,
      ];
}
