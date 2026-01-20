const { User, UserRole } = require('./User');
const { UserProfile } = require('./UserProfile');
const { RefreshToken } = require('./RefreshToken');
const { Event, EventStatus } = require('./Event');
const { EventMap } = require('./EventMap');
const { Zone } = require('./Zone');
const { Listing, ListingStatus } = require('./Listing');
const { ListingImage } = require('./ListingImage');
const { Booking, BookingStatus } = require('./Booking');
const { Review } = require('./Review');
const { Payment, PaymentStatus } = require('./Payment');
const { KybDocument, KybStatus } = require('./KybDocument');
const { AuditLog, AuditAction, EntityType } = require('./AuditLog');

// User associations
User.hasOne(UserProfile, { foreignKey: 'userId', as: 'profile' });
UserProfile.belongsTo(User, { foreignKey: 'userId', as: 'user' });

User.hasMany(RefreshToken, { foreignKey: 'userId', as: 'refreshTokens' });
RefreshToken.belongsTo(User, { foreignKey: 'userId', as: 'user' });

User.hasMany(KybDocument, { foreignKey: 'userId', as: 'kybDocuments' });
KybDocument.belongsTo(User, { foreignKey: 'userId', as: 'user' });

User.hasMany(Listing, { foreignKey: 'investorId', as: 'listings' });
Listing.belongsTo(User, { foreignKey: 'investorId', as: 'investor' });

User.hasMany(Booking, { foreignKey: 'tenantId', as: 'bookings' });
Booking.belongsTo(User, { foreignKey: 'tenantId', as: 'tenant' });

// Event associations
Event.hasMany(EventMap, { foreignKey: 'eventId', as: 'maps' });
EventMap.belongsTo(Event, { foreignKey: 'eventId', as: 'event' });

// Zone associations
EventMap.hasMany(Zone, { foreignKey: 'mapId', as: 'zones' });
Zone.belongsTo(EventMap, { foreignKey: 'mapId', as: 'map' });

Zone.hasMany(Listing, { foreignKey: 'zoneId', as: 'listings' });
Listing.belongsTo(Zone, { foreignKey: 'zoneId', as: 'zone' });

// Listing associations
Listing.hasMany(ListingImage, { foreignKey: 'listingId', as: 'images' });
ListingImage.belongsTo(Listing, { foreignKey: 'listingId', as: 'listing' });

Listing.hasMany(Booking, { foreignKey: 'listingId', as: 'bookings' });
Booking.belongsTo(Listing, { foreignKey: 'listingId', as: 'listing' });

// Booking associations
Booking.hasOne(Review, { foreignKey: 'bookingId', as: 'review' });
Review.belongsTo(Booking, { foreignKey: 'bookingId', as: 'booking' });

Booking.hasMany(Payment, { foreignKey: 'bookingId', as: 'payments' });
Payment.belongsTo(Booking, { foreignKey: 'bookingId', as: 'booking' });

// Audit Log associations
User.hasMany(AuditLog, { foreignKey: 'userId', as: 'auditLogs' });
AuditLog.belongsTo(User, { foreignKey: 'userId', as: 'user' });

module.exports = {
  User,
  UserRole,
  UserProfile,
  RefreshToken,
  Event,
  EventStatus,
  EventMap,
  Zone,
  Listing,
  ListingStatus,
  ListingImage,
  Booking,
  BookingStatus,
  Review,
  Payment,
  PaymentStatus,
  KybDocument,
  KybStatus,
  AuditLog,
  AuditAction,
  EntityType,
};
