import { Controller } from '@nestjs/common';
import { MessagePattern, Payload } from '@nestjs/microservices';
import { BookingsService } from './bookings.service';

@Controller()
export class BookingsController {
  constructor(private readonly bookingsService: BookingsService) {}

  @MessagePattern('booking.check_availability')
  async checkAvailability(@Payload() dto: any) {
    return this.bookingsService.checkAvailability(dto);
  }

  @MessagePattern('booking.create')
  async create(@Payload() dto: any) {
    return this.bookingsService.create(dto);
  }

  @MessagePattern('booking.respond')
  async respond(@Payload() data: { bookingId: string; investorId: string; action: 'approved' | 'rejected'; rejectionReason?: string }) {
    return this.bookingsService.respond(data.bookingId, data.investorId, data.action, data.rejectionReason);
  }

  @MessagePattern('booking.get_my_bookings')
  async getMyBookings(@Payload() data: { userId: string; userRole: string; status?: any; page?: number; limit?: number }) {
    return this.bookingsService.getMyBookings(data.userId, data.userRole, data);
  }

  @MessagePattern('booking.get_booking')
  async getBooking(@Payload() data: { id: string }) {
    return this.bookingsService.getBooking(data.id);
  }

  @MessagePattern('booking.create_review')
  async createReview(@Payload() data: { bookingId: string; reviewerId: string; rating: number; comment?: string }) {
    return this.bookingsService.createReview(data.bookingId, data.reviewerId, data);
  }

  @MessagePattern('booking.update_status')
  async updateStatus(@Payload() data: { id: string; status: any }) {
    return this.bookingsService.updateStatus(data.id, data.status);
  }
}
