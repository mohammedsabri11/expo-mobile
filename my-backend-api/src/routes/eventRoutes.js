const express = require('express');
const { eventController } = require('../controllers');
const { authenticate, authorize, validate, rules } = require('../middlewares');

const router = express.Router();

// Public routes
router.get('/', validate(rules.pagination), eventController.getAll);
router.get('/active', eventController.getActive);
router.get('/:id', validate(rules.idParam), eventController.getById);
router.get('/:id/zones', validate(rules.idParam), eventController.getEventWithZones);

// Admin routes
router.post('/', authenticate, authorize('admin'), validate(rules.createEvent), eventController.create);
router.put('/:id', authenticate, authorize('admin'), validate(rules.idParam), eventController.update);
router.delete('/:id', authenticate, authorize('admin'), validate(rules.idParam), eventController.remove);
router.post('/:id/maps', authenticate, authorize('admin'), validate(rules.idParam), eventController.createMap);

module.exports = router;
