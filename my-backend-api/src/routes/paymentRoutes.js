const express = require('express');
const { paymentController } = require('../controllers');
const { authenticate, authorize } = require('../middlewares');

const router = express.Router();

// Payment routes
router.post('/session', authenticate, paymentController.createSession);
router.post('/confirm', authenticate, paymentController.confirm);
router.get('/status/:bookingId', authenticate, paymentController.getStatus);

// Admin routes
router.post('/:paymentId/refund', authenticate, authorize('admin'), paymentController.refund);

// Webhook (no auth required)
router.post('/webhook', paymentController.webhook);

module.exports = router;
