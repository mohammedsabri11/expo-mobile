const { zoneService } = require('../services');
const { asyncHandler, successResponse, createdResponse, paginatedResponse } = require('../utils');

const getAll = asyncHandler(async (req, res) => {
  const result = await zoneService.getAll(req.query);
  paginatedResponse(res, result);
});

const getById = asyncHandler(async (req, res) => {
  const zone = await zoneService.getById(req.params.id);
  successResponse(res, zone);
});

const getByMapId = asyncHandler(async (req, res) => {
  const zones = await zoneService.getByMapId(req.params.mapId);
  successResponse(res, zones);
});

// Admin endpoints
const create = asyncHandler(async (req, res) => {
  const zone = await zoneService.create(req.body);
  createdResponse(res, zone, 'تم إنشاء المنطقة بنجاح');
});

const update = asyncHandler(async (req, res) => {
  const zone = await zoneService.update(req.params.id, req.body);
  successResponse(res, zone, 'تم تحديث المنطقة بنجاح');
});

const remove = asyncHandler(async (req, res) => {
  const result = await zoneService.delete(req.params.id);
  successResponse(res, result);
});

module.exports = {
  getAll,
  getById,
  getByMapId,
  create,
  update,
  remove,
};
