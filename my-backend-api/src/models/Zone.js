const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const Zone = sequelize.define('Zone', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true,
  },
  mapId: {
    type: DataTypes.UUID,
    allowNull: false,
    field: 'map_id',
    references: {
      model: 'event_maps',
      key: 'id',
    },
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
  zoneType: {
    type: DataTypes.STRING,
    allowNull: true,
    field: 'zone_type',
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
  svgPathData: {
    type: DataTypes.TEXT,
    allowNull: true,
    field: 'svg_path_data',
  },
  colorHex: {
    type: DataTypes.STRING,
    defaultValue: '#3B82F6',
    field: 'color_hex',
  },
}, {
  tableName: 'zones',
  timestamps: true,
  createdAt: 'created_at',
  updatedAt: 'updated_at',
});

module.exports = { Zone };
