const express = require('express');
const { userController } = require('../controllers');
const { authenticate, authorize, validate, rules } = require('../middlewares');

const router = express.Router();

// User profile routes
router.get('/profile', authenticate, userController.getProfile);
router.put('/profile', authenticate, userController.updateProfile);
router.post('/kyb-documents', authenticate, authorize('investor'), userController.uploadKybDocument);

// Admin routes
router.get('/', authenticate, authorize('admin'), validate(rules.pagination), userController.getAllUsers);
router.get('/:id', authenticate, authorize('admin'), validate(rules.idParam), userController.getUserById);
router.patch('/:id/status', authenticate, authorize('admin'), validate(rules.idParam), userController.updateUserStatus);
router.patch('/kyb-documents/:documentId/review', authenticate, authorize('admin'), userController.reviewKybDocument);

module.exports = router;
