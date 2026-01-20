class ApiError extends Error {
  constructor(statusCode, message, errors = []) {
    super(message);
    this.statusCode = statusCode;
    this.status = statusCode >= 400 && statusCode < 500 ? 'fail' : 'error';
    this.isOperational = true;
    this.errors = errors;

    Error.captureStackTrace(this, this.constructor);
  }

  static badRequest(message, errors = []) {
    return new ApiError(400, message, errors);
  }

  static unauthorized(message = 'غير مصرح') {
    return new ApiError(401, message);
  }

  static forbidden(message = 'ممنوع الوصول') {
    return new ApiError(403, message);
  }

  static notFound(message = 'غير موجود') {
    return new ApiError(404, message);
  }

  static conflict(message) {
    return new ApiError(409, message);
  }

  static internal(message = 'خطأ في الخادم') {
    return new ApiError(500, message);
  }
}

module.exports = ApiError;
