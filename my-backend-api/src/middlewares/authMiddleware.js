const { authService } = require('../services');
const ApiError = require('../utils/ApiError');

const authenticate = async (req, res, next) => {
  try {
    const authHeader = req.headers.authorization;

    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      throw ApiError.unauthorized('رمز المصادقة مطلوب');
    }

    const token = authHeader.split(' ')[1];
    const user = await authService.validateToken(token);

    if (!user) {
      throw ApiError.unauthorized('رمز المصادقة غير صالح أو منتهي');
    }

    req.user = user;
    next();
  } catch (error) {
    next(error);
  }
};

const optionalAuth = async (req, res, next) => {
  try {
    const authHeader = req.headers.authorization;

    if (authHeader && authHeader.startsWith('Bearer ')) {
      const token = authHeader.split(' ')[1];
      const user = await authService.validateToken(token);
      if (user) {
        req.user = user;
      }
    }
    next();
  } catch {
    next();
  }
};

const authorize = (...roles) => {
  return (req, res, next) => {
    if (!req.user) {
      return next(ApiError.unauthorized('غير مصرح'));
    }

    if (!roles.includes(req.user.role)) {
      return next(ApiError.forbidden('ليس لديك صلاحية للوصول'));
    }

    next();
  };
};

const requireVerified = (req, res, next) => {
  if (!req.user) {
    return next(ApiError.unauthorized('غير مصرح'));
  }

  if (!req.user.isVerified) {
    return next(ApiError.forbidden('يجب تأكيد الحساب أولاً'));
  }

  next();
};

module.exports = {
  authenticate,
  optionalAuth,
  authorize,
  requireVerified,
};
