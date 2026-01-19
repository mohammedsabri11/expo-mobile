import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Event, EventStatus } from './entities/event.entity';
import { EventMap } from './entities/event-map.entity';

@Injectable()
export class EventsService {
  constructor(
    @InjectRepository(Event)
    private readonly eventRepository: Repository<Event>,
    @InjectRepository(EventMap)
    private readonly mapRepository: Repository<EventMap>,
  ) {}

  async findAll(query: { status?: EventStatus; page?: number; limit?: number }) {
    const { status, page = 1, limit = 10 } = query;
    const qb = this.eventRepository.createQueryBuilder('event');

    if (status) {
      qb.where('event.status = :status', { status });
    } else {
      qb.where('event.status = :status', { status: EventStatus.ACTIVE });
    }

    const [items, total] = await qb
      .orderBy('event.startDate', 'ASC')
      .skip((page - 1) * limit)
      .take(limit)
      .getManyAndCount();

    return { items, total, page, limit, totalPages: Math.ceil(total / limit) };
  }

  async findById(id: string) {
    const event = await this.eventRepository.findOne({
      where: { id },
      relations: ['maps', 'maps.zones'],
    });

    if (!event) {
      throw new NotFoundException('الفعالية غير موجودة');
    }

    return event;
  }

  async create(dto: Partial<Event>) {
    const event = this.eventRepository.create(dto);
    return this.eventRepository.save(event);
  }

  async update(id: string, dto: Partial<Event>) {
    const event = await this.findById(id);
    Object.assign(event, dto);
    return this.eventRepository.save(event);
  }

  async getMaps(eventId: string) {
    return this.mapRepository.find({
      where: { eventId },
      relations: ['zones'],
      order: { floorNumber: 'ASC' },
    });
  }

  async createMap(dto: Partial<EventMap>) {
    const map = this.mapRepository.create(dto);
    return this.mapRepository.save(map);
  }
}
