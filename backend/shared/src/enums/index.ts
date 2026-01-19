export enum UserRole {
  ADMIN = 'admin',
  INVESTOR = 'investor',
  TENANT = 'tenant',
}

export enum KybStatus {
  PENDING = 'pending',
  APPROVED = 'approved',
  REJECTED = 'rejected',
}

export enum EventStatus {
  DRAFT = 'draft',
  ACTIVE = 'active',
  COMPLETED = 'completed',
  CANCELLED = 'cancelled',
}

export enum ListingStatus {
  AVAILABLE = 'available',
  BOOKED = 'booked',
  UNAVAILABLE = 'unavailable',
  PENDING_APPROVAL = 'pending_approval',
}

export enum BookingStatus {
  PENDING = 'pending',
  APPROVED = 'approved',
  REJECTED = 'rejected',
  PAID = 'paid',
  COMPLETED = 'completed',
  CANCELLED = 'cancelled',
}

export enum PaymentStatus {
  PENDING = 'pending',
  SUCCESS = 'success',
  FAILED = 'failed',
  REFUNDED = 'refunded',
}

export enum PaymentGateway {
  MOCK = 'mock',
  STRIPE = 'stripe',
  TAP = 'tap',
  HYPERPAY = 'hyperpay',
}

export enum ZoneType {
  FOOD_COURT = 'food_court',
  RETAIL = 'retail',
  ENTERTAINMENT = 'entertainment',
  SERVICES = 'services',
}

export enum NotificationType {
  BOOKING_REQUEST = 'booking_request',
  BOOKING_APPROVED = 'booking_approved',
  BOOKING_REJECTED = 'booking_rejected',
  PAYMENT_RECEIVED = 'payment_received',
  REVIEW_RECEIVED = 'review_received',
  KYB_APPROVED = 'kyb_approved',
  KYB_REJECTED = 'kyb_rejected',
}
