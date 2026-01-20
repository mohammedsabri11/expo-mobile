const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const AuditAction = {
  // Users
  USER_LOGIN: 'user_login',
  USER_LOGOUT: 'user_logout',
  USER_REGISTER: 'user_register',
  USER_UPDATE: 'user_update',
  USER_DEACTIVATE: 'user_deactivate',
  // Bookings
  BOOKING_CREATE: 'booking_create',
  BOOKING_UPDATE: 'booking_update',
  BOOKING_CANCEL: 'booking_cancel',
  BOOKING_APPROVE: 'booking_approve',
  BOOKING_REJECT: 'booking_reject',
  // Listings
  LISTING_CREATE: 'listing_create',
  LISTING_UPDATE: 'listing_update',
  LISTING_APPROVE: 'listing_approve',
  LISTING_REJECT: 'listing_reject',
  // Payments
  PAYMENT_INITIATE: 'payment_initiate',
  PAYMENT_SUCCESS: 'payment_success',
  PAYMENT_FAIL: 'payment_fail',
  PAYMENT_REFUND: 'payment_refund',
  // KYB Documents
  KYB_SUBMIT: 'kyb_submit',
  KYB_APPROVE: 'kyb_approve',
  KYB_REJECT: 'kyb_reject',
  // Events
  EVENT_CREATE: 'event_create',
  EVENT_UPDATE: 'event_update',
  EVENT_PUBLISH: 'event_publish',
  // System
  SYSTEM_ERROR: 'system_error',
  API_CALL: 'api_call',
  PERMISSION_CHANGE: 'permission_change',
};

const EntityType = {
  USER: 'user',
  PROFILE: 'profile',
  LISTING: 'listing',
  BOOKING: 'booking',
  PAYMENT: 'payment',
  REVIEW: 'review',
  KYB_DOCUMENT: 'kyb_document',
  EVENT: 'event',
  ZONE: 'zone',
  NOTIFICATION: 'notification',
};

const AuditLog = sequelize.define('AuditLog', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true,
  },
  userId: {
    type: DataTypes.UUID,
    allowNull: true,
    field: 'user_id',
    references: {
      model: 'users',
      key: 'id',
    },
  },
  userRole: {
    type: DataTypes.ENUM('admin', 'investor', 'tenant'),
    allowNull: true,
    field: 'user_role',
  },
  action: {
    type: DataTypes.ENUM(...Object.values(AuditAction)),
    allowNull: false,
  },
  entityType: {
    type: DataTypes.ENUM(...Object.values(EntityType)),
    allowNull: false,
    field: 'entity_type',
  },
  entityId: {
    type: DataTypes.UUID,
    allowNull: true,
    field: 'entity_id',
  },
  oldValues: {
    type: DataTypes.JSONB,
    allowNull: true,
    field: 'old_values',
  },
  newValues: {
    type: DataTypes.JSONB,
    allowNull: true,
    field: 'new_values',
  },
  changedFields: {
    type: DataTypes.ARRAY(DataTypes.TEXT),
    allowNull: true,
    field: 'changed_fields',
  },
  descriptionAr: {
    type: DataTypes.TEXT,
    allowNull: true,
    field: 'description_ar',
  },
  descriptionEn: {
    type: DataTypes.TEXT,
    allowNull: true,
    field: 'description_en',
  },
  ipAddress: {
    type: DataTypes.STRING(45),
    allowNull: true,
    field: 'ip_address',
  },
  userAgent: {
    type: DataTypes.TEXT,
    allowNull: true,
    field: 'user_agent',
  },
  requestMethod: {
    type: DataTypes.STRING(10),
    allowNull: true,
    field: 'request_method',
  },
  requestPath: {
    type: DataTypes.STRING(500),
    allowNull: true,
    field: 'request_path',
  },
  requestParams: {
    type: DataTypes.JSONB,
    allowNull: true,
    field: 'request_params',
  },
  errorCode: {
    type: DataTypes.STRING(50),
    allowNull: true,
    field: 'error_code',
  },
  errorMessage: {
    type: DataTypes.TEXT,
    allowNull: true,
    field: 'error_message',
  },
  stackTrace: {
    type: DataTypes.TEXT,
    allowNull: true,
    field: 'stack_trace',
  },
}, {
  tableName: 'audit_logs',
  timestamps: true,
  createdAt: 'created_at',
  updatedAt: false, // No updated_at for audit logs
});

module.exports = { AuditLog, AuditAction, EntityType };
