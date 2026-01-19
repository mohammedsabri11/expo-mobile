import {
  Controller,
  Get,
  Put,
  Post,
  Body,
  Param,
  Query,
  UseGuards,
  Request,
} from '@nestjs/common';
import { MessagePattern, Payload } from '@nestjs/microservices';
import { UsersService } from './users.service';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard, ROLES_KEY } from '../auth/guards/roles.guard';
import { SetMetadata } from '@nestjs/common';
import { UserRole } from './entities/user.entity';

const Roles = (...roles: UserRole[]) => SetMetadata(ROLES_KEY, roles);

@Controller('users')
export class UsersController {
  constructor(private readonly usersService: UsersService) {}

  // Get current user profile
  @Get('me')
  @UseGuards(JwtAuthGuard)
  async getMe(@Request() req: any) {
    const user = await this.usersService.findById(req.user.id);
    return {
      success: true,
      data: user,
    };
  }

  // Update profile
  @Put('profile')
  @UseGuards(JwtAuthGuard)
  async updateProfile(@Request() req: any, @Body() dto: any) {
    const profile = await this.usersService.updateProfile(req.user.id, dto);
    return {
      success: true,
      data: profile,
      message: 'تم تحديث الملف الشخصي بنجاح',
    };
  }

  // Submit KYB document (Investor only)
  @Post('kyb')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.INVESTOR)
  async submitKyb(@Request() req: any, @Body() dto: any) {
    const doc = await this.usersService.submitKyb(req.user.id, dto);
    return {
      success: true,
      data: doc,
      message: 'تم رفع المستند بنجاح وهو قيد المراجعة',
    };
  }

  // Get my KYB documents
  @Get('kyb')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.INVESTOR)
  async getMyKybDocuments(@Request() req: any) {
    const docs = await this.usersService.getUserKybDocuments(req.user.id);
    return {
      success: true,
      data: docs,
    };
  }

  // Admin: Get all users
  @Get()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.ADMIN)
  async getAllUsers(
    @Query('page') page = 1,
    @Query('limit') limit = 10,
    @Query('role') role?: UserRole,
  ) {
    const result = await this.usersService.getAllUsers(+page, +limit, role);
    return {
      success: true,
      data: {
        items: result.items,
        total: result.total,
        page: +page,
        limit: +limit,
        totalPages: Math.ceil(result.total / +limit),
      },
    };
  }

  // Admin: Get pending KYB documents
  @Get('kyb/pending')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.ADMIN)
  async getPendingKyb(@Query('page') page = 1, @Query('limit') limit = 10) {
    const result = await this.usersService.getPendingKybDocuments(+page, +limit);
    return {
      success: true,
      data: {
        items: result.items,
        total: result.total,
        page: +page,
        limit: +limit,
        totalPages: Math.ceil(result.total / +limit),
      },
    };
  }

  // Admin: Review KYB document
  @Put('kyb/:id/review')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.ADMIN)
  async reviewKyb(@Param('id') id: string, @Request() req: any, @Body() dto: any) {
    const doc = await this.usersService.reviewKyb(id, req.user.id, dto);
    return {
      success: true,
      data: doc,
      message: dto.approved ? 'تم قبول المستند' : 'تم رفض المستند',
    };
  }

  // Admin: Toggle user status
  @Put(':id/status')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.ADMIN)
  async toggleUserStatus(@Param('id') id: string, @Body() body: { isActive: boolean }) {
    const user = await this.usersService.toggleUserStatus(id, body.isActive);
    return {
      success: true,
      data: user,
      message: body.isActive ? 'تم تفعيل الحساب' : 'تم تعطيل الحساب',
    };
  }

  // Microservice patterns
  @MessagePattern('auth.update_profile')
  async handleUpdateProfile(@Payload() data: { userId: string; dto: any }) {
    return this.usersService.updateProfile(data.userId, data.dto);
  }

  @MessagePattern('auth.submit_kyb')
  async handleSubmitKyb(@Payload() data: { userId: string; dto: any }) {
    return this.usersService.submitKyb(data.userId, data.dto);
  }

  @MessagePattern('auth.review_kyb')
  async handleReviewKyb(@Payload() data: { documentId: string; reviewerId: string; dto: any }) {
    return this.usersService.reviewKyb(data.documentId, data.reviewerId, data.dto);
  }
}
