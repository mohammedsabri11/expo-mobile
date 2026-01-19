import { IsString, IsUUID, IsOptional, IsEnum, IsNumber, Min, Max } from 'class-validator';
import { Type } from 'class-transformer';
import { BookingStatus } from '../enums';

export class CreateBookingDto {
  @IsUUID()
  listingId: string;

  @IsString()
  startDate: string; // ISO date string

  @IsString()
  endDate: string;

  @IsString()
  @IsOptional()
  notes?: string;
}

export class RespondToBookingDto {
  @IsEnum(['approved', 'rejected'])
  action: 'approved' | 'rejected';

  @IsString()
  @IsOptional()
  rejectionReason?: string;
}

export class CheckAvailabilityDto {
  @IsUUID()
  listingId: string;

  @IsString()
  startDate: string;

  @IsString()
  endDate: string;
}

export class CheckAvailabilityResponseDto {
  isAvailable: boolean;
  totalPrice: number;
  breakdown: {
    basePrice: number;
    days: number;
    subtotal: number;
    vatRate: number;
    vatAmount: number;
    commissionRate: number;
    commissionAmount: number;
    total: number;
  };
  conflictingBookings?: {
    startDate: string;
    endDate: string;
  }[];
}

export class MyBookingsQueryDto {
  @IsEnum(BookingStatus)
  @IsOptional()
  status?: BookingStatus;

  @IsNumber()
  @IsOptional()
  @Type(() => Number)
  @Min(1)
  page?: number = 1;

  @IsNumber()
  @IsOptional()
  @Type(() => Number)
  @Min(1)
  @Max(50)
  limit?: number = 10;
}

export class CreateReviewDto {
  @IsNumber()
  @Min(1)
  @Max(5)
  rating: number;

  @IsString()
  @IsOptional()
  comment?: string;
}

export class RespondToReviewDto {
  @IsString()
  response: string;
}

// Booking response DTOs
export class BookingResponseDto {
  id: string;
  listing: {
    id: string;
    unitNumber: string;
    zone: {
      id: string;
      nameAr: string;
      nameEn: string;
    };
    event: {
      id: string;
      nameAr: string;
      nameEn: string;
    };
  };
  tenant: {
    id: string;
    fullNameAr?: string;
    fullNameEn?: string;
    email: string;
  };
  startDate: string;
  endDate: string;
  totalPrice: number;
  status: BookingStatus;
  contractUrl?: string;
  createdAt: string;
}
