const { eventService } = require('../services');
const { asyncHandler, successResponse, createdResponse, paginatedResponse } = require('../utils');

const getAll = asyncHandler(async (req, res) => {
  const result = await eventService.getAll(req.query);
  paginatedResponse(res, result);
});

const getActive = asyncHandler(async (req, res) => {
  const events = await eventService.getActive();
  successResponse(res, events);
});

const getById = asyncHandler(async (req, res) => {
  const event = await eventService.getById(req.params.id);
  successResponse(res, event);
});

const getEventWithZones = asyncHandler(async (req, res) => {
  const event = await eventService.getEventWithZones(req.params.id);
  successResponse(res, event);
});

// Admin endpoints
const create = asyncHandler(async (req, res) => {
  const event = await eventService.create(req.body);
  createdResponse(res, event, 'تم إنشاء الفعالية بنجاح');
});

const update = asyncHandler(async (req, res) => {
  const event = await eventService.update(req.params.id, req.body);
  successResponse(res, event, 'تم تحديث الفعالية بنجاح');
});

const remove = asyncHandler(async (req, res) => {
  const result = await eventService.delete(req.params.id);
  successResponse(res, result);
});

const createMap = asyncHandler(async (req, res) => {
  const map = await eventService.createMap(req.params.id, req.body);
  createdResponse(res, map, 'تم إنشاء الخريطة بنجاح');
});

module.exports = {
  getAll,
  getActive,
  getById,
  getEventWithZones,
  create,
  update,
  remove,
  createMap,
};
