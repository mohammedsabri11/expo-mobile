import { Controller, Get, Post, Put, Body, Param, Query } from '@nestjs/common';
import { MessagePattern, Payload } from '@nestjs/microservices';
import { EventsService } from './events.service';

@Controller('events')
export class EventsController {
  constructor(private readonly eventsService: EventsService) {}

  @Get()
  async findAll(@Query() query: any) {
    return { success: true, data: await this.eventsService.findAll(query) };
  }

  @Get(':id')
  async findById(@Param('id') id: string) {
    return { success: true, data: await this.eventsService.findById(id) };
  }

  @Post()
  async create(@Body() dto: any) {
    return { success: true, data: await this.eventsService.create(dto), message: 'تم إنشاء الفعالية بنجاح' };
  }

  @Put(':id')
  async update(@Param('id') id: string, @Body() dto: any) {
    return { success: true, data: await this.eventsService.update(id, dto), message: 'تم تحديث الفعالية بنجاح' };
  }

  @Get(':id/maps')
  async getMaps(@Param('id') id: string) {
    return { success: true, data: await this.eventsService.getMaps(id) };
  }

  // Microservice patterns
  @MessagePattern('listing.get_events')
  async handleGetEvents(@Payload() query: any) {
    return this.eventsService.findAll(query);
  }

  @MessagePattern('listing.get_event')
  async handleGetEvent(@Payload() data: { id: string }) {
    return this.eventsService.findById(data.id);
  }

  @MessagePattern('listing.create_event')
  async handleCreateEvent(@Payload() dto: any) {
    return this.eventsService.create(dto);
  }

  @MessagePattern('listing.update_event')
  async handleUpdateEvent(@Payload() data: any) {
    const { id, ...dto } = data;
    return this.eventsService.update(id, dto);
  }

  @MessagePattern('listing.get_maps')
  async handleGetMaps(@Payload() data: { eventId: string }) {
    return this.eventsService.getMaps(data.eventId);
  }
}
