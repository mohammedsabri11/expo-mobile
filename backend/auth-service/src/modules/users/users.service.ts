import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { User, UserRole } from './entities/user.entity';
import { UserProfile } from './entities/user-profile.entity';
import { KybDocument, KybStatus } from './entities/kyb-document.entity';

interface UpdateProfileDto {
  fullNameAr?: string;
  fullNameEn?: string;
  phone?: string;
  bioAr?: string;
  bioEn?: string;
  companyNameAr?: string;
  companyNameEn?: string;
  commercialRegister?: string;
}

interface KybSubmissionDto {
  documentType: string;
  documentUrl: string;
}

interface KybReviewDto {
  approved: boolean;
  rejectionReason?: string;
}

@Injectable()
export class UsersService {
  constructor(
    @InjectRepository(User)
    private readonly userRepository: Repository<User>,
    @InjectRepository(UserProfile)
    private readonly profileRepository: Repository<UserProfile>,
    @InjectRepository(KybDocument)
    private readonly kybRepository: Repository<KybDocument>,
  ) {}

  async findById(id: string): Promise<User> {
    const user = await this.userRepository.findOne({
      where: { id },
      relations: ['profile', 'kybDocuments'],
    });

    if (!user) {
      throw new NotFoundException('المستخدم غير موجود');
    }

    return user;
  }

  async updateProfile(userId: string, dto: UpdateProfileDto): Promise<UserProfile> {
    const user = await this.findById(userId);

    // Update user phone if provided
    if (dto.phone) {
      user.phone = dto.phone;
      await this.userRepository.save(user);
    }

    // Update profile
    let profile = await this.profileRepository.findOne({ where: { userId } });

    if (!profile) {
      profile = this.profileRepository.create({ userId });
    }

    Object.assign(profile, {
      fullNameAr: dto.fullNameAr ?? profile.fullNameAr,
      fullNameEn: dto.fullNameEn ?? profile.fullNameEn,
      bioAr: dto.bioAr ?? profile.bioAr,
      bioEn: dto.bioEn ?? profile.bioEn,
      companyNameAr: dto.companyNameAr ?? profile.companyNameAr,
      companyNameEn: dto.companyNameEn ?? profile.companyNameEn,
      commercialRegister: dto.commercialRegister ?? profile.commercialRegister,
    });

    return this.profileRepository.save(profile);
  }

  async submitKyb(userId: string, dto: KybSubmissionDto): Promise<KybDocument> {
    const user = await this.findById(userId);

    if (user.role !== UserRole.INVESTOR) {
      throw new BadRequestException('التوثيق متاح للمستثمرين فقط');
    }

    // Check if document type already exists and is pending/approved
    const existingDoc = await this.kybRepository.findOne({
      where: {
        userId,
        documentType: dto.documentType,
        status: KybStatus.PENDING,
      },
    });

    if (existingDoc) {
      throw new BadRequestException('يوجد طلب توثيق قيد المراجعة لهذا النوع من المستندات');
    }

    const kybDoc = this.kybRepository.create({
      userId,
      documentType: dto.documentType,
      documentUrl: dto.documentUrl,
      status: KybStatus.PENDING,
    });

    return this.kybRepository.save(kybDoc);
  }

  async reviewKyb(documentId: string, reviewerId: string, dto: KybReviewDto): Promise<KybDocument> {
    const kybDoc = await this.kybRepository.findOne({
      where: { id: documentId },
      relations: ['user'],
    });

    if (!kybDoc) {
      throw new NotFoundException('المستند غير موجود');
    }

    if (kybDoc.status !== KybStatus.PENDING) {
      throw new BadRequestException('تمت مراجعة هذا المستند مسبقاً');
    }

    kybDoc.status = dto.approved ? KybStatus.APPROVED : KybStatus.REJECTED;
    kybDoc.reviewedBy = reviewerId;
    kybDoc.reviewedAt = new Date();

    if (!dto.approved && dto.rejectionReason) {
      kybDoc.rejectionReason = dto.rejectionReason;
    }

    await this.kybRepository.save(kybDoc);

    // If approved, check if all required documents are approved
    if (dto.approved) {
      await this.checkAndUpdateUserVerification(kybDoc.userId);
    }

    return kybDoc;
  }

  async getPendingKybDocuments(page = 1, limit = 10): Promise<{ items: KybDocument[]; total: number }> {
    const [items, total] = await this.kybRepository.findAndCount({
      where: { status: KybStatus.PENDING },
      relations: ['user', 'user.profile'],
      order: { createdAt: 'ASC' },
      skip: (page - 1) * limit,
      take: limit,
    });

    return { items, total };
  }

  async getUserKybDocuments(userId: string): Promise<KybDocument[]> {
    return this.kybRepository.find({
      where: { userId },
      order: { createdAt: 'DESC' },
    });
  }

  private async checkAndUpdateUserVerification(userId: string): Promise<void> {
    // Check if commercial register is approved (minimum requirement)
    const approvedDocs = await this.kybRepository.find({
      where: { userId, status: KybStatus.APPROVED },
    });

    const hasCommercialRegister = approvedDocs.some(
      (doc) => doc.documentType === 'commercial_register',
    );

    if (hasCommercialRegister) {
      await this.userRepository.update(userId, { isVerified: true });
    }
  }

  async getAllUsers(page = 1, limit = 10, role?: UserRole): Promise<{ items: User[]; total: number }> {
    const queryBuilder = this.userRepository
      .createQueryBuilder('user')
      .leftJoinAndSelect('user.profile', 'profile');

    if (role) {
      queryBuilder.where('user.role = :role', { role });
    }

    const [items, total] = await queryBuilder
      .orderBy('user.createdAt', 'DESC')
      .skip((page - 1) * limit)
      .take(limit)
      .getManyAndCount();

    return { items, total };
  }

  async toggleUserStatus(userId: string, isActive: boolean): Promise<User> {
    const user = await this.findById(userId);
    user.isActive = isActive;
    return this.userRepository.save(user);
  }
}
