import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:dio/dio.dart';
import 'storage_service.dart';

class ApiService {
  // Use 10.0.2.2 for Android emulator, localhost for web/iOS simulator
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:3000/api/v1';
    }
    // For mobile platforms
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:3000/api/v1'; // Android emulator
    }
    return 'http://localhost:3000/api/v1'; // iOS simulator
  }

  late final Dio _dio;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await StorageService.getToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          // Token expired, try to refresh
          final refreshed = await _refreshToken();
          if (refreshed) {
            // Retry the request
            return handler.resolve(await _retry(error.requestOptions));
          }
        }
        return handler.next(error);
      },
    ));
  }

  Future<bool> _refreshToken() async {
    try {
      final refreshToken = await StorageService.getRefreshToken();
      if (refreshToken == null) return false;

      final response = await _dio.post('/auth/refresh', data: {
        'refreshToken': refreshToken,
      });

      if (response.statusCode == 200) {
        await StorageService.saveToken(response.data['data']['accessToken']);
        await StorageService.saveRefreshToken(response.data['data']['refreshToken']);
        return true;
      }
    } catch (e) {
      await StorageService.clearAuth();
    }
    return false;
  }

  Future<Response<dynamic>> _retry(RequestOptions requestOptions) async {
    final token = await StorageService.getToken();
    final options = Options(
      method: requestOptions.method,
      headers: {...requestOptions.headers, 'Authorization': 'Bearer $token'},
    );
    return _dio.request(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: options,
    );
  }

  // Auth
  Future<Response> register(Map<String, dynamic> data) => _dio.post('/auth/register', data: data);
  Future<Response> login(Map<String, dynamic> data) => _dio.post('/auth/login', data: data);
  Future<Response> logout() => _dio.post('/auth/logout');
  Future<Response> getMe() => _dio.get('/auth/me');

  // User Profile
  Future<Response> getProfile() => _dio.get('/users/profile');
  Future<Response> updateProfile(Map<String, dynamic> data) => _dio.put('/users/profile', data: data);

  // Events
  Future<Response> getEvents({
    int page = 1,
    int limit = 10,
    String? status,
    String? search,
  }) {
    final params = <String, dynamic>{
      'page': page,
      'limit': limit,
    };
    if (status != null) params['status'] = status;
    if (search != null && search.isNotEmpty) params['search'] = search;
    return _dio.get('/events', queryParameters: params);
  }

  Future<Response> getEvent(String id) => _dio.get('/events/$id');

  Future<Response> getActiveEvents() => _dio.get('/events/active');

  Future<Response> getFeaturedEvents({int limit = 5}) {
    return _dio.get('/events/active');
  }

  Future<Response> getEventWithZones(String eventId) => _dio.get('/events/$eventId/zones');

  // Zones
  Future<Response> getZones(String eventId) => _dio.get('/events/$eventId/zones');

  Future<Response> getZone(String id) => _dio.get('/zones/$id');

  Future<Response> getZoneListings(String zoneId, {
    int page = 1,
    int limit = 10,
    String? status,
  }) {
    final params = <String, dynamic>{
      'page': page,
      'limit': limit,
      'zoneId': zoneId,
    };
    if (status != null) params['status'] = status;
    return _dio.get('/listings', queryParameters: params);
  }

  // Listings
  Future<Response> searchListings({
    int page = 1,
    int limit = 10,
    String? eventId,
    String? zoneId,
    double? minPrice,
    double? maxPrice,
    String? status,
    String? search,
  }) {
    final params = <String, dynamic>{
      'page': page,
      'limit': limit,
    };
    if (eventId != null) params['eventId'] = eventId;
    if (zoneId != null) params['zoneId'] = zoneId;
    if (minPrice != null) params['minPrice'] = minPrice;
    if (maxPrice != null) params['maxPrice'] = maxPrice;
    if (status != null) params['status'] = status;
    if (search != null && search.isNotEmpty) params['search'] = search;
    return _dio.get('/listings', queryParameters: params);
  }

  Future<Response> getListing(String id) => _dio.get('/listings/$id');

  // Bookings
  Future<Response> checkAvailability(Map<String, dynamic> data) =>
      _dio.post('/bookings/check-availability', data: data);

  Future<Response> createBooking(Map<String, dynamic> data) =>
      _dio.post('/bookings', data: data);

  Future<Response> getMyBookings({
    int page = 1,
    int limit = 10,
    String? status,
  }) {
    final params = <String, dynamic>{
      'page': page,
      'limit': limit,
    };
    if (status != null) params['status'] = status;
    return _dio.get('/bookings/my', queryParameters: params);
  }

  Future<Response> getBooking(String id) => _dio.get('/bookings/$id');

  Future<Response> cancelBooking(String id) => _dio.post('/bookings/$id/cancel');

  Future<Response> createReview(String bookingId, Map<String, dynamic> data) =>
      _dio.post('/bookings/$bookingId/review', data: data);

  // Investor Bookings
  Future<Response> respondToBooking(String bookingId, Map<String, dynamic> data) =>
      _dio.post('/bookings/$bookingId/respond', data: data);

  // Payments
  Future<Response> createPaymentSession(Map<String, dynamic> data) =>
      _dio.post('/payments/session', data: data);

  Future<Response> confirmPayment(Map<String, dynamic> data) =>
      _dio.post('/payments/confirm', data: data);

  Future<Response> getPaymentStatus(String bookingId) =>
      _dio.get('/payments/status/$bookingId');

  // Investor Listings
  Future<Response> getMyListings({
    int page = 1,
    int limit = 10,
  }) {
    return _dio.get('/listings/investor/my', queryParameters: {
      'page': page,
      'limit': limit,
    });
  }

  Future<Response> createListing(Map<String, dynamic> data) =>
      _dio.post('/listings', data: data);

  Future<Response> updateListing(String id, Map<String, dynamic> data) =>
      _dio.put('/listings/$id', data: data);

  Future<Response> deleteListing(String id) => _dio.delete('/listings/$id');

  Future<Response> addListingImages(String listingId, List<String> images) =>
      _dio.post('/listings/$listingId/images', data: {'images': images});

  Future<Response> deleteListingImage(String listingId, String imageId) =>
      _dio.delete('/listings/$listingId/images/$imageId');
}
