const { Op } = require('sequelize');
const { Listing, ListingImage, Zone, EventMap, Event, ListingStatus } = require('../models');
const ApiError = require('../utils/ApiError');

class ListingService {
  async search(query) {
    const { eventId, zoneId, minPrice, maxPrice, status, page = 1, limit = 10 } = query;

    const where = {
      status: status || ListingStatus.AVAILABLE,
    };

    if (zoneId) where.zoneId = zoneId;
    if (minPrice) where.basePrice = { ...where.basePrice, [Op.gte]: minPrice };
    if (maxPrice) where.basePrice = { ...where.basePrice, [Op.lte]: maxPrice };

    const include = [
      { model: ListingImage, as: 'images' },
      {
        model: Zone,
        as: 'zone',
        include: [
          {
            model: EventMap,
            as: 'map',
            include: [{ model: Event, as: 'event' }],
          },
        ],
      },
    ];

    // If eventId is provided, filter by event
    if (eventId) {
      include[1].include[0].include[0].where = { id: eventId };
      include[1].include[0].include[0].required = true;
      include[1].include[0].required = true;
      include[1].required = true;
    }

    const { rows: items, count: total } = await Listing.findAndCountAll({
      where,
      include,
      limit,
      offset: (page - 1) * limit,
      order: [['base_price', 'ASC']],
    });

    return {
      items,
      total,
      page: Number(page),
      limit: Number(limit),
      totalPages: Math.ceil(total / limit),
    };
  }

  async getById(listingId) {
    const listing = await Listing.findByPk(listingId, {
      include: [
        { model: ListingImage, as: 'images' },
        {
          model: Zone,
          as: 'zone',
          include: [
            {
              model: EventMap,
              as: 'map',
              include: [{ model: Event, as: 'event' }],
            },
          ],
        },
      ],
    });

    if (!listing) {
      throw new ApiError(404, 'الموقع غير موجود');
    }

    return listing;
  }

  async create(data) {
    const { images, ...listingData } = data;

    const listing = await Listing.create({
      ...listingData,
      status: ListingStatus.PENDING_APPROVAL,
    });

    if (images && images.length > 0) {
      const imageRecords = images.map((url, index) => ({
        listingId: listing.id,
        imageUrl: url,
        isPrimary: index === 0,
        sortOrder: index,
      }));
      await ListingImage.bulkCreate(imageRecords);
    }

    return this.getById(listing.id);
  }

  async update(listingId, userId, userRole, data) {
    const listing = await this.getById(listingId);

    if (userRole !== 'admin' && listing.investorId !== userId) {
      throw new ApiError(403, 'ليس لديك صلاحية لتعديل هذا الموقع');
    }

    await listing.update(data);
    return this.getById(listingId);
  }

  async delete(listingId, userId, userRole) {
    const listing = await this.getById(listingId);

    if (userRole !== 'admin' && listing.investorId !== userId) {
      throw new ApiError(403, 'ليس لديك صلاحية لحذف هذا الموقع');
    }

    await listing.destroy();
    return { message: 'تم حذف الموقع بنجاح' };
  }

  async getInvestorListings(investorId, query) {
    const { page = 1, limit = 10 } = query;

    const { rows: items, count: total } = await Listing.findAndCountAll({
      where: { investorId },
      include: [
        { model: ListingImage, as: 'images' },
        { model: Zone, as: 'zone' },
      ],
      limit,
      offset: (page - 1) * limit,
      order: [['created_at', 'DESC']],
    });

    return {
      items,
      total,
      page: Number(page),
      limit: Number(limit),
      totalPages: Math.ceil(total / limit),
    };
  }

  async updateStatus(listingId, status) {
    const listing = await Listing.findByPk(listingId);
    if (!listing) {
      throw new ApiError(404, 'الموقع غير موجود');
    }

    listing.status = status;
    await listing.save();

    return this.getById(listingId);
  }

  async addImages(listingId, images, userId, userRole) {
    const listing = await this.getById(listingId);

    if (userRole !== 'admin' && listing.investorId !== userId) {
      throw new ApiError(403, 'ليس لديك صلاحية لتعديل هذا الموقع');
    }

    const existingCount = await ListingImage.count({ where: { listingId } });
    const imageRecords = images.map((url, index) => ({
      listingId,
      imageUrl: url,
      isPrimary: false,
      sortOrder: existingCount + index,
    }));

    await ListingImage.bulkCreate(imageRecords);
    return this.getById(listingId);
  }

  async deleteImage(listingId, imageId, userId, userRole) {
    const listing = await this.getById(listingId);

    if (userRole !== 'admin' && listing.investorId !== userId) {
      throw new ApiError(403, 'ليس لديك صلاحية لتعديل هذا الموقع');
    }

    const image = await ListingImage.findByPk(imageId);
    if (!image || image.listingId !== listingId) {
      throw new ApiError(404, 'الصورة غير موجودة');
    }

    await image.destroy();
    return this.getById(listingId);
  }
}

module.exports = new ListingService();
