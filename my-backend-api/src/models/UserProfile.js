const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const UserProfile = sequelize.define('UserProfile', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true,
  },
  userId: {
    type: DataTypes.UUID,
    allowNull: false,
    unique: true,
    field: 'user_id',
    references: {
      model: 'users',
      key: 'id',
    },
  },
  fullNameAr: {
    type: DataTypes.STRING,
    allowNull: true,
    field: 'full_name_ar',
  },
  fullNameEn: {
    type: DataTypes.STRING,
    allowNull: true,
    field: 'full_name_en',
  },
  avatarUrl: {
    type: DataTypes.TEXT,
    allowNull: true,
    field: 'avatar_url',
  },
  nationalId: {
    type: DataTypes.STRING,
    allowNull: true,
    field: 'national_id',
  },
  companyNameAr: {
    type: DataTypes.STRING,
    allowNull: true,
    field: 'company_name_ar',
  },
  companyNameEn: {
    type: DataTypes.STRING,
    allowNull: true,
    field: 'company_name_en',
  },
  commercialRegNumber: {
    type: DataTypes.STRING,
    allowNull: true,
    field: 'commercial_reg_number',
  },
}, {
  tableName: 'user_profiles',
  timestamps: true,
  createdAt: 'created_at',
  updatedAt: 'updated_at',
});

module.exports = { UserProfile };
