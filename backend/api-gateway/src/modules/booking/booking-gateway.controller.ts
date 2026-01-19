import {
  Controller,
  Get,
  Post,
  Put,
  Body,
  Param,
  Query,
  Headers,
  Inject,
  UnauthorizedException,
  ForbiddenException,
} from '@nestjs/common';
import { ClientProxy } from '@nestjs/microservices';
import { firstValueFrom, timeout } from 'rxjs';

@Controller('bookings')
export class BookingGatewayController {
  constructor(
    @Inject('BOOKING_SERVICE') private readonly bookingClient: ClientProxy,
    @Inject('AUTH_SERVICE') private readonly authClient: ClientProxy,
  ) {}

  @Post('check-availability')
  async checkAvailability(@Body() dto: any) {
    return firstValueFrom(
      this.bookingClient
        .send('booking.check_availability', dto)
        .pipe(timeout(10000)),
    );
  }

  @Post()
  async createBooking(
    @Headers('authorization') authHeader: string,
    @Body() dto: any,
  ) {
    const user = await this.validateAndGetUser(authHeader, ['tenant']);
    return firstValueFrom(
      this.bookingClient
        .send('booking.create', { ...dto, tenantId: user.id })
        .pipe(timeout(10000)),
    );
  }

  @Get('my')
  async getMyBookings(
    @Headers('authorization') authHeader: string,
    @Query() query: any,
  ) {
    const user = await this.validateAndGetUser(authHeader, [
      'tenant',
      'investor',
    ]);
    return firstValueFrom(
      this.bookingClient
        .send('booking.get_my_bookings', {
          userId: user.id,
          userRole: user.role,
          ...query,
        })
        .pipe(timeout(10000)),
    );
  }

  @Get(':id')
  async getBooking(
    @Headers('authorization') authHeader: string,
    @Param('id') id: string,
  ) {
    const user = await this.validateAndGetUser(authHeader, [
      'tenant',
      'investor',
      'admin',
    ]);
    return firstValueFrom(
      this.bookingClient
        .send('booking.get_booking', {
          id,
          userId: user.id,
          userRole: user.role,
        })
        .pipe(timeout(10000)),
    );
  }

  @Put(':id/respond')
  async respondToBooking(
    @Headers('authorization') authHeader: string,
    @Param('id') id: string,
    @Body() dto: any,
  ) {
    const user = await this.validateAndGetUser(authHeader, ['investor']);
    return firstValueFrom(
      this.bookingClient
        .send('booking.respond', { bookingId: id, investorId: user.id, ...dto })
        .pipe(timeout(10000)),
    );
  }

  @Post(':id/review')
  async createReview(
    @Headers('authorization') authHeader: string,
    @Param('id') id: string,
    @Body() dto: any,
  ) {
    const user = await this.validateAndGetUser(authHeader, ['tenant']);
    return firstValueFrom(
      this.bookingClient
        .send('booking.create_review', {
          bookingId: id,
          reviewerId: user.id,
          ...dto,
        })
        .pipe(timeout(10000)),
    );
  }

  private async validateAndGetUser(
    authHeader: string,
    allowedRoles: string[],
  ): Promise<any> {
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      throw new UnauthorizedException('رمز الوصول مطلوب');
    }

    const token = authHeader.substring(7);
    const validation = await firstValueFrom(
      this.authClient
        .send('auth.validate_token', { token })
        .pipe(timeout(5000)),
    );

    if (!validation.valid) {
      throw new UnauthorizedException('غير مصرح لك بالوصول');
    }

    if (!allowedRoles.includes(validation.user.role)) {
      throw new ForbiddenException('ليس لديك صلاحية لهذا الإجراء');
    }

    return validation.user;
  }
}
