const ApiError = require('../utils/ApiError');
const config = require('../config');

const notFoundHandler = (req, res, next) => {
  next(ApiError.notFound(`المسار ${req.originalUrl} غير موجود`));
};

const errorHandler = (err, req, res, next) => {
  let error = err;

  // If not an ApiError, convert it
  if (!(error instanceof ApiError)) {
    const statusCode = error.statusCode || 500;
    const message = error.message || 'خطأ في الخادم';
    error = new ApiError(statusCode, message);
    error.stack = err.stack;
  }

  // Handle Sequelize validation errors
  if (err.name === 'SequelizeValidationError') {
    const errors = err.errors.map(e => ({
      field: e.path,
      message: e.message,
    }));
    error = ApiError.badRequest('بيانات غير صالحة', errors);
  }

  // Handle Sequelize unique constraint errors
  if (err.name === 'SequelizeUniqueConstraintError') {
    const field = err.errors[0]?.path || 'field';
    error = ApiError.conflict(`القيمة موجودة مسبقاً: ${field}`);
  }

  // Handle JWT errors
  if (err.name === 'JsonWebTokenError') {
    error = ApiError.unauthorized('رمز المصادقة غير صالح');
  }

  if (err.name === 'TokenExpiredError') {
    error = ApiError.unauthorized('رمز المصادقة منتهي الصلاحية');
  }

  const response = {
    success: false,
    message: error.message,
    ...(error.errors.length > 0 && { errors: error.errors }),
    ...(config.nodeEnv === 'development' && { stack: error.stack }),
  };

  console.error('Error:', {
    message: error.message,
    statusCode: error.statusCode,
    stack: error.stack,
  });

  res.status(error.statusCode).json(response);
};

module.exports = {
  notFoundHandler,
  errorHandler,
};
