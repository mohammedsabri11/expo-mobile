const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const KybStatus = {
  PENDING: 'pending',
  APPROVED: 'approved',
  REJECTED: 'rejected',
};

const KybDocument = sequelize.define('KybDocument', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true,
  },
  userId: {
    type: DataTypes.UUID,
    allowNull: false,
    field: 'user_id',
    references: {
      model: 'users',
      key: 'id',
    },
  },
  documentType: {
    type: DataTypes.STRING,
    allowNull: false,
    field: 'document_type',
  },
  documentUrl: {
    type: DataTypes.TEXT,
    allowNull: false,
    field: 'document_url',
  },
  status: {
    type: DataTypes.ENUM(Object.values(KybStatus)),
    defaultValue: KybStatus.PENDING,
  },
  reviewNotes: {
    type: DataTypes.TEXT,
    allowNull: true,
    field: 'review_notes',
  },
  reviewedAt: {
    type: DataTypes.DATE,
    allowNull: true,
    field: 'reviewed_at',
  },
  reviewedBy: {
    type: DataTypes.UUID,
    allowNull: true,
    field: 'reviewed_by',
  },
}, {
  tableName: 'kyb_documents',
  timestamps: true,
  createdAt: 'created_at',
  updatedAt: 'updated_at',
});

module.exports = { KybDocument, KybStatus };
