const { Op } = require('sequelize');
const { Booking, Review, Listing, User, BookingStatus } = require('../models');
const config = require('../config');
const ApiError = require('../utils/ApiError');

class BookingService {
  async checkAvailability(data) {
    const { listingId, startDate, endDate, basePrice } = data;

    const start = new Date(startDate);
    const end = new Date(endDate);
    const days = Math.ceil((end.getTime() - start.getTime()) / (1000 * 60 * 60 * 24)) + 1;

    const conflicts = await Booking.findAll({
      where: {
        listingId,
        status: { [Op.in]: [BookingStatus.APPROVED, BookingStatus.PAID] },
        [Op.or]: [
          {
            startDate: { [Op.lte]: endDate },
            endDate: { [Op.gte]: startDate },
          },
        ],
      },
    });

    const subtotal = basePrice * days;
    const vatAmount = subtotal * (config.vatRate / 100);
    const commissionAmount = subtotal * (config.commissionRate / 100);
    const total = subtotal + vatAmount;

    return {
      isAvailable: conflicts.length === 0,
      totalPrice: total,
      breakdown: {
        basePrice,
        days,
        subtotal,
        vatRate: config.vatRate,
        vatAmount,
        commissionRate: config.commissionRate,
        commissionAmount,
        total,
      },
      conflictingBookings: conflicts.map(c => ({
        startDate: c.startDate,
        endDate: c.endDate,
      })),
    };
  }

  async create(data) {
    const { listingId, tenantId, startDate, endDate, totalPrice, notes } = data;

    const booking = await Booking.create({
      listingId,
      tenantId,
      startDate,
      endDate,
      totalPrice,
      notes,
      status: BookingStatus.PENDING,
      vatRate: config.vatRate,
      vatAmount: totalPrice * (config.vatRate / 115),
      commissionRate: config.commissionRate,
      commissionAmount: (totalPrice / 1.15) * (config.commissionRate / 100),
    });

    return booking;
  }

  async respond(bookingId, investorId, action, rejectionReason) {
    const booking = await Booking.findByPk(bookingId, {
      include: [{ model: Listing, as: 'listing' }],
    });

    if (!booking) {
      throw new ApiError(404, 'الحجز غير موجود');
    }

    if (booking.listing.investorId !== investorId) {
      throw new ApiError(403, 'ليس لديك صلاحية للرد على هذا الحجز');
    }

    if (booking.status !== BookingStatus.PENDING) {
      throw new ApiError(400, 'لا يمكن الرد على هذا الحجز');
    }

    booking.status = action === 'approved' ? BookingStatus.APPROVED : BookingStatus.REJECTED;
    booking.investorResponseAt = new Date();
    if (rejectionReason) booking.notes = rejectionReason;

    await booking.save();
    return booking;
  }

  async getMyBookings(userId, userRole, query) {
    const { status, page = 1, limit = 10 } = query;

    const where = {};
    if (userRole === 'tenant') {
      where.tenantId = userId;
    } else if (userRole === 'investor') {
      // Get bookings for investor's listings
      const investorListings = await Listing.findAll({
        where: { investorId: userId },
        attributes: ['id'],
      });
      where.listingId = { [Op.in]: investorListings.map(l => l.id) };
    }

    if (status) where.status = status;

    const { rows: items, count: total } = await Booking.findAndCountAll({
      where,
      include: [
        { model: Listing, as: 'listing' },
        { model: User, as: 'tenant' },
        { model: Review, as: 'review' },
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

  async getById(bookingId) {
    const booking = await Booking.findByPk(bookingId, {
      include: [
        { model: Listing, as: 'listing' },
        { model: User, as: 'tenant' },
        { model: Review, as: 'review' },
      ],
    });

    if (!booking) {
      throw new ApiError(404, 'الحجز غير موجود');
    }

    return booking;
  }

  async createReview(bookingId, reviewerId, data) {
    const booking = await this.getById(bookingId);

    if (booking.tenantId !== reviewerId) {
      throw new ApiError(403, 'لا يمكنك تقييم هذا الحجز');
    }

    if (booking.status !== BookingStatus.COMPLETED) {
      throw new ApiError(400, 'لا يمكن التقييم إلا بعد اكتمال الحجز');
    }

    const existingReview = await Review.findOne({ where: { bookingId } });
    if (existingReview) {
      throw new ApiError(400, 'تم التقييم مسبقاً');
    }

    const review = await Review.create({
      bookingId,
      reviewerId,
      rating: data.rating,
      comment: data.comment,
    });

    return review;
  }

  async updateStatus(bookingId, status) {
    const booking = await Booking.findByPk(bookingId);
    if (!booking) {
      throw new ApiError(404, 'الحجز غير موجود');
    }

    booking.status = status;
    await booking.save();

    return this.getById(bookingId);
  }

  async cancel(bookingId, userId) {
    const booking = await this.getById(bookingId);

    if (booking.tenantId !== userId) {
      throw new ApiError(403, 'ليس لديك صلاحية لإلغاء هذا الحجز');
    }

    if (![BookingStatus.PENDING, BookingStatus.APPROVED].includes(booking.status)) {
      throw new ApiError(400, 'لا يمكن إلغاء هذا الحجز');
    }

    booking.status = BookingStatus.CANCELLED;
    await booking.save();

    return booking;
  }
}

module.exports = new BookingService();
