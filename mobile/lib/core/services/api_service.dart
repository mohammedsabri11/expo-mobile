import 'package:dio/dio.dart';
import 'storage_service.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:3000/api/v1';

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
  Future<Response> getProfile() => _dio.get('/auth/profile');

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

  Future<Response> getFeaturedEvents({int limit = 5}) {
    return _dio.get('/events', queryParameters: {
      'page': 1,
      'limit': limit,
      'status': 'active',
      'featured': true,
    });
  }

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

  Future<Response> cancelBooking(String id) => _dio.delete('/bookings/$id');

  // Payments
  Future<Response> createPaymentSession(Map<String, dynamic> data) =>
      _dio.post('/payments/create-session', data: data);

  Future<Response> confirmPayment(Map<String, dynamic> data) =>
      _dio.post('/payments/confirm', data: data);

  Future<Response> getPaymentStatus(String bookingId) =>
      _dio.get('/payments/status/$bookingId');
}
