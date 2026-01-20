const { userService } = require('../services');
const { asyncHandler, successResponse, paginatedResponse } = require('../utils');

const getProfile = asyncHandler(async (req, res) => {
  const user = await userService.getById(req.user.id);
  successResponse(res, user);
});

const updateProfile = asyncHandler(async (req, res) => {
  const user = await userService.updateProfile(req.user.id, req.body);
  successResponse(res, user, 'تم تحديث الملف الشخصي بنجاح');
});

const uploadKybDocument = asyncHandler(async (req, res) => {
  const { documentType, documentUrl } = req.body;
  const document = await userService.uploadKybDocument(req.user.id, documentType, documentUrl);
  successResponse(res, document, 'تم رفع الوثيقة بنجاح');
});

// Admin endpoints
const getAllUsers = asyncHandler(async (req, res) => {
  const result = await userService.getAll(req.query);
  paginatedResponse(res, result);
});

const getUserById = asyncHandler(async (req, res) => {
  const user = await userService.getById(req.params.id);
  successResponse(res, user);
});

const updateUserStatus = asyncHandler(async (req, res) => {
  const { isActive } = req.body;
  const user = await userService.updateUserStatus(req.params.id, isActive);
  successResponse(res, user, 'تم تحديث حالة المستخدم');
});

const reviewKybDocument = asyncHandler(async (req, res) => {
  const { status, reviewNotes } = req.body;
  const document = await userService.reviewKybDocument(req.params.documentId, status, reviewNotes, req.user.id);
  successResponse(res, document, 'تم مراجعة الوثيقة');
});

module.exports = {
  getProfile,
  updateProfile,
  uploadKybDocument,
  getAllUsers,
  getUserById,
  updateUserStatus,
  reviewKybDocument,
};
