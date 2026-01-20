const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const EventStatus = {
  DRAFT: 'draft',
  ACTIVE: 'active',
  COMPLETED: 'completed',
  CANCELLED: 'cancelled',
};

const Event = sequelize.define('Event', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true,
  },
  nameAr: {
    type: DataTypes.STRING,
    allowNull: false,
    field: 'name_ar',
  },
  nameEn: {
    type: DataTypes.STRING,
    allowNull: false,
    field: 'name_en',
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
  locationAddressAr: {
    type: DataTypes.TEXT,
    allowNull: true,
    field: 'location_address_ar',
  },
  locationAddressEn: {
    type: DataTypes.TEXT,
    allowNull: true,
    field: 'location_address_en',
  },
  coverImageUrl: {
    type: DataTypes.TEXT,
    allowNull: true,
    field: 'cover_image_url',
  },
  status: {
    type: DataTypes.ENUM(Object.values(EventStatus)),
    defaultValue: EventStatus.DRAFT,
  },
  createdBy: {
    type: DataTypes.UUID,
    allowNull: true,
    field: 'created_by',
  },
}, {
  tableName: 'events',
  timestamps: true,
  createdAt: 'created_at',
  updatedAt: 'updated_at',
});

module.exports = { Event, EventStatus };
