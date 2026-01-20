const { authenticate, optionalAuth, authorize, requireVerified } = require('./authMiddleware');
const { notFoundHandler, errorHandler } = require('./errorMiddleware');
const { validate, rules } = require('./validateMiddleware');

module.exports = {
  authenticate,
  optionalAuth,
  authorize,
  requireVerified,
  notFoundHandler,
  errorHandler,
  validate,
  rules,
};
