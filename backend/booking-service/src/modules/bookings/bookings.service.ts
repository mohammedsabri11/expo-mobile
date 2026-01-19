import { Injectable, NotFoundException, BadRequestException, ForbiddenException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, Not, In } from 'typeorm';
import { Booking, BookingStatus } from './entities/booking.entity';
import { Review } from './entities/review.entity';

const VAT_RATE = 15;
const COMMISSION_RATE = 10;

@Injectable()
export class BookingsService {
  constructor(
    @InjectRepository(Booking)
    private readonly bookingRepository: Repository<Booking>,
    @InjectRepository(Review)
    private readonly reviewRepository: Repository<Review>,
  ) {}

  async checkAvailability(dto: { listingId: string; startDate: string; endDate: string; basePrice: number }) {
    const start = new Date(dto.startDate);
    const end = new Date(dto.endDate);
    const days = Math.ceil((end.getTime() - start.getTime()) / (1000 * 60 * 60 * 24)) + 1;

    const conflicts = await this.bookingRepository
      .createQueryBuilder('b')
      .where('b.listingId = :listingId', { listingId: dto.listingId })
      .andWhere('b.status IN (:...statuses)', { statuses: [BookingStatus.APPROVED, BookingStatus.PAID] })
      .andWhere('(b.startDate <= :end AND b.endDate >= :start)', { start: dto.startDate, end: dto.endDate })
      .getMany();

    const subtotal = dto.basePrice * days;
    const vatAmount = subtotal * (VAT_RATE / 100);
    const commissionAmount = subtotal * (COMMISSION_RATE / 100);
    const total = subtotal + vatAmount;

    return {
      isAvailable: conflicts.length === 0,
      totalPrice: total,
      breakdown: { basePrice: dto.basePrice, days, subtotal, vatRate: VAT_RATE, vatAmount, commissionRate: COMMISSION_RATE, commissionAmount, total },
      conflictingBookings: conflicts.map((c) => ({ startDate: c.startDate, endDate: c.endDate })),
    };
  }

  async create(dto: { listingId: string; tenantId: string; startDate: string; endDate: string; totalPrice: number; notes?: string }) {
    const booking = this.bookingRepository.create({
      ...dto,
      status: BookingStatus.PENDING,
      vatRate: VAT_RATE,
      vatAmount: dto.totalPrice * (VAT_RATE / 115), // Reverse calculate from total
      commissionRate: COMMISSION_RATE,
      commissionAmount: (dto.totalPrice / 1.15) * (COMMISSION_RATE / 100),
    });
    return this.bookingRepository.save(booking);
  }

  async respond(bookingId: string, investorId: string, action: 'approved' | 'rejected', rejectionReason?: string) {
    const booking = await this.bookingRepository.findOne({ where: { id: bookingId } });
    if (!booking) throw new NotFoundException('الحجز غير موجود');
    if (booking.status !== BookingStatus.PENDING) throw new BadRequestException('لا يمكن الرد على هذا الحجز');

    booking.status = action === 'approved' ? BookingStatus.APPROVED : BookingStatus.REJECTED;
    booking.investorResponseAt = new Date();
    if (rejectionReason) booking.notes = rejectionReason;

    return this.bookingRepository.save(booking);
  }

  async getMyBookings(userId: string, userRole: string, query: { status?: BookingStatus; page?: number; limit?: number }) {
    const { status, page = 1, limit = 10 } = query;
    const qb = this.bookingRepository.createQueryBuilder('b');

    if (userRole === 'tenant') {
      qb.where('b.tenantId = :userId', { userId });
    }
    // For investor, we'd need to join with listings - simplified here

    if (status) qb.andWhere('b.status = :status', { status });

    const [items, total] = await qb.orderBy('b.createdAt', 'DESC').skip((page - 1) * limit).take(limit).getManyAndCount();
    return { items, total, page, limit, totalPages: Math.ceil(total / limit) };
  }

  async getBooking(id: string) {
    const booking = await this.bookingRepository.findOne({ where: { id }, relations: ['review'] });
    if (!booking) throw new NotFoundException('الحجز غير موجود');
    return booking;
  }

  async createReview(bookingId: string, reviewerId: string, dto: { rating: number; comment?: string }) {
    const booking = await this.getBooking(bookingId);
    if (booking.tenantId !== reviewerId) throw new ForbiddenException('لا يمكنك تقييم هذا الحجز');
    if (booking.status !== BookingStatus.COMPLETED) throw new BadRequestException('لا يمكن التقييم إلا بعد اكتمال الحجز');

    const existing = await this.reviewRepository.findOne({ where: { bookingId } });
    if (existing) throw new BadRequestException('تم التقييم مسبقاً');

    const review = this.reviewRepository.create({ bookingId, reviewerId, ...dto });
    return this.reviewRepository.save(review);
  }

  async updateStatus(id: string, status: BookingStatus) {
    await this.bookingRepository.update(id, { status });
    return this.getBooking(id);
  }
}
