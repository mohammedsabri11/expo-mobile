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
import { Event } from './event.entity';
import { Zone } from '../../zones/entities/zone.entity';

@Entity('event_maps')
export class EventMap {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ name: 'event_id' })
  eventId: string;

  @Column({ name: 'name_ar', nullable: true })
  nameAr: string;

  @Column({ name: 'name_en', nullable: true })
  nameEn: string;

  @Column({ name: 'map_image_url', type: 'text', nullable: true })
  mapImageUrl: string;

  @Column({ name: 'map_svg_data', type: 'text', nullable: true })
  mapSvgData: string;

  @Column({ name: 'floor_number', default: 1 })
  floorNumber: number;

  @CreateDateColumn({ name: 'created_at' })
  createdAt: Date;

  @UpdateDateColumn({ name: 'updated_at' })
  updatedAt: Date;

  @ManyToOne(() => Event, (event) => event.maps)
  @JoinColumn({ name: 'event_id' })
  event: Event;

  @OneToMany(() => Zone, (zone) => zone.map)
  zones: Zone[];
}
