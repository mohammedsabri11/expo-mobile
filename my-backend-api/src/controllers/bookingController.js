const { bookingService } = require('../services');
const { asyncHandler, successResponse, createdResponse, paginatedResponse } = require('../utils');

const checkAvailability = asyncHandler(async (req, res) => {
  const result = await bookingService.checkAvailability(req.body);
  successResponse(res, result);
});

const create = asyncHandler(async (req, res) => {
  const data = { ...req.body, tenantId: req.user.id };
  const booking = await bookingService.create(data);
  createdResponse(res, booking, 'تم إنشاء الحجز بنجاح');
});

const respond = asyncHandler(async (req, res) => {
  const { action, rejectionReason } = req.body;
  const booking = await bookingService.respond(req.params.id, req.user.id, action, rejectionReason);
  successResponse(res, booking, action === 'approved' ? 'تم قبول الحجز' : 'تم رفض الحجز');
});

const getMyBookings = asyncHandler(async (req, res) => {
  const result = await bookingService.getMyBookings(req.user.id, req.user.role, req.query);
  paginatedResponse(res, result);
});

const getById = asyncHandler(async (req, res) => {
  const booking = await bookingService.getById(req.params.id);
  successResponse(res, booking);
});

const createReview = asyncHandler(async (req, res) => {
  const review = await bookingService.createReview(req.params.id, req.user.id, req.body);
  createdResponse(res, review, 'تم إضافة التقييم بنجاح');
});

const cancel = asyncHandler(async (req, res) => {
  const booking = await bookingService.cancel(req.params.id, req.user.id);
  successResponse(res, booking, 'تم إلغاء الحجز بنجاح');
});

// Admin endpoints
const updateStatus = asyncHandler(async (req, res) => {
  const { status } = req.body;
  const booking = await bookingService.updateStatus(req.params.id, status);
  successResponse(res, booking, 'تم تحديث حالة الحجز');
});

module.exports = {
  checkAvailability,
  create,
  respond,
  getMyBookings,
  getById,
  createReview,
  cancel,
  updateStatus,
};
