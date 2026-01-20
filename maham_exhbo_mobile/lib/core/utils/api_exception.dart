import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;
  final String? errorCode;

  ApiException({
    required this.message,
    this.statusCode,
    this.data,
    this.errorCode,
  });

  factory ApiException.fromDioError(DioException error) {
    String message;
    int? statusCode;
    dynamic data;
    String? errorCode;

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        message = 'انتهت مهلة الاتصال بالخادم';
        break;
      case DioExceptionType.sendTimeout:
        message = 'انتهت مهلة إرسال البيانات';
        break;
      case DioExceptionType.receiveTimeout:
        message = 'انتهت مهلة استقبال البيانات';
        break;
      case DioExceptionType.badCertificate:
        message = 'شهادة الأمان غير صالحة';
        break;
      case DioExceptionType.badResponse:
        statusCode = error.response?.statusCode;
        data = error.response?.data;
        message = _parseErrorMessage(error.response);
        errorCode = _parseErrorCode(error.response);
        break;
      case DioExceptionType.cancel:
        message = 'تم إلغاء الطلب';
        break;
      case DioExceptionType.connectionError:
        message = 'خطأ في الاتصال. تحقق من اتصالك بالإنترنت';
        break;
      case DioExceptionType.unknown:
        message = error.message ?? 'حدث خطأ غير متوقع';
    }

    return ApiException(
      message: message,
      statusCode: statusCode,
      data: data,
      errorCode: errorCode,
    );
  }

  static String _parseErrorMessage(Response? response) {
    if (response == null) return 'حدث خطأ غير متوقع';

    final data = response.data;
    if (data is Map<String, dynamic>) {
      // Try different common error message fields
      if (data['message'] is String) return data['message'];
      if (data['error'] is String) return data['error'];
      if (data['errors'] is List && (data['errors'] as List).isNotEmpty) {
        final firstError = (data['errors'] as List).first;
        if (firstError is String) return firstError;
        if (firstError is Map && firstError['message'] is String) {
          return firstError['message'];
        }
      }
    }

    // Default messages based on status code
    switch (response.statusCode) {
      case 400:
        return 'طلب غير صالح';
      case 401:
        return 'غير مصرح. يرجى تسجيل الدخول';
      case 403:
        return 'غير مسموح بالوصول';
      case 404:
        return 'لم يتم العثور على البيانات';
      case 409:
        return 'تعارض في البيانات';
      case 422:
        return 'بيانات غير صالحة';
      case 429:
        return 'طلبات كثيرة. يرجى المحاولة لاحقاً';
      case 500:
        return 'خطأ في الخادم';
      case 502:
        return 'الخادم غير متاح حالياً';
      case 503:
        return 'الخدمة غير متاحة حالياً';
      default:
        return 'حدث خطأ (${response.statusCode})';
    }
  }

  static String? _parseErrorCode(Response? response) {
    if (response == null) return null;

    final data = response.data;
    if (data is Map<String, dynamic>) {
      if (data['code'] is String) return data['code'];
      if (data['errorCode'] is String) return data['errorCode'];
    }
    return null;
  }

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isServerError => statusCode != null && statusCode! >= 500;
  bool get isNetworkError => statusCode == null;

  @override
  String toString() => message;
}
