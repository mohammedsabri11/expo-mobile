const express = require('express');
const { zoneController } = require('../controllers');
const { authenticate, authorize, validate, rules } = require('../middlewares');

const router = express.Router();

// Public routes
router.get('/', validate(rules.pagination), zoneController.getAll);
router.get('/:id', validate(rules.idParam), zoneController.getById);
router.get('/map/:mapId', zoneController.getByMapId);

// Admin routes
router.post('/', authenticate, authorize('admin'), validate(rules.createZone), zoneController.create);
router.put('/:id', authenticate, authorize('admin'), validate(rules.idParam), zoneController.update);
router.delete('/:id', authenticate, authorize('admin'), validate(rules.idParam), zoneController.remove);

module.exports = router;
