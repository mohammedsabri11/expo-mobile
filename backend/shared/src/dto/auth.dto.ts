import { IsEmail, IsString, MinLength, IsEnum, IsOptional, Matches, IsBoolean } from 'class-validator';
import { UserRole } from '../enums';

export class RegisterDto {
  @IsEmail({}, { message: 'البريد الإلكتروني غير صالح' })
  email: string;

  @IsString()
  @MinLength(8, { message: 'كلمة المرور يجب أن تكون 8 أحرف على الأقل' })
  @Matches(/^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)/, {
    message: 'كلمة المرور يجب أن تحتوي على حرف كبير وحرف صغير ورقم',
  })
  password: string;

  @IsString()
  @IsOptional()
  @Matches(/^\+966[0-9]{9}$/, { message: 'رقم الجوال يجب أن يكون بصيغة +966XXXXXXXXX' })
  phone?: string;

  @IsEnum(UserRole)
  @IsOptional()
  role?: UserRole = UserRole.TENANT;

  @IsString()
  @IsOptional()
  fullNameAr?: string;

  @IsString()
  @IsOptional()
  fullNameEn?: string;
}

export class LoginDto {
  @IsEmail({}, { message: 'البريد الإلكتروني غير صالح' })
  email: string;

  @IsString()
  @MinLength(1, { message: 'كلمة المرور مطلوبة' })
  password: string;
}

export class RefreshTokenDto {
  @IsString()
  refreshToken: string;
}

export class UpdateProfileDto {
  @IsString()
  @IsOptional()
  fullNameAr?: string;

  @IsString()
  @IsOptional()
  fullNameEn?: string;

  @IsString()
  @IsOptional()
  @Matches(/^\+966[0-9]{9}$/, { message: 'رقم الجوال يجب أن يكون بصيغة +966XXXXXXXXX' })
  phone?: string;

  @IsString()
  @IsOptional()
  bioAr?: string;

  @IsString()
  @IsOptional()
  bioEn?: string;

  @IsString()
  @IsOptional()
  companyNameAr?: string;

  @IsString()
  @IsOptional()
  companyNameEn?: string;

  @IsString()
  @IsOptional()
  commercialRegister?: string;
}

export class KybSubmissionDto {
  @IsString()
  documentType: string; // 'commercial_register', 'national_id', 'vat_certificate'

  @IsString()
  documentUrl: string;
}

export class KybReviewDto {
  @IsBoolean()
  approved: boolean;

  @IsString()
  @IsOptional()
  rejectionReason?: string;
}

export class AuthResponseDto {
  accessToken: string;
  refreshToken: string;
  expiresIn: number;
  user: {
    id: string;
    email: string;
    role: UserRole;
    profile?: {
      fullNameAr?: string;
      fullNameEn?: string;
      avatarUrl?: string;
    };
  };
}
