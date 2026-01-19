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

@Controller()
export class ListingGatewayController {
  constructor(
    @Inject('LISTING_SERVICE') private readonly listingClient: ClientProxy,
    @Inject('AUTH_SERVICE') private readonly authClient: ClientProxy,
  ) {}

  // Events
  @Get('events')
  async getEvents(@Query() query: any) {
    return firstValueFrom(
      this.listingClient.send('listing.get_events', query).pipe(timeout(10000)),
    );
  }

  @Get('events/:id')
  async getEvent(@Param('id') id: string) {
    return firstValueFrom(
      this.listingClient.send('listing.get_event', { id }).pipe(timeout(10000)),
    );
  }

  @Post('events')
  async createEvent(
    @Headers('authorization') authHeader: string,
    @Body() dto: any,
  ) {
    const user = await this.validateAndGetUser(authHeader, ['admin']);
    return firstValueFrom(
      this.listingClient
        .send('listing.create_event', { ...dto, createdBy: user.id })
        .pipe(timeout(10000)),
    );
  }

  @Put('events/:id')
  async updateEvent(
    @Headers('authorization') authHeader: string,
    @Param('id') id: string,
    @Body() dto: any,
  ) {
    await this.validateAndGetUser(authHeader, ['admin']);
    return firstValueFrom(
      this.listingClient
        .send('listing.update_event', { id, ...dto })
        .pipe(timeout(10000)),
    );
  }

  // Zones
  @Get('events/:eventId/zones')
  async getZones(@Param('eventId') eventId: string) {
    return firstValueFrom(
      this.listingClient
        .send('listing.get_zones', { eventId })
        .pipe(timeout(10000)),
    );
  }

  @Post('zones')
  async createZone(
    @Headers('authorization') authHeader: string,
    @Body() dto: any,
  ) {
    await this.validateAndGetUser(authHeader, ['admin']);
    return firstValueFrom(
      this.listingClient.send('listing.create_zone', dto).pipe(timeout(10000)),
    );
  }

  // Listings
  @Get('listings')
  async searchListings(@Query() query: any) {
    return firstValueFrom(
      this.listingClient.send('listing.search', query).pipe(timeout(10000)),
    );
  }

  @Get('listings/:id')
  async getListing(@Param('id') id: string) {
    return firstValueFrom(
      this.listingClient
        .send('listing.get_listing', { id })
        .pipe(timeout(10000)),
    );
  }

  @Post('listings')
  async createListing(
    @Headers('authorization') authHeader: string,
    @Body() dto: any,
  ) {
    const user = await this.validateAndGetUser(authHeader, ['investor']);
    return firstValueFrom(
      this.listingClient
        .send('listing.create_listing', { ...dto, investorId: user.id })
        .pipe(timeout(10000)),
    );
  }

  @Put('listings/:id')
  async updateListing(
    @Headers('authorization') authHeader: string,
    @Param('id') id: string,
    @Body() dto: any,
  ) {
    const user = await this.validateAndGetUser(authHeader, ['investor', 'admin']);
    return firstValueFrom(
      this.listingClient
        .send('listing.update_listing', { id, userId: user.id, userRole: user.role, ...dto })
        .pipe(timeout(10000)),
    );
  }

  @Get('investor/listings')
  async getMyListings(
    @Headers('authorization') authHeader: string,
    @Query() query: any,
  ) {
    const user = await this.validateAndGetUser(authHeader, ['investor']);
    return firstValueFrom(
      this.listingClient
        .send('listing.get_investor_listings', { investorId: user.id, ...query })
        .pipe(timeout(10000)),
    );
  }

  // Maps
  @Get('events/:eventId/maps')
  async getMaps(@Param('eventId') eventId: string) {
    return firstValueFrom(
      this.listingClient
        .send('listing.get_maps', { eventId })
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
