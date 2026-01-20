const express = require('express');
const router = express.Router();
const auditController = require('../controllers/auditController');
const { authenticate, authorize } = require('../middlewares/authMiddleware');

// All audit routes require authentication and admin role
router.use(authenticate);
router.use(authorize('admin'));

// Get filter options (actions and entity types)
router.get('/options', auditController.getFilterOptions);

// Get audit statistics
router.get('/stats', auditController.getAuditStats);

// Get all audit logs with pagination and filters
router.get('/', auditController.getAuditLogs);

// Get audit log by ID
router.get('/:id', auditController.getAuditLog);

// Get audit logs for a specific entity
router.get('/entity/:entityType/:entityId', auditController.getEntityAuditLogs);

// Get audit logs for a specific user
router.get('/user/:userId', auditController.getUserAuditLogs);

module.exports = router;
