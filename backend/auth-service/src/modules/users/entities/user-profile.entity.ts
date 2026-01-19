import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
  OneToOne,
  JoinColumn,
} from 'typeorm';
import { User } from './user.entity';

@Entity('user_profiles')
export class UserProfile {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ name: 'user_id' })
  userId: string;

  @Column({ name: 'full_name_ar', nullable: true })
  fullNameAr: string;

  @Column({ name: 'full_name_en', nullable: true })
  fullNameEn: string;

  @Column({ name: 'avatar_url', nullable: true })
  avatarUrl: string;

  @Column({ name: 'bio_ar', type: 'text', nullable: true })
  bioAr: string;

  @Column({ name: 'bio_en', type: 'text', nullable: true })
  bioEn: string;

  @Column({ name: 'company_name_ar', nullable: true })
  companyNameAr: string;

  @Column({ name: 'company_name_en', nullable: true })
  companyNameEn: string;

  @Column({ name: 'commercial_register', nullable: true })
  commercialRegister: string;

  @CreateDateColumn({ name: 'created_at' })
  createdAt: Date;

  @UpdateDateColumn({ name: 'updated_at' })
  updatedAt: Date;

  // Relations
  @OneToOne(() => User, (user) => user.profile)
  @JoinColumn({ name: 'user_id' })
  user: User;
}
