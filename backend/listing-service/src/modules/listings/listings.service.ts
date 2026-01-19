import { Injectable, NotFoundException, ForbiddenException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Listing, ListingStatus } from './entities/listing.entity';
import { ListingImage } from './entities/listing-image.entity';

@Injectable()
export class ListingsService {
  constructor(
    @InjectRepository(Listing)
    private readonly listingRepository: Repository<Listing>,
    @InjectRepository(ListingImage)
    private readonly imageRepository: Repository<ListingImage>,
  ) {}

  async search(query: {
    eventId?: string;
    zoneId?: string;
    minPrice?: number;
    maxPrice?: number;
    status?: ListingStatus;
    page?: number;
    limit?: number;
  }) {
    const { eventId, zoneId, minPrice, maxPrice, status, page = 1, limit = 10 } = query;

    const qb = this.listingRepository
      .createQueryBuilder('listing')
      .leftJoinAndSelect('listing.images', 'images')
      .leftJoinAndSelect('listing.zone', 'zone')
      .leftJoin('zone.map', 'map')
      .leftJoin('map.event', 'event');

    if (eventId) {
      qb.andWhere('event.id = :eventId', { eventId });
    }

    if (zoneId) {
      qb.andWhere('listing.zoneId = :zoneId', { zoneId });
    }

    if (minPrice) {
      qb.andWhere('listing.basePrice >= :minPrice', { minPrice });
    }

    if (maxPrice) {
      qb.andWhere('listing.basePrice <= :maxPrice', { maxPrice });
    }

    qb.andWhere('listing.status = :status', { status: status || ListingStatus.AVAILABLE });

    const [items, total] = await qb
      .orderBy('listing.basePrice', 'ASC')
      .skip((page - 1) * limit)
      .take(limit)
      .getManyAndCount();

    return { items, total, page, limit, totalPages: Math.ceil(total / limit) };
  }

  async findById(id: string) {
    const listing = await this.listingRepository.findOne({
      where: { id },
      relations: ['images', 'zone', 'zone.map', 'zone.map.event'],
    });

    if (!listing) {
      throw new NotFoundException('الموقع غير موجود');
    }

    return listing;
  }

  async create(dto: Partial<Listing> & { images?: string[] }) {
    const { images, ...listingData } = dto;

    const listing = this.listingRepository.create({
      ...listingData,
      status: ListingStatus.PENDING_APPROVAL,
    });

    await this.listingRepository.save(listing);

    if (images && images.length > 0) {
      const imageEntities = images.map((url, index) =>
        this.imageRepository.create({
          listingId: listing.id,
          imageUrl: url,
          isPrimary: index === 0,
          sortOrder: index,
        }),
      );
      await this.imageRepository.save(imageEntities);
    }

    return this.findById(listing.id);
  }

  async update(id: string, userId: string, userRole: string, dto: Partial<Listing>) {
    const listing = await this.findById(id);

    if (userRole !== 'admin' && listing.investorId !== userId) {
      throw new ForbiddenException('ليس لديك صلاحية لتعديل هذا الموقع');
    }

    Object.assign(listing, dto);
    return this.listingRepository.save(listing);
  }

  async getInvestorListings(investorId: string, page = 1, limit = 10) {
    const [items, total] = await this.listingRepository.findAndCount({
      where: { investorId },
      relations: ['images', 'zone'],
      order: { createdAt: 'DESC' },
      skip: (page - 1) * limit,
      take: limit,
    });

    return { items, total, page, limit, totalPages: Math.ceil(total / limit) };
  }

  async updateStatus(id: string, status: ListingStatus) {
    await this.listingRepository.update(id, { status });
    return this.findById(id);
  }
}
