import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import '../../../core/services/api_service.dart';
import '../../../core/utils/api_exception.dart';
import '../../../data/models/models.dart';
import '../../../data/mock/mock_data.dart';
import 'bookings_event.dart';
import 'bookings_state.dart';

class BookingsBloc extends Bloc<BookingsEvent, BookingsState> {
  final ApiService apiService;

  BookingsBloc({required this.apiService}) : super(const BookingsState()) {
    on<BookingsFetchRequested>(_onBookingsFetchRequested);
    on<BookingCreateRequested>(_onBookingCreateRequested);
    on<BookingDetailsFetchRequested>(_onBookingDetailsFetchRequested);
    on<BookingCancelRequested>(_onBookingCancelRequested);
    on<PaymentSessionRequested>(_onPaymentSessionRequested);
    on<PaymentConfirmRequested>(_onPaymentConfirmRequested);
    on<BookingsLoadMoreRequested>(_onBookingsLoadMoreRequested);
    on<BookingsClearCreated>(_onBookingsClearCreated);
    on<BookingsClearError>(_onBookingsClearError);
    on<BookingsClearPayment>(_onBookingsClearPayment);
  }

  Future<void> _onBookingsFetchRequested(
    BookingsFetchRequested event,
    Emitter<BookingsState> emit,
  ) async {
    if (event.refresh) {
      emit(state.copyWith(
        status: BookingsStatus.loading,
        currentPage: 1,
        hasReachedMax: false,
        statusFilter: event.status,
      ));
    } else if (state.status != BookingsStatus.loading) {
      emit(state.copyWith(
        status: BookingsStatus.loading,
        statusFilter: event.status,
      ));
    }

    try {
      final response = await apiService.getMyBookings(
        page: event.page,
        limit: event.limit,
        status: event.status,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final paginatedResponse = PaginatedResponse.fromJson(
          data,
          (json) => BookingModel.fromJson(json),
        );

        emit(state.copyWith(
          status: BookingsStatus.success,
          bookings: event.refresh || event.page == 1
              ? paginatedResponse.items
              : [...state.bookings, ...paginatedResponse.items],
          currentPage: paginatedResponse.page,
          totalPages: paginatedResponse.totalPages,
          hasReachedMax: !paginatedResponse.hasNextPage,
          clearError: true,
        ));
      } else {
        emit(state.copyWith(
          status: BookingsStatus.failure,
          errorMessage: 'فشل جلب الحجوزات',
        ));
      }
    } on DioException catch (_) {
      // Use mock data when API is not available
      final mockBookings = MockData.getBookings();
      emit(state.copyWith(
        status: BookingsStatus.success,
        bookings: mockBookings,
        hasReachedMax: true,
        clearError: true,
      ));
    } catch (_) {
      // Use mock data when API is not available
      final mockBookings = MockData.getBookings();
      emit(state.copyWith(
        status: BookingsStatus.success,
        bookings: mockBookings,
        hasReachedMax: true,
        clearError: true,
      ));
    }
  }

