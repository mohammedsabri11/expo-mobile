const { Event, EventMap, Zone, EventStatus } = require('../models');
const ApiError = require('../utils/ApiError');

class EventService {
  async getAll(query) {
    const { page = 1, limit = 10, status } = query;
    const where = {};

    if (status) where.status = status;

    const { rows: items, count: total } = await Event.findAndCountAll({
      where,
      include: [{ model: EventMap, as: 'maps' }],
      limit,
      offset: (page - 1) * limit,
      order: [['start_date', 'DESC']],
    });

    return {
      items,
      total,
      page: Number(page),
      limit: Number(limit),
      totalPages: Math.ceil(total / limit),
    };
  }

  async getActive() {
    const events = await Event.findAll({
      where: { status: EventStatus.ACTIVE },
      include: [{ model: EventMap, as: 'maps' }],
      order: [['start_date', 'ASC']],
    });

    return events;
  }

  async getById(eventId) {
    const event = await Event.findByPk(eventId, {
      include: [
        {
          model: EventMap,
          as: 'maps',
          include: [{ model: Zone, as: 'zones' }],
        },
      ],
    });

    if (!event) {
      throw new ApiError(404, 'الفعالية غير موجودة');
    }

    return event;
  }

  async create(data) {
    const event = await Event.create(data);
    return event;
  }

  async update(eventId, data) {
    const event = await Event.findByPk(eventId);
    if (!event) {
      throw new ApiError(404, 'الفعالية غير موجودة');
    }

    await event.update(data);
    return event;
  }

  async delete(eventId) {
    const event = await Event.findByPk(eventId);
    if (!event) {
      throw new ApiError(404, 'الفعالية غير موجودة');
    }

    await event.destroy();
    return { message: 'تم حذف الفعالية بنجاح' };
  }

  async createMap(eventId, data) {
    const event = await Event.findByPk(eventId);
    if (!event) {
      throw new ApiError(404, 'الفعالية غير موجودة');
    }

    const map = await EventMap.create({ ...data, eventId });
    return map;
  }

  async getEventWithZones(eventId) {
    const event = await Event.findByPk(eventId, {
      include: [
        {
          model: EventMap,
          as: 'maps',
          include: [{ model: Zone, as: 'zones' }],
        },
      ],
    });

    if (!event) {
      throw new ApiError(404, 'الفعالية غير موجودة');
    }

    return event;
  }
}

module.exports = new EventService();
