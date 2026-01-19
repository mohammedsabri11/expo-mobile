import { UserRole, KybStatus, EventStatus, ListingStatus, BookingStatus, PaymentStatus } from '../enums';

// Base interfaces
export interface IBaseEntity {
  id: string;
  createdAt: Date;
  updatedAt: Date;
}

// User interfaces
export interface IUser extends IBaseEntity {
  email: string;
  phone?: string;
  role: UserRole;
  isActive: boolean;
  isVerified: boolean;
}

export interface IUserProfile {
  id: string;
  userId: string;
  fullNameAr?: string;
  fullNameEn?: string;
  avatarUrl?: string;
  bioAr?: string;
  bioEn?: string;
  companyNameAr?: string;
  companyNameEn?: string;
  commercialRegister?: string;
}

export interface IKybDocument {
  id: string;
  userId: string;
  documentType: string;
  documentUrl: string;
  status: KybStatus;
  rejectionReason?: string;
  reviewedBy?: string;
  reviewedAt?: Date;
}

// Event interfaces
export interface IEvent extends IBaseEntity {
  nameAr: string;
  nameEn: string;
  descriptionAr?: string;
  descriptionEn?: string;
  startDate: Date;
  endDate: Date;
  locationAddressAr?: string;
  locationAddressEn?: string;
  coverImageUrl?: string;
  status: EventStatus;
}

export interface IEventMap {
  id: string;
  eventId: string;
  nameAr?: string;
  nameEn?: string;
  mapImageUrl?: string;
  mapSvgData?: string;
  floorNumber: number;
}

export interface IZone {
  id: string;
  mapId: string;
  nameAr: string;
  nameEn: string;
  zoneType?: string;
  descriptionAr?: string;
  descriptionEn?: string;
  colorHex?: string;
}

// Listing interfaces
export interface IListing extends IBaseEntity {
  investorId: string;
  zoneId: string;
  unitNumber: string;
  areaSqm?: number;
  basePrice: number;
  currency: string;
  descriptionAr?: string;
  descriptionEn?: string;
  amenities?: string[];
  restrictions?: string[];
  operatingHours?: { start: string; end: string };
  status: ListingStatus;
}

export interface IListingImage {
  id: string;
  listingId: string;
  imageUrl: string;
  isPrimary: boolean;
  sortOrder: number;
}

// Booking interfaces
export interface IBooking extends IBaseEntity {
  listingId: string;
  tenantId: string;
  startDate: Date;
  endDate: Date;
  totalPrice: number;
  commissionRate: number;
  commissionAmount: number;
  vatRate: number;
  vatAmount: number;
  status: BookingStatus;
  notes?: string;
  contractUrl?: string;
}

// Payment interfaces
export interface IPayment extends IBaseEntity {
  bookingId: string;
  amount: number;
  currency: string;
  paymentMethod?: string;
  gateway: string;
  gatewayTransactionId?: string;
  status: PaymentStatus;
  paidAt?: Date;
}

// Review interface
export interface IReview {
  id: string;
  bookingId: string;
  reviewerId: string;
  rating: number;
  comment?: string;
  response?: string;
  responseAt?: Date;
  createdAt: Date;
}

// API Response interfaces
export interface IApiResponse<T> {
  success: boolean;
  data?: T;
  message?: string;
  errors?: string[];
}

export interface IPaginatedResponse<T> {
  items: T[];
  total: number;
  page: number;
  limit: number;
  totalPages: number;
}

// JWT Payload
export interface IJwtPayload {
  sub: string;
  email: string;
  role: UserRole;
  iat?: number;
  exp?: number;
}
