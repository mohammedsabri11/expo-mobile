const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const EventMap = sequelize.define('EventMap', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true,
  },
  eventId: {
    type: DataTypes.UUID,
    allowNull: false,
    field: 'event_id',
    references: {
      model: 'events',
      key: 'id',
    },
  },
  nameAr: {
    type: DataTypes.STRING,
    allowNull: true,
    field: 'name_ar',
  },
  nameEn: {
    type: DataTypes.STRING,
    allowNull: true,
    field: 'name_en',
  },
  imageUrl: {
    type: DataTypes.TEXT,
    allowNull: true,
    field: 'image_url',
  },
  width: {
    type: DataTypes.INTEGER,
    allowNull: true,
  },
  height: {
    type: DataTypes.INTEGER,
    allowNull: true,
  },
}, {
  tableName: 'event_maps',
  timestamps: true,
  createdAt: 'created_at',
  updatedAt: 'updated_at',
});

module.exports = { EventMap };
