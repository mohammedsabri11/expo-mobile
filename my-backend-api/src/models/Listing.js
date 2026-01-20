const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const ListingStatus = {
  AVAILABLE: 'available',
  BOOKED: 'booked',
  UNAVAILABLE: 'unavailable',
  PENDING_APPROVAL: 'pending_approval',
};

const Listing = sequelize.define('Listing', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true,
  },
  investorId: {
    type: DataTypes.UUID,
    allowNull: false,
    field: 'investor_id',
    references: {
      model: 'users',
      key: 'id',
    },
  },
  zoneId: {
    type: DataTypes.UUID,
    allowNull: false,
    field: 'zone_id',
    references: {
      model: 'zones',
      key: 'id',
    },
  },
  unitNumber: {
    type: DataTypes.STRING,
    allowNull: false,
    field: 'unit_number',
  },
  areaSqm: {
    type: DataTypes.DECIMAL(10, 2),
    allowNull: true,
    field: 'area_sqm',
  },
  basePrice: {
    type: DataTypes.DECIMAL(12, 2),
    allowNull: false,
    field: 'base_price',
  },
  currency: {
    type: DataTypes.STRING,
    defaultValue: 'SAR',
  },
  descriptionAr: {
    type: DataTypes.TEXT,
    allowNull: true,
    field: 'description_ar',
  },
  descriptionEn: {
    type: DataTypes.TEXT,
    allowNull: true,
    field: 'description_en',
  },
  amenities: {
    type: DataTypes.JSONB,
    defaultValue: [],
  },
  restrictions: {
    type: DataTypes.JSONB,
    defaultValue: [],
  },
  operatingHours: {
    type: DataTypes.JSONB,
    allowNull: true,
    field: 'operating_hours',
  },
  status: {
    type: DataTypes.ENUM(Object.values(ListingStatus)),
    defaultValue: ListingStatus.PENDING_APPROVAL,
  },
  positionOnMap: {
    type: DataTypes.JSONB,
    allowNull: true,
    field: 'position_on_map',
  },
}, {
  tableName: 'listings',
  timestamps: true,
  createdAt: 'created_at',
  updatedAt: 'updated_at',
});

module.exports = { Listing, ListingStatus };
