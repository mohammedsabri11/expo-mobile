import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Zone } from './entities/zone.entity';

@Injectable()
export class ZonesService {
  constructor(
    @InjectRepository(Zone)
    private readonly zoneRepository: Repository<Zone>,
  ) {}

  async findByEventId(eventId: string) {
    return this.zoneRepository
      .createQueryBuilder('zone')
      .leftJoin('zone.map', 'map')
      .where('map.eventId = :eventId', { eventId })
      .orderBy('zone.nameAr', 'ASC')
      .getMany();
  }

  async findById(id: string) {
    const zone = await this.zoneRepository.findOne({
      where: { id },
      relations: ['map', 'listings'],
    });

    if (!zone) {
      throw new NotFoundException('المنطقة غير موجودة');
    }

    return zone;
  }

  async create(dto: Partial<Zone>) {
    const zone = this.zoneRepository.create(dto);
    return this.zoneRepository.save(zone);
  }

  async update(id: string, dto: Partial<Zone>) {
    const zone = await this.findById(id);
    Object.assign(zone, dto);
    return this.zoneRepository.save(zone);
  }
}
