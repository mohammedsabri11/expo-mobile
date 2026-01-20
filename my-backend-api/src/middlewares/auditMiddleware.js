const AuditService = require('../services/auditService');
const { AuditAction, EntityType } = require('../models');

/**
 * Middleware to automatically log API requests for specific routes
 */
const auditApiCall = (entityType) => {
  return async (req, res, next) => {
    // Store original end function
    const originalEnd = res.end;

    // Override end to capture response
    res.end = function(chunk, encoding) {
      res.end = originalEnd;
      res.end(chunk, encoding);

      // Only log successful requests (2xx status codes)
      if (res.statusCode >= 200 && res.statusCode < 300) {
        const userId = req.user?.id || null;

        // Determine action based on method
        let action;
        switch (req.method) {
          case 'POST':
            action = `${entityType}_create`;
            break;
          case 'PUT':
          case 'PATCH':
            action = `${entityType}_update`;
            break;
          case 'DELETE':
            action = `${entityType}_deactivate`;
            break;
          default:
            return; // Don't log GET requests
        }

        // Log asynchronously (don't wait)
        AuditService.log({
          userId,
          action: action in AuditAction ? action : AuditAction.API_CALL,
          entityType: entityType in EntityType ? entityType : EntityType.USER,
          entityId: req.params?.id || null,
          request: req,
          descriptionAr: `طلب API: ${req.method} ${req.path}`,
          descriptionEn: `API Request: ${req.method} ${req.path}`,
        }).catch(err => console.error('Audit log error:', err.message));
      }
    };

    next();
  };
};

/**
 * Middleware to log errors
 */
const auditErrors = (err, req, res, next) => {
  const userId = req.user?.id || null;

  AuditService.logSystemError(
    userId,
    err.statusCode || 500,
    err.message,
    err.stack,
    req
  ).catch(error => console.error('Audit error log failed:', error.message));

  next(err);
};

module.exports = { auditApiCall, auditErrors };
