const { AuditLog, User, AuditAction, EntityType } = require('../models');
const asyncHandler = require('../utils/asyncHandler');
const { success } = require('../utils/responseHelper');
const { Op } = require('sequelize');

/**
 * Get audit logs with pagination and filters (Admin only)
 */
const getAuditLogs = asyncHandler(async (req, res) => {
  const {
    page = 1,
    limit = 20,
    userId,
    action,
    entityType,
    entityId,
    startDate,
    endDate,
    search,
  } = req.query;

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

  if (search) {
    where[Op.or] = [
      { descriptionAr: { [Op.iLike]: `%${search}%` } },
      { descriptionEn: { [Op.iLike]: `%${search}%` } },
      { ipAddress: { [Op.iLike]: `%${search}%` } },
    ];
  }

  const { count, rows } = await AuditLog.findAndCountAll({
    where,
    include: [{
      model: User,
      as: 'user',
      attributes: ['id', 'email', 'role'],
    }],
    order: [['created_at', 'DESC']],
    limit: parseInt(limit),
    offset: (parseInt(page) - 1) * parseInt(limit),
  });

  return success(res, {
    items: rows,
    total: count,
    page: parseInt(page),
    totalPages: Math.ceil(count / parseInt(limit)),
    hasNextPage: parseInt(page) * parseInt(limit) < count,
  });
});

/**
 * Get single audit log by ID (Admin only)
 */
const getAuditLog = asyncHandler(async (req, res) => {
  const { id } = req.params;

  const auditLog = await AuditLog.findByPk(id, {
    include: [{
      model: User,
      as: 'user',
      attributes: ['id', 'email', 'role'],
    }],
  });

  if (!auditLog) {
    return res.status(404).json({ message: 'سجل التدقيق غير موجود' });
  }

  return success(res, auditLog);
});

/**
 * Get audit logs for a specific entity (Admin only)
 */
const getEntityAuditLogs = asyncHandler(async (req, res) => {
  const { entityType, entityId } = req.params;
  const { page = 1, limit = 20 } = req.query;

  const { count, rows } = await AuditLog.findAndCountAll({
    where: {
      entityType,
      entityId,
    },
    include: [{
      model: User,
      as: 'user',
      attributes: ['id', 'email', 'role'],
    }],
    order: [['created_at', 'DESC']],
    limit: parseInt(limit),
    offset: (parseInt(page) - 1) * parseInt(limit),
  });

  return success(res, {
    items: rows,
    total: count,
    page: parseInt(page),
    totalPages: Math.ceil(count / parseInt(limit)),
    hasNextPage: parseInt(page) * parseInt(limit) < count,
  });
});

/**
 * Get user activity history (Admin only)
 */
const getUserAuditLogs = asyncHandler(async (req, res) => {
  const { userId } = req.params;
  const { page = 1, limit = 20 } = req.query;

  const { count, rows } = await AuditLog.findAndCountAll({
    where: { userId },
    include: [{
      model: User,
      as: 'user',
      attributes: ['id', 'email', 'role'],
    }],
    order: [['created_at', 'DESC']],
    limit: parseInt(limit),
    offset: (parseInt(page) - 1) * parseInt(limit),
  });

  return success(res, {
    items: rows,
    total: count,
    page: parseInt(page),
    totalPages: Math.ceil(count / parseInt(limit)),
    hasNextPage: parseInt(page) * parseInt(limit) < count,
  });
});

/**
 * Get audit statistics (Admin only)
 */
const getAuditStats = asyncHandler(async (req, res) => {
  const { startDate, endDate } = req.query;

  const where = {};
  if (startDate || endDate) {
    where.created_at = {};
    if (startDate) where.created_at[Op.gte] = new Date(startDate);
    if (endDate) where.created_at[Op.lte] = new Date(endDate);
  }

  // Count by action
  const actionStats = await AuditLog.findAll({
    where,
    attributes: [
      'action',
      [AuditLog.sequelize.fn('COUNT', AuditLog.sequelize.col('id')), 'count'],
    ],
    group: ['action'],
    raw: true,
  });

  // Count by entity type
  const entityStats = await AuditLog.findAll({
    where,
    attributes: [
      'entityType',
      [AuditLog.sequelize.fn('COUNT', AuditLog.sequelize.col('id')), 'count'],
    ],
    group: ['entityType'],
    raw: true,
  });

  // Count errors
  const errorCount = await AuditLog.count({
    where: {
      ...where,
      errorCode: { [Op.ne]: null },
    },
  });

  // Total count
  const totalCount = await AuditLog.count({ where });

  return success(res, {
    totalLogs: totalCount,
    errorCount,
    byAction: actionStats,
    byEntityType: entityStats,
  });
});

/**
 * Get available filter options
 */
const getFilterOptions = asyncHandler(async (req, res) => {
  return success(res, {
    actions: Object.values(AuditAction),
    entityTypes: Object.values(EntityType),
  });
});

module.exports = {
  getAuditLogs,
  getAuditLog,
  getEntityAuditLogs,
  getUserAuditLogs,
  getAuditStats,
  getFilterOptions,
};
