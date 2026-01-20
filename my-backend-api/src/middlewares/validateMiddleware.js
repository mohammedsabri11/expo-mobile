const { validationResult, body, param, query } = require('express-validator');
const ApiError = require('../utils/ApiError');

const validate = (validations) => {
  return async (req, res, next) => {
    await Promise.all(validations.map(validation => validation.run(req)));

    const errors = validationResult(req);
    if (errors.isEmpty()) {
      return next();
    }

    const extractedErrors = errors.array().map(err => ({
      field: err.path,
      message: err.msg,
    }));

    return next(ApiError.badRequest('بيانات غير صالحة', extractedErrors));
  };
};

// Common validation rules
const rules = {
  // Auth validations
  register: [
    body('email').isEmail().withMessage('البريد الإلكتروني غير صالح'),
    body('password').isLength({ min: 8 }).withMessage('كلمة المرور يجب أن تكون 8 أحرف على الأقل'),
    body('phone').optional().isMobilePhone('ar-SA').withMessage('رقم الجوال غير صالح'),
    body('fullNameAr').notEmpty().withMessage('الاسم بالعربي مطلوب'),
    body('fullNameEn').optional().isString(),
    body('role').optional().isIn(['tenant', 'investor']).withMessage('نوع المستخدم غير صالح'),
  ],

  login: [
    body('email').isEmail().withMessage('البريد الإلكتروني غير صالح'),
    body('password').notEmpty().withMessage('كلمة المرور مطلوبة'),
  ],

  refreshToken: [
    body('refreshToken').notEmpty().withMessage('رمز التحديث مطلوب'),
  ],

  // Listing validations
  createListing: [
    body('zoneId').isInt().withMessage('المنطقة مطلوبة'),
    body('titleAr').notEmpty().withMessage('العنوان بالعربي مطلوب'),
    body('titleEn').optional().isString(),
    body('descriptionAr').optional().isString(),
    body('basePrice').isFloat({ min: 0 }).withMessage('السعر يجب أن يكون رقم موجب'),
    body('dimensions').optional().isObject(),
    body('amenities').optional().isArray(),
    body('images').optional().isArray(),
  ],

  updateListing: [
    body('titleAr').optional().isString(),
    body('titleEn').optional().isString(),
    body('descriptionAr').optional().isString(),
    body('basePrice').optional().isFloat({ min: 0 }).withMessage('السعر يجب أن يكون رقم موجب'),
  ],

  // Booking validations
  checkAvailability: [
    body('listingId').isInt().withMessage('الموقع مطلوب'),
    body('startDate').isISO8601().withMessage('تاريخ البداية غير صالح'),
    body('endDate').isISO8601().withMessage('تاريخ النهاية غير صالح'),
    body('basePrice').isFloat({ min: 0 }).withMessage('السعر مطلوب'),
  ],

  createBooking: [
    body('listingId').isInt().withMessage('الموقع مطلوب'),
    body('startDate').isISO8601().withMessage('تاريخ البداية غير صالح'),
    body('endDate').isISO8601().withMessage('تاريخ النهاية غير صالح'),
    body('totalPrice').isFloat({ min: 0 }).withMessage('المبلغ الإجمالي مطلوب'),
    body('notes').optional().isString(),
  ],

  respondBooking: [
    body('action').isIn(['approved', 'rejected']).withMessage('الإجراء غير صالح'),
    body('rejectionReason').optional().isString(),
  ],

  createReview: [
    body('rating').isInt({ min: 1, max: 5 }).withMessage('التقييم يجب أن يكون من 1 إلى 5'),
    body('comment').optional().isString(),
  ],

  // Event validations
  createEvent: [
    body('titleAr').notEmpty().withMessage('العنوان بالعربي مطلوب'),
    body('titleEn').optional().isString(),
    body('descriptionAr').optional().isString(),
    body('startDate').isISO8601().withMessage('تاريخ البداية غير صالح'),
    body('endDate').isISO8601().withMessage('تاريخ النهاية غير صالح'),
    body('location').optional().isString(),
  ],

  // Zone validations
  createZone: [
    body('mapId').isInt().withMessage('الخريطة مطلوبة'),
    body('nameAr').notEmpty().withMessage('اسم المنطقة بالعربي مطلوب'),
    body('nameEn').optional().isString(),
    body('basePrice').isFloat({ min: 0 }).withMessage('السعر الأساسي مطلوب'),
  ],

  // Pagination
  pagination: [
    query('page').optional().isInt({ min: 1 }).withMessage('رقم الصفحة غير صالح'),
    query('limit').optional().isInt({ min: 1, max: 100 }).withMessage('عدد العناصر غير صالح'),
  ],

  // Common ID param
  idParam: [
    param('id').isInt().withMessage('المعرف غير صالح'),
  ],
};

module.exports = {
  validate,
  rules,
};