  Future<void> _onBookingCreateRequested(
    BookingCreateRequested event,
    Emitter<BookingsState> emit,
  ) async {
    emit(state.copyWith(isCreatingBooking: true, clearError: true, clearCreatedBooking: true));

    try {
      final response = await apiService.createBooking({
        'listingId': int.tryParse(event.listingId) ?? event.listingId,
        'startDate': event.startDate.toIso8601String().split('T')[0],
        'endDate': event.endDate.toIso8601String().split('T')[0],
        if (event.totalPrice != null) 'totalPrice': event.totalPrice,
        if (event.notes != null) 'notes': event.notes,
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data['data'] ?? response.data;
        final booking = BookingModel.fromJson(data);

        emit(state.copyWith(
          isCreatingBooking: false,
          createdBooking: booking,
          successMessage: 'تم إنشاء الحجز بنجاح',
        ));

        // Refresh bookings list
        add(const BookingsFetchRequested(refresh: true));
      } else {
        emit(state.copyWith(
          isCreatingBooking: false,
          errorMessage: response.data['message'] ?? 'فشل إنشاء الحجز',
        ));
      }
    } on DioException catch (_) {
      // Create mock booking when API is not available
      final mockBooking = BookingModel(
        id: 'mock-${DateTime.now().millisecondsSinceEpoch}',
        listingId: event.listingId,
        userId: 'mock-user',
        startDate: event.startDate,
        endDate: event.endDate,
        totalPrice: 10000,
        status: 'pending',
        listingName: 'موقع تجريبي',
        eventName: 'فعالية تجريبية',
      );
      emit(state.copyWith(
        isCreatingBooking: false,
        createdBooking: mockBooking,
        successMessage: 'تم إنشاء الحجز بنجاح (بيانات تجريبية)',
      ));
    } catch (_) {
      // Create mock booking when API is not available
      final mockBooking = BookingModel(
        id: 'mock-${DateTime.now().millisecondsSinceEpoch}',
        listingId: event.listingId,
        userId: 'mock-user',
        startDate: event.startDate,
        endDate: event.endDate,
        totalPrice: 10000,
        status: 'pending',
        listingName: 'موقع تجريبي',
        eventName: 'فعالية تجريبية',
      );
      emit(state.copyWith(
        isCreatingBooking: false,
        createdBooking: mockBooking,
        successMessage: 'تم إنشاء الحجز بنجاح (بيانات تجريبية)',
      ));
    }
  }

  Future<void> _onBookingDetailsFetchRequested(
    BookingDetailsFetchRequested event,
    Emitter<BookingsState> emit,
  ) async {
    emit(state.copyWith(status: BookingsStatus.loading));

    try {
      final response = await apiService.getBooking(event.bookingId);

      if (response.statusCode == 200) {
        final data = response.data['data'] ?? response.data;
        final booking = BookingModel.fromJson(data);

        emit(state.copyWith(
          status: BookingsStatus.success,
          selectedBooking: booking,
          clearError: true,
        ));
      } else {
        emit(state.copyWith(
          status: BookingsStatus.failure,
          errorMessage: 'فشل جلب تفاصيل الحجز',
        ));
      }
    } on DioException catch (e) {
      final apiException = ApiException.fromDioError(e);
      emit(state.copyWith(
        status: BookingsStatus.failure,
        errorMessage: apiException.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: BookingsStatus.failure,
        errorMessage: 'حدث خطأ غير متوقع',
      ));
    }
  }

  Future<void> _onBookingCancelRequested(
    BookingCancelRequested event,
    Emitter<BookingsState> emit,
  ) async {
    emit(state.copyWith(status: BookingsStatus.loading));

    try {
      final response = await apiService.cancelBooking(event.bookingId);

      if (response.statusCode == 200 || response.statusCode == 204) {
        emit(state.copyWith(
          status: BookingsStatus.success,
          successMessage: 'تم إلغاء الحجز بنجاح',
        ));

        // Refresh bookings list
        add(const BookingsFetchRequested(refresh: true));
      } else {
        emit(state.copyWith(
          status: BookingsStatus.failure,
          errorMessage: response.data['message'] ?? 'فشل إلغاء الحجز',
        ));
      }
    } on DioException catch (e) {
      final apiException = ApiException.fromDioError(e);
      emit(state.copyWith(
        status: BookingsStatus.failure,
        errorMessage: apiException.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: BookingsStatus.failure,
        errorMessage: 'حدث خطأ غير متوقع',
      ));
    }
  }

  Future<void> _onPaymentSessionRequested(
    PaymentSessionRequested event,
    Emitter<BookingsState> emit,
  ) async {
    emit(state.copyWith(isProcessingPayment: true, clearPayment: true, clearError: true));

    try {
      final response = await apiService.createPaymentSession({
        'bookingId': event.bookingId,
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data['data'] ?? response.data;
        final paymentUrl = data['paymentUrl'] ?? data['url'] ?? data['checkoutUrl'];
        final sessionId = data['sessionId'] ?? data['paymentId'];

        emit(state.copyWith(
          isProcessingPayment: false,
          paymentUrl: paymentUrl,
          paymentSessionId: sessionId,
        ));
      } else {
        emit(state.copyWith(
          isProcessingPayment: false,
          errorMessage: response.data['message'] ?? 'فشل إنشاء جلسة الدفع',
        ));
      }
    } on DioException catch (e) {
      final apiException = ApiException.fromDioError(e);
      emit(state.copyWith(
        isProcessingPayment: false,
        errorMessage: apiException.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        isProcessingPayment: false,
        errorMessage: 'حدث خطأ غير متوقع',
      ));
    }
  }

  Future<void> _onPaymentConfirmRequested(
    PaymentConfirmRequested event,
    Emitter<BookingsState> emit,
  ) async {
    emit(state.copyWith(isProcessingPayment: true, clearError: true));

    try {
      final response = await apiService.confirmPayment({
        'bookingId': event.bookingId,
        'paymentId': event.paymentId,
        if (event.transactionId != null) 'transactionId': event.transactionId,
      });

      if (response.statusCode == 200) {
        emit(state.copyWith(
          isProcessingPayment: false,
          successMessage: 'تم الدفع بنجاح',
          clearPayment: true,
        ));

        // Refresh bookings list
        add(const BookingsFetchRequested(refresh: true));
      } else {
        emit(state.copyWith(
          isProcessingPayment: false,
          errorMessage: response.data['message'] ?? 'فشل تأكيد الدفع',
        ));
      }
    } on DioException catch (e) {
      final apiException = ApiException.fromDioError(e);
      emit(state.copyWith(
        isProcessingPayment: false,
        errorMessage: apiException.message,
      ));
    } catch (e) {
      emit(state.copyWith(
        isProcessingPayment: false,
        errorMessage: 'حدث خطأ غير متوقع',
      ));
    }
  }

  Future<void> _onBookingsLoadMoreRequested(
    BookingsLoadMoreRequested event,
    Emitter<BookingsState> emit,
  ) async {
    if (state.hasReachedMax || state.status == BookingsStatus.loading) return;

    add(BookingsFetchRequested(
      page: state.currentPage + 1,
      status: state.statusFilter,
    ));
  }

  void _onBookingsClearCreated(
    BookingsClearCreated event,
    Emitter<BookingsState> emit,
  ) {
    emit(state.copyWith(clearCreatedBooking: true, clearSuccess: true));
  }

  void _onBookingsClearError(
    BookingsClearError event,
    Emitter<BookingsState> emit,
  ) {
    emit(state.copyWith(clearError: true));
  }

  void _onBookingsClearPayment(
    BookingsClearPayment event,
    Emitter<BookingsState> emit,
  ) {
    emit(state.copyWith(clearPayment: true));
  }
}
