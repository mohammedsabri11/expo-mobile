const { Zone, EventMap, Listing } = require('../models');
const ApiError = require('../utils/ApiError');

class ZoneService {
  async getAll(query) {
    const { page = 1, limit = 10, mapId } = query;
    const where = {};

    if (mapId) where.mapId = mapId;

    const { rows: items, count: total } = await Zone.findAndCountAll({
      where,
      include: [{ model: EventMap, as: 'map' }],
      limit,
      offset: (page - 1) * limit,
    });

    return {
      items,
      total,
      page: Number(page),
      limit: Number(limit),
      totalPages: Math.ceil(total / limit),
    };
  }

  async getById(zoneId) {
    const zone = await Zone.findByPk(zoneId, {
      include: [
        { model: EventMap, as: 'map' },
        { model: Listing, as: 'listings' },
      ],
    });

    if (!zone) {
      throw new ApiError(404, 'المنطقة غير موجودة');
    }

    return zone;
  }

  async create(data) {
    const map = await EventMap.findByPk(data.mapId);
    if (!map) {
      throw new ApiError(404, 'الخريطة غير موجودة');
    }

    const zone = await Zone.create(data);
    return zone;
  }

  async update(zoneId, data) {
    const zone = await Zone.findByPk(zoneId);
    if (!zone) {
      throw new ApiError(404, 'المنطقة غير موجودة');
    }

    await zone.update(data);
    return zone;
  }

  async delete(zoneId) {
    const zone = await Zone.findByPk(zoneId);
    if (!zone) {
      throw new ApiError(404, 'المنطقة غير موجودة');
    }

    await zone.destroy();
    return { message: 'تم حذف المنطقة بنجاح' };
  }

  async getByMapId(mapId) {
    const zones = await Zone.findAll({
      where: { mapId },
      include: [{ model: Listing, as: 'listings' }],
    });

    return zones;
  }
}

module.exports = new ZoneService();
