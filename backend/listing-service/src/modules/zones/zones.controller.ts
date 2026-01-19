import { Controller, Get, Post, Put, Body, Param } from '@nestjs/common';
import { MessagePattern, Payload } from '@nestjs/microservices';
import { ZonesService } from './zones.service';

@Controller('zones')
export class ZonesController {
  constructor(private readonly zonesService: ZonesService) {}

  @Get('event/:eventId')
  async findByEventId(@Param('eventId') eventId: string) {
    return { success: true, data: await this.zonesService.findByEventId(eventId) };
  }

  @Get(':id')
  async findById(@Param('id') id: string) {
    return { success: true, data: await this.zonesService.findById(id) };
  }

  @Post()
  async create(@Body() dto: any) {
    return { success: true, data: await this.zonesService.create(dto), message: 'تم إنشاء المنطقة بنجاح' };
  }

  @Put(':id')
  async update(@Param('id') id: string, @Body() dto: any) {
    return { success: true, data: await this.zonesService.update(id, dto), message: 'تم تحديث المنطقة بنجاح' };
  }

  @MessagePattern('listing.get_zones')
  async handleGetZones(@Payload() data: { eventId: string }) {
    return this.zonesService.findByEventId(data.eventId);
  }

  @MessagePattern('listing.create_zone')
  async handleCreateZone(@Payload() dto: any) {
    return this.zonesService.create(dto);
  }
}
