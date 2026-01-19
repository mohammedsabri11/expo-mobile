import {
  Controller,
  Post,
  Get,
  Body,
  UseGuards,
  Request,
  HttpCode,
  HttpStatus,
} from '@nestjs/common';
import { MessagePattern, Payload } from '@nestjs/microservices';
import { AuthService } from './auth.service';
import { JwtAuthGuard } from './guards/jwt-auth.guard';
import { UserRole } from '../users/entities/user.entity';

// DTOs
class RegisterDto {
  email: string;
  password: string;
  phone?: string;
  role?: UserRole;
  fullNameAr?: string;
  fullNameEn?: string;
}

class LoginDto {
  email: string;
  password: string;
}

class RefreshTokenDto {
  refreshToken: string;
}

@Controller('auth')
export class AuthController {
  constructor(private readonly authService: AuthService) {}

  // HTTP Endpoints
  @Post('register')
  async register(@Body() dto: RegisterDto) {
    const result = await this.authService.register(dto);
    return {
      success: true,
      data: result,
      message: 'تم إنشاء الحساب بنجاح',
    };
  }

  @Post('login')
  @HttpCode(HttpStatus.OK)
  async login(@Body() dto: LoginDto) {
    const result = await this.authService.login(dto);
    return {
      success: true,
      data: result,
      message: 'تم تسجيل الدخول بنجاح',
    };
  }

  @Post('refresh')
  @HttpCode(HttpStatus.OK)
  async refresh(@Body() dto: RefreshTokenDto) {
    const result = await this.authService.refreshTokens(dto.refreshToken);
    return {
      success: true,
      data: result,
    };
  }

  @Post('logout')
  @UseGuards(JwtAuthGuard)
  @HttpCode(HttpStatus.OK)
  async logout(@Request() req: any, @Body() body: { refreshToken?: string }) {
    await this.authService.logout(req.user.id, body.refreshToken);
    return {
      success: true,
      message: 'تم تسجيل الخروج بنجاح',
    };
  }

  @Get('profile')
  @UseGuards(JwtAuthGuard)
  async getProfile(@Request() req: any) {
    const user = await this.authService.getUserById(req.user.id);
    return {
      success: true,
      data: {
        id: user.id,
        email: user.email,
        phone: user.phone,
        role: user.role,
        isVerified: user.isVerified,
        profile: user.profile
          ? {
              fullNameAr: user.profile.fullNameAr,
              fullNameEn: user.profile.fullNameEn,
              avatarUrl: user.profile.avatarUrl,
              bioAr: user.profile.bioAr,
              bioEn: user.profile.bioEn,
              companyNameAr: user.profile.companyNameAr,
              companyNameEn: user.profile.companyNameEn,
              commercialRegister: user.profile.commercialRegister,
            }
          : null,
      },
    };
  }

  // Microservice Message Patterns
  @MessagePattern('auth.register')
  async handleRegister(@Payload() dto: RegisterDto) {
    return this.authService.register(dto);
  }

  @MessagePattern('auth.login')
  async handleLogin(@Payload() dto: LoginDto) {
    return this.authService.login(dto);
  }

  @MessagePattern('auth.refresh')
  async handleRefresh(@Payload() dto: RefreshTokenDto) {
    return this.authService.refreshTokens(dto.refreshToken);
  }

  @MessagePattern('auth.validate_token')
  async handleValidateToken(@Payload() data: { token: string }) {
    const user = await this.authService.validateToken(data.token);
    return user
      ? {
          valid: true,
          user: {
            id: user.id,
            email: user.email,
            role: user.role,
          },
        }
      : { valid: false };
  }

  @MessagePattern('auth.get_user')
  async handleGetUser(@Payload() data: { userId: string }) {
    return this.authService.getUserById(data.userId);
  }
}
