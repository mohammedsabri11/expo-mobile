import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
  ManyToOne,
  OneToMany,
  JoinColumn,
} from 'typeorm';
import { Zone } from '../../zones/entities/zone.entity';
import { ListingImage } from './listing-image.entity';

export enum ListingStatus {
  AVAILABLE = 'available',
  BOOKED = 'booked',
  UNAVAILABLE = 'unavailable',
  PENDING_APPROVAL = 'pending_approval',
}

@Entity('listings')
export class Listing {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ name: 'investor_id' })
  investorId: string;

  @Column({ name: 'zone_id' })
  zoneId: string;

  @Column({ name: 'unit_number' })
  unitNumber: string;

  @Column({ name: 'area_sqm', type: 'decimal', precision: 10, scale: 2, nullable: true })
  areaSqm: number;

  @Column({ name: 'base_price', type: 'decimal', precision: 12, scale: 2 })
  basePrice: number;

  @Column({ default: 'SAR' })
  currency: string;

  @Column({ name: 'description_ar', type: 'text', nullable: true })
  descriptionAr: string;

  @Column({ name: 'description_en', type: 'text', nullable: true })
  descriptionEn: string;

  @Column({ type: 'jsonb', default: [] })
  amenities: string[];

  @Column({ type: 'jsonb', default: [] })
  restrictions: string[];

  @Column({ name: 'operating_hours', type: 'jsonb', nullable: true })
  operatingHours: { start: string; end: string };

  @Column({
    type: 'enum',
    enum: ListingStatus,
    default: ListingStatus.PENDING_APPROVAL,
  })
  status: ListingStatus;

  @Column({ name: 'position_on_map', type: 'jsonb', nullable: true })
  positionOnMap: { x: number; y: number };

  @CreateDateColumn({ name: 'created_at' })
  createdAt: Date;

  @UpdateDateColumn({ name: 'updated_at' })
  updatedAt: Date;

  @ManyToOne(() => Zone, (zone) => zone.listings)
  @JoinColumn({ name: 'zone_id' })
  zone: Zone;

  @OneToMany(() => ListingImage, (image) => image.listing)
  images: ListingImage[];
}
