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
import { EventMap } from '../../events/entities/event-map.entity';
import { Listing } from '../../listings/entities/listing.entity';

@Entity('zones')
export class Zone {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ name: 'map_id' })
  mapId: string;

  @Column({ name: 'name_ar' })
  nameAr: string;

  @Column({ name: 'name_en' })
  nameEn: string;

  @Column({ name: 'zone_type', nullable: true })
  zoneType: string;

  @Column({ name: 'description_ar', type: 'text', nullable: true })
  descriptionAr: string;

  @Column({ name: 'description_en', type: 'text', nullable: true })
  descriptionEn: string;

  @Column({ name: 'svg_path_data', type: 'text', nullable: true })
  svgPathData: string;

  @Column({ name: 'color_hex', default: '#3B82F6' })
  colorHex: string;

  @CreateDateColumn({ name: 'created_at' })
  createdAt: Date;

  @UpdateDateColumn({ name: 'updated_at' })
  updatedAt: Date;

  @ManyToOne(() => EventMap, (map) => map.zones)
  @JoinColumn({ name: 'map_id' })
  map: EventMap;

  @OneToMany(() => Listing, (listing) => listing.zone)
  listings: Listing[];
}
