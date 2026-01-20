const express = require('express');
const { authController } = require('../controllers');
const { authenticate, validate, rules } = require('../middlewares');

const router = express.Router();

router.post('/register', validate(rules.register), authController.register);
router.post('/login', validate(rules.login), authController.login);
router.post('/refresh', validate(rules.refreshToken), authController.refreshToken);
router.post('/logout', authenticate, authController.logout);
router.get('/me', authenticate, authController.me);

module.exports = router;
