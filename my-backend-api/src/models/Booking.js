const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const BookingStatus = {
  PENDING: 'pending',
  APPROVED: 'approved',
  REJECTED: 'rejected',
  PAID: 'paid',
  COMPLETED: 'completed',
  CANCELLED: 'cancelled',
};

const Booking = sequelize.define('Booking', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true,
  },
  listingId: {
    type: DataTypes.UUID,
    allowNull: false,
    field: 'listing_id',
    references: {
      model: 'listings',
      key: 'id',
    },
  },
  tenantId: {
    type: DataTypes.UUID,
    allowNull: false,
    field: 'tenant_id',
    references: {
      model: 'users',
      key: 'id',
    },
  },
  startDate: {
    type: DataTypes.DATEONLY,
    allowNull: false,
    field: 'start_date',
  },
  endDate: {
    type: DataTypes.DATEONLY,
    allowNull: false,
    field: 'end_date',
  },
  totalPrice: {
    type: DataTypes.DECIMAL(12, 2),
    allowNull: false,
    field: 'total_price',
  },
  commissionRate: {
    type: DataTypes.DECIMAL(5, 2),
    defaultValue: 10,
    field: 'commission_rate',
  },
  commissionAmount: {
    type: DataTypes.DECIMAL(12, 2),
    allowNull: true,
    field: 'commission_amount',
  },
  vatRate: {
    type: DataTypes.DECIMAL(5, 2),
    defaultValue: 15,
    field: 'vat_rate',
  },
  vatAmount: {
    type: DataTypes.DECIMAL(12, 2),
    allowNull: true,
    field: 'vat_amount',
  },
  status: {
    type: DataTypes.ENUM(Object.values(BookingStatus)),
    defaultValue: BookingStatus.PENDING,
  },
  notes: {
    type: DataTypes.TEXT,
    allowNull: true,
  },
  contractUrl: {
    type: DataTypes.TEXT,
    allowNull: true,
    field: 'contract_url',
  },
  investorResponseAt: {
    type: DataTypes.DATE,
    allowNull: true,
    field: 'investor_response_at',
  },
}, {
  tableName: 'bookings',
  timestamps: true,
  createdAt: 'created_at',
  updatedAt: 'updated_at',
});

module.exports = { Booking, BookingStatus };
