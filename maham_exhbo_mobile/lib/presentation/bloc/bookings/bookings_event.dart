import 'package:equatable/equatable.dart';

abstract class BookingsEvent extends Equatable {
  const BookingsEvent();

  @override
  List<Object?> get props => [];
}

class BookingsFetchRequested extends BookingsEvent {
  final int page;
  final int limit;
  final String? status;
  final bool refresh;

  const BookingsFetchRequested({
    this.page = 1,
    this.limit = 10,
    this.status,
    this.refresh = false,
  });

  @override
  List<Object?> get props => [page, limit, status, refresh];
}

class BookingCreateRequested extends BookingsEvent {
  final String listingId;
  final DateTime startDate;
  final DateTime endDate;
  final double? totalPrice;
  final String? notes;

  const BookingCreateRequested({
    required this.listingId,
    required this.startDate,
    required this.endDate,
    this.totalPrice,
    this.notes,
  });

  @override
  List<Object?> get props => [listingId, startDate, endDate, totalPrice, notes];
}

class BookingDetailsFetchRequested extends BookingsEvent {
  final String bookingId;

  const BookingDetailsFetchRequested({required this.bookingId});

  @override
  List<Object?> get props => [bookingId];
}

class BookingCancelRequested extends BookingsEvent {
  final String bookingId;

  const BookingCancelRequested({required this.bookingId});

  @override
  List<Object?> get props => [bookingId];
}

class PaymentSessionRequested extends BookingsEvent {
  final String bookingId;

  const PaymentSessionRequested({required this.bookingId});

  @override
  List<Object?> get props => [bookingId];
}

class PaymentConfirmRequested extends BookingsEvent {
  final String bookingId;
  final String paymentId;
  final String? transactionId;

  const PaymentConfirmRequested({
    required this.bookingId,
    required this.paymentId,
    this.transactionId,
  });

  @override
  List<Object?> get props => [bookingId, paymentId, transactionId];
}

class BookingsLoadMoreRequested extends BookingsEvent {
  const BookingsLoadMoreRequested();
}

class BookingsClearCreated extends BookingsEvent {
  const BookingsClearCreated();
}

class BookingsClearError extends BookingsEvent {
  const BookingsClearError();
}

class BookingsClearPayment extends BookingsEvent {
  const BookingsClearPayment();
}
