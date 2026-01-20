const { paymentService } = require('../services');
const { asyncHandler, successResponse } = require('../utils');

const createSession = asyncHandler(async (req, res) => {
  const result = await paymentService.createSession(req.body);
  successResponse(res, result, 'تم إنشاء جلسة الدفع');
});

const confirm = asyncHandler(async (req, res) => {
  const result = await paymentService.confirm(req.body);
  successResponse(res, result, result.success ? 'تم الدفع بنجاح' : 'فشل الدفع');
});

const getStatus = asyncHandler(async (req, res) => {
  const result = await paymentService.getStatus(req.params.bookingId);
  successResponse(res, result);
});

// Admin endpoints
const refund = asyncHandler(async (req, res) => {
  const result = await paymentService.refund(req.params.paymentId);
  successResponse(res, result, 'تم استرداد المبلغ');
});

const webhook = asyncHandler(async (req, res) => {
  const result = await paymentService.handleWebhook(req.body);
  successResponse(res, result);
});

module.exports = {
  createSession,
  confirm,
  getStatus,
  refund,
  webhook,
};
