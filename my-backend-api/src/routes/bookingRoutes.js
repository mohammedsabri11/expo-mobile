const express = require('express');
const { bookingController } = require('../controllers');
const { authenticate, authorize, validate, rules } = require('../middlewares');

const router = express.Router();

// Public check availability
router.post('/check-availability', validate(rules.checkAvailability), bookingController.checkAvailability);

// Tenant routes
router.post('/', authenticate, authorize('tenant'), validate(rules.createBooking), bookingController.create);
router.get('/my', authenticate, validate(rules.pagination), bookingController.getMyBookings);
router.get('/:id', authenticate, validate(rules.idParam), bookingController.getById);
router.post('/:id/cancel', authenticate, authorize('tenant'), validate(rules.idParam), bookingController.cancel);
router.post('/:id/review', authenticate, authorize('tenant'), validate([...rules.idParam, ...rules.createReview]), bookingController.createReview);

// Investor routes
router.post('/:id/respond', authenticate, authorize('investor'), validate([...rules.idParam, ...rules.respondBooking]), bookingController.respond);

// Admin routes
router.patch('/:id/status', authenticate, authorize('admin'), validate(rules.idParam), bookingController.updateStatus);

module.exports = router;
