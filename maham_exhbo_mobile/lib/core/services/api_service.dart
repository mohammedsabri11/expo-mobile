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
  Future<Response> getEvents({int page = 1, int limit = 10}) =>
      _dio.get('/events', queryParameters: {'page': page, 'limit': limit});
  Future<Response> getEvent(String id) => _dio.get('/events/$id');

  // Listings
  Future<Response> searchListings(Map<String, dynamic> params) =>
      _dio.get('/listings', queryParameters: params);
  Future<Response> getListing(String id) => _dio.get('/listings/$id');

  // Bookings
  Future<Response> checkAvailability(Map<String, dynamic> data) =>
      _dio.post('/bookings/check-availability', data: data);
  Future<Response> createBooking(Map<String, dynamic> data) =>
      _dio.post('/bookings', data: data);
  Future<Response> getMyBookings({int page = 1, int limit = 10}) =>
      _dio.get('/bookings/my', queryParameters: {'page': page, 'limit': limit});

  // Payments
  Future<Response> createPaymentSession(Map<String, dynamic> data) =>
      _dio.post('/payments/create-session', data: data);
  Future<Response> confirmPayment(Map<String, dynamic> data) =>
      _dio.post('/payments/confirm', data: data);
}
