import { Controller, Get, Post, Put, Body, Param, Query } from '@nestjs/common';
import { MessagePattern, Payload } from '@nestjs/microservices';
import { ListingsService } from './listings.service';

@Controller('listings')
export class ListingsController {
  constructor(private readonly listingsService: ListingsService) {}

  @Get()
  async search(@Query() query: any) {
    return { success: true, data: await this.listingsService.search(query) };
  }

  @Get(':id')
  async findById(@Param('id') id: string) {
    return { success: true, data: await this.listingsService.findById(id) };
  }

  @Post()
  async create(@Body() dto: any) {
    return { success: true, data: await this.listingsService.create(dto), message: 'تم إنشاء الموقع بنجاح' };
  }

  @Put(':id')
  async update(@Param('id') id: string, @Body() body: any) {
    const { userId, userRole, ...dto } = body;
    return { success: true, data: await this.listingsService.update(id, userId, userRole, dto), message: 'تم تحديث الموقع بنجاح' };
  }

  // Microservice patterns
  @MessagePattern('listing.search')
  async handleSearch(@Payload() query: any) {
    return this.listingsService.search(query);
  }

  @MessagePattern('listing.get_listing')
  async handleGetListing(@Payload() data: { id: string }) {
    return this.listingsService.findById(data.id);
  }

  @MessagePattern('listing.create_listing')
  async handleCreateListing(@Payload() dto: any) {
    return this.listingsService.create(dto);
  }

  @MessagePattern('listing.update_listing')
  async handleUpdateListing(@Payload() data: any) {
    const { id, userId, userRole, ...dto } = data;
    return this.listingsService.update(id, userId, userRole, dto);
  }

  @MessagePattern('listing.get_investor_listings')
  async handleGetInvestorListings(@Payload() data: { investorId: string; page?: number; limit?: number }) {
    return this.listingsService.getInvestorListings(data.investorId, data.page, data.limit);
  }
}
