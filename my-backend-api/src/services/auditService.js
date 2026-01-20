const { AuditLog, AuditAction, EntityType, User } = require('../models');

/**
 * Audit Service - Logs all important actions in the system
 */
class AuditService {
  /**
   * Log an audit event
   * @param {Object} params - Audit parameters
   * @param {string} params.userId - User who performed the action
   * @param {string} params.action - Action type (from AuditAction enum)
   * @param {string} params.entityType - Entity type (from EntityType enum)
   * @param {string} params.entityId - ID of the affected entity
   * @param {Object} params.oldValues - Previous values (for updates)
   * @param {Object} params.newValues - New values (for creates/updates)
   * @param {string} params.descriptionAr - Arabic description
   * @param {string} params.descriptionEn - English description
   * @param {Object} params.request - Express request object (optional)
   * @param {string} params.errorCode - Error code (for errors)
   * @param {string} params.errorMessage - Error message (for errors)
   * @param {string} params.stackTrace - Stack trace (for errors)
   */
  static async log({
    userId,
    action,
    entityType,
    entityId = null,
    oldValues = null,
    newValues = null,
    descriptionAr = null,
    descriptionEn = null,
    request = null,
    errorCode = null,
    errorMessage = null,
    stackTrace = null,
  }) {
    try {
      // Get user role if userId is provided
      let userRole = null;
      if (userId) {
        const user = await User.findByPk(userId, { attributes: ['role'] });
        if (user) {
          userRole = user.role;
        }
      }

      // Calculate changed fields
      let changedFields = null;
      if (oldValues && newValues) {
        const allKeys = new Set([
          ...Object.keys(oldValues),
          ...Object.keys(newValues),
        ]);
        changedFields = [...allKeys].filter(
          key => JSON.stringify(oldValues[key]) !== JSON.stringify(newValues[key])
        );
      }

      // Extract request info
      let ipAddress = null;
      let userAgent = null;
      let requestMethod = null;
      let requestPath = null;
      let requestParams = null;

      if (request) {
        ipAddress = request.ip || request.headers['x-forwarded-for'] || request.connection?.remoteAddress;
        userAgent = request.headers['user-agent'];
        requestMethod = request.method;
        requestPath = request.originalUrl || request.path;
        requestParams = {
          query: request.query,
          params: request.params,
          // Don't log sensitive body data
          bodyKeys: request.body ? Object.keys(request.body) : [],
        };
      }

      // Create audit log entry
      const auditLog = await AuditLog.create({
        userId,
        userRole,
        action,
        entityType,
        entityId,
        oldValues,
        newValues,
        changedFields,
        descriptionAr,
        descriptionEn,
        ipAddress,
        userAgent,
        requestMethod,
        requestPath,
        requestParams,
        errorCode,
        errorMessage,
        stackTrace,
      });

      return auditLog;
    } catch (error) {
      // Don't throw - audit logging should not break the main flow
      console.error('Failed to create audit log:', error.message);
      return null;
    }
  }

  // Convenience methods for common actions

  static async logUserLogin(userId, request) {
    return this.log({
      userId,
      action: AuditAction.USER_LOGIN,
      entityType: EntityType.USER,
      entityId: userId,
      descriptionAr: 'تم تسجيل الدخول',
      descriptionEn: 'User logged in',
      request,
    });
  }

  static async logUserLogout(userId, request) {
    return this.log({
      userId,
      action: AuditAction.USER_LOGOUT,
      entityType: EntityType.USER,
      entityId: userId,
      descriptionAr: 'تم تسجيل الخروج',
      descriptionEn: 'User logged out',
      request,
    });
  }

  static async logUserRegister(userId, newValues, request) {
    return this.log({
      userId,
      action: AuditAction.USER_REGISTER,
      entityType: EntityType.USER,
      entityId: userId,
      newValues,
      descriptionAr: 'تم تسجيل مستخدم جديد',
      descriptionEn: 'New user registered',
      request,
    });
  }

  static async logBookingCreate(userId, bookingId, newValues, request) {
    return this.log({
      userId,
      action: AuditAction.BOOKING_CREATE,
      entityType: EntityType.BOOKING,
      entityId: bookingId,
      newValues,
      descriptionAr: 'تم إنشاء حجز جديد',
      descriptionEn: 'New booking created',
      request,
    });
  }

  static async logBookingStatusChange(userId, bookingId, oldStatus, newStatus, request) {
    let action = AuditAction.BOOKING_UPDATE;
    let descriptionAr = 'تم تحديث الحجز';
    let descriptionEn = 'Booking updated';

    switch (newStatus) {
      case 'approved':
        action = AuditAction.BOOKING_APPROVE;
        descriptionAr = 'تم الموافقة على الحجز';
        descriptionEn = 'Booking approved';
        break;
      case 'rejected':
        action = AuditAction.BOOKING_REJECT;
        descriptionAr = 'تم رفض الحجز';
        descriptionEn = 'Booking rejected';
        break;
      case 'cancelled':
        action = AuditAction.BOOKING_CANCEL;
        descriptionAr = 'تم إلغاء الحجز';
        descriptionEn = 'Booking cancelled';
        break;
    }

    return this.log({
      userId,
      action,
      entityType: EntityType.BOOKING,
      entityId: bookingId,
      oldValues: { status: oldStatus },
      newValues: { status: newStatus },
      descriptionAr,
      descriptionEn,
      request,
    });
  }

  static async logPaymentSuccess(userId, paymentId, amount, request) {
    return this.log({
      userId,
      action: AuditAction.PAYMENT_SUCCESS,
      entityType: EntityType.PAYMENT,
      entityId: paymentId,
      newValues: { amount, status: 'success' },
      descriptionAr: 'تم الدفع بنجاح',
      descriptionEn: 'Payment successful',
      request,
    });
  }

  static async logPaymentFailed(userId, paymentId, errorMessage, request) {
    return this.log({
      userId,
      action: AuditAction.PAYMENT_FAIL,
      entityType: EntityType.PAYMENT,
      entityId: paymentId,
      errorMessage,
      descriptionAr: 'فشلت عملية الدفع',
      descriptionEn: 'Payment failed',
      request,
    });
  }

  static async logSystemError(userId, errorCode, errorMessage, stackTrace, request) {
    return this.log({
      userId,
      action: AuditAction.SYSTEM_ERROR,
      entityType: EntityType.USER,
      entityId: userId,
      errorCode,
      errorMessage,
      stackTrace,
      descriptionAr: 'حدث خطأ في النظام',
      descriptionEn: 'System error occurred',
      request,
    });
  }

  /**
   * Get audit logs with pagination and filters
   */
  static async getLogs({
    page = 1,
    limit = 20,
    userId = null,
    action = null,
    entityType = null,
    entityId = null,
    startDate = null,
    endDate = null,
  }) {
    const where = {};

    if (userId) where.userId = userId;
    if (action) where.action = action;
    if (entityType) where.entityType = entityType;
    if (entityId) where.entityId = entityId;

    if (startDate || endDate) {
      where.created_at = {};
      if (startDate) where.created_at[Op.gte] = new Date(startDate);
      if (endDate) where.created_at[Op.lte] = new Date(endDate);
    }

    const { count, rows } = await AuditLog.findAndCountAll({
      where,
      include: [{
        model: User,
        as: 'user',
        attributes: ['id', 'email', 'role'],
      }],
      order: [['created_at', 'DESC']],
      limit,
      offset: (page - 1) * limit,
    });

    return {
      items: rows,
      total: count,
      page,
      totalPages: Math.ceil(count / limit),
      hasNextPage: page * limit < count,
    };
  }
}

module.exports = AuditService;
