const express = require('express');
const { listingController } = require('../controllers');
const { authenticate, authorize, optionalAuth, validate, rules } = require('../middlewares');

const router = express.Router();

// Public routes
router.get('/', optionalAuth, validate(rules.pagination), listingController.search);
router.get('/:id', validate(rules.idParam), listingController.getById);

// Investor routes
router.post('/', authenticate, authorize('investor', 'admin'), validate(rules.createListing), listingController.create);
router.put('/:id', authenticate, authorize('investor', 'admin'), validate([...rules.idParam, ...rules.updateListing]), listingController.update);
router.delete('/:id', authenticate, authorize('investor', 'admin'), validate(rules.idParam), listingController.remove);
router.get('/investor/my', authenticate, authorize('investor'), validate(rules.pagination), listingController.getMyListings);
router.post('/:id/images', authenticate, authorize('investor', 'admin'), validate(rules.idParam), listingController.addImages);
router.delete('/:id/images/:imageId', authenticate, authorize('investor', 'admin'), listingController.deleteImage);

// Admin routes
router.patch('/:id/status', authenticate, authorize('admin'), validate(rules.idParam), listingController.updateStatus);

module.exports = router;
