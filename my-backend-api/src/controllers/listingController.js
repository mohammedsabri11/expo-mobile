const { listingService } = require('../services');
const { asyncHandler, successResponse, createdResponse, paginatedResponse } = require('../utils');

const search = asyncHandler(async (req, res) => {
  const result = await listingService.search(req.query);
  paginatedResponse(res, result);
});

const getById = asyncHandler(async (req, res) => {
  const listing = await listingService.getById(req.params.id);
  successResponse(res, listing);
});

const create = asyncHandler(async (req, res) => {
  const data = { ...req.body, investorId: req.user.id };
  const listing = await listingService.create(data);
  createdResponse(res, listing, 'تم إنشاء الموقع بنجاح');
});

const update = asyncHandler(async (req, res) => {
  const listing = await listingService.update(req.params.id, req.user.id, req.user.role, req.body);
  successResponse(res, listing, 'تم تحديث الموقع بنجاح');
});

const remove = asyncHandler(async (req, res) => {
  const result = await listingService.delete(req.params.id, req.user.id, req.user.role);
  successResponse(res, result);
});

const getMyListings = asyncHandler(async (req, res) => {
  const result = await listingService.getInvestorListings(req.user.id, req.query);
  paginatedResponse(res, result);
});

const addImages = asyncHandler(async (req, res) => {
  const { images } = req.body;
  const listing = await listingService.addImages(req.params.id, images, req.user.id, req.user.role);
  successResponse(res, listing, 'تم إضافة الصور بنجاح');
});

const deleteImage = asyncHandler(async (req, res) => {
  const listing = await listingService.deleteImage(req.params.id, req.params.imageId, req.user.id, req.user.role);
  successResponse(res, listing, 'تم حذف الصورة بنجاح');
});

// Admin endpoints
const updateStatus = asyncHandler(async (req, res) => {
  const { status } = req.body;
  const listing = await listingService.updateStatus(req.params.id, status);
  successResponse(res, listing, 'تم تحديث حالة الموقع');
});

module.exports = {
  search,
  getById,
  create,
  update,
  remove,
  getMyListings,
  addImages,
  deleteImage,
  updateStatus,
};
