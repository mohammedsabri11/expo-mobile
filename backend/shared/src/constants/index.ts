// Queue names for RabbitMQ
export const QUEUES = {
  AUTH_QUEUE: 'auth_queue',
  LISTING_QUEUE: 'listing_queue',
  BOOKING_QUEUE: 'booking_queue',
  PAYMENT_QUEUE: 'payment_queue',
  NOTIFICATION_QUEUE: 'notification_queue',
} as const;

// Service patterns for microservice communication
export const SERVICE_PATTERNS = {
  // Auth Service
  AUTH_REGISTER: 'auth.register',
  AUTH_LOGIN: 'auth.login',
  AUTH_REFRESH: 'auth.refresh',
  AUTH_VALIDATE_TOKEN: 'auth.validate_token',
  AUTH_GET_USER: 'auth.get_user',
  AUTH_UPDATE_PROFILE: 'auth.update_profile',
  AUTH_SUBMIT_KYB: 'auth.submit_kyb',
  AUTH_REVIEW_KYB: 'auth.review_kyb',

  // Listing Service
  LISTING_GET_EVENTS: 'listing.get_events',
  LISTING_GET_EVENT: 'listing.get_event',
  LISTING_CREATE_EVENT: 'listing.create_event',
  LISTING_UPDATE_EVENT: 'listing.update_event',
  LISTING_GET_ZONES: 'listing.get_zones',
  LISTING_CREATE_ZONE: 'listing.create_zone',
  LISTING_GET_LISTINGS: 'listing.get_listings',
  LISTING_GET_LISTING: 'listing.get_listing',
  LISTING_CREATE_LISTING: 'listing.create_listing',
  LISTING_UPDATE_LISTING: 'listing.update_listing',
  LISTING_SEARCH: 'listing.search',

  // Booking Service
  BOOKING_CHECK_AVAILABILITY: 'booking.check_availability',
  BOOKING_CREATE: 'booking.create',
  BOOKING_RESPOND: 'booking.respond',
  BOOKING_GET_MY_BOOKINGS: 'booking.get_my_bookings',
  BOOKING_GET_BOOKING: 'booking.get_booking',
  BOOKING_CREATE_REVIEW: 'booking.create_review',

  // Payment Service
  PAYMENT_CREATE_SESSION: 'payment.create_session',
  PAYMENT_CONFIRM: 'payment.confirm',
  PAYMENT_GET_STATUS: 'payment.get_status',
  PAYMENT_WEBHOOK: 'payment.webhook',

  // Notification Service
  NOTIFICATION_SEND: 'notification.send',
  NOTIFICATION_GET_USER_NOTIFICATIONS: 'notification.get_user_notifications',
  NOTIFICATION_MARK_READ: 'notification.mark_read',
} as const;

// S3/MinIO bucket names
export const BUCKETS = {
  AVATARS: 'avatars',
  LISTING_IMAGES: 'listing-images',
  EVENT_MAPS: 'event-maps',
  KYB_DOCUMENTS: 'kyb-documents',
  CONTRACTS: 'contracts',
  INVOICES: 'invoices',
} as const;

// Commission and VAT rates
export const RATES = {
  PLATFORM_COMMISSION: 10.0, // 10%
  VAT_RATE: 15.0, // 15% Saudi VAT
} as const;

// Pagination defaults
export const PAGINATION = {
  DEFAULT_PAGE: 1,
  DEFAULT_LIMIT: 10,
  MAX_LIMIT: 50,
} as const;

// JWT expiration
export const JWT = {
  ACCESS_TOKEN_EXPIRATION: '15m',
  REFRESH_TOKEN_EXPIRATION: '7d',
} as const;
