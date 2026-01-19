import { IsString, IsNumber, IsOptional, IsArray, IsEnum, IsUUID, Min, Max, IsObject } from 'class-validator';
import { Type } from 'class-transformer';
import { EventStatus, ListingStatus, ZoneType } from '../enums';

// Event DTOs
export class CreateEventDto {
  @IsString()
  nameAr: string;

  @IsString()
  nameEn: string;

  @IsString()
  @IsOptional()
  descriptionAr?: string;

  @IsString()
  @IsOptional()
  descriptionEn?: string;

  @IsString()
  startDate: string; // ISO date string

  @IsString()
  endDate: string;

  @IsString()
  @IsOptional()
  locationAddressAr?: string;

  @IsString()
  @IsOptional()
  locationAddressEn?: string;

  @IsString()
  @IsOptional()
  coverImageUrl?: string;
}

export class UpdateEventDto {
  @IsString()
  @IsOptional()
  nameAr?: string;

  @IsString()
  @IsOptional()
  nameEn?: string;

  @IsString()
  @IsOptional()
  descriptionAr?: string;

  @IsString()
  @IsOptional()
  descriptionEn?: string;

  @IsString()
  @IsOptional()
  startDate?: string;

  @IsString()
  @IsOptional()
  endDate?: string;

  @IsEnum(EventStatus)
  @IsOptional()
  status?: EventStatus;

  @IsString()
  @IsOptional()
  coverImageUrl?: string;
}

// Zone DTOs
export class CreateZoneDto {
  @IsUUID()
  mapId: string;

  @IsString()
  nameAr: string;

  @IsString()
  nameEn: string;

  @IsEnum(ZoneType)
  @IsOptional()
  zoneType?: ZoneType;

  @IsString()
  @IsOptional()
  descriptionAr?: string;

  @IsString()
  @IsOptional()
  descriptionEn?: string;

  @IsString()
  @IsOptional()
  colorHex?: string;

  @IsString()
  @IsOptional()
  svgPathData?: string;
}

// Listing DTOs
export class CreateListingDto {
  @IsUUID()
  zoneId: string;

  @IsString()
  unitNumber: string;

  @IsNumber()
  @IsOptional()
  @Min(0)
  areaSqm?: number;

  @IsNumber()
  @Min(0)
  basePrice: number;

  @IsString()
  @IsOptional()
  descriptionAr?: string;

  @IsString()
  @IsOptional()
  descriptionEn?: string;

  @IsArray()
  @IsString({ each: true })
  @IsOptional()
  amenities?: string[];

  @IsArray()
  @IsString({ each: true })
  @IsOptional()
  restrictions?: string[];

  @IsObject()
  @IsOptional()
  operatingHours?: { start: string; end: string };
}

export class UpdateListingDto {
  @IsNumber()
  @IsOptional()
  @Min(0)
  areaSqm?: number;

  @IsNumber()
  @IsOptional()
  @Min(0)
  basePrice?: number;

  @IsString()
  @IsOptional()
  descriptionAr?: string;

  @IsString()
  @IsOptional()
  descriptionEn?: string;

  @IsArray()
  @IsString({ each: true })
  @IsOptional()
  amenities?: string[];

  @IsEnum(ListingStatus)
  @IsOptional()
  status?: ListingStatus;
}

export class SearchListingsDto {
  @IsUUID()
  @IsOptional()
  eventId?: string;

  @IsUUID()
  @IsOptional()
  zoneId?: string;

  @IsNumber()
  @IsOptional()
  @Type(() => Number)
  @Min(0)
  minPrice?: number;

  @IsNumber()
  @IsOptional()
  @Type(() => Number)
  maxPrice?: number;

  @IsNumber()
  @IsOptional()
  @Type(() => Number)
  @Min(0)
  minArea?: number;

  @IsNumber()
  @IsOptional()
  @Type(() => Number)
  maxArea?: number;

  @IsArray()
  @IsString({ each: true })
  @IsOptional()
  amenities?: string[];

  @IsEnum(ListingStatus)
  @IsOptional()
  status?: ListingStatus;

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

// Map DTOs
export class CreateMapDto {
  @IsUUID()
  eventId: string;

  @IsString()
  @IsOptional()
  nameAr?: string;

  @IsString()
  @IsOptional()
  nameEn?: string;

  @IsNumber()
  @IsOptional()
  floorNumber?: number;
}

export class UploadMapImageDto {
  @IsString()
  mapImageUrl: string;

  @IsString()
  @IsOptional()
  mapSvgData?: string;
}
