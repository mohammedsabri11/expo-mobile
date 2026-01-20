const { User, UserProfile, KybDocument } = require('../models');
const ApiError = require('../utils/ApiError');

class UserService {
  async getById(userId) {
    const user = await User.findByPk(userId, {
      include: [
        { model: UserProfile, as: 'profile' },
        { model: KybDocument, as: 'kybDocuments' },
      ],
    });

    if (!user) {
      throw new ApiError(404, 'المستخدم غير موجود');
    }

    return user;
  }

  async updateProfile(userId, data) {
    const user = await User.findByPk(userId, {
      include: [{ model: UserProfile, as: 'profile' }],
    });

    if (!user) {
      throw new ApiError(404, 'المستخدم غير موجود');
    }

    // Update user fields
    if (data.phone) user.phone = data.phone;
    await user.save();

    // Update profile
    if (user.profile) {
      if (data.fullNameAr) user.profile.fullNameAr = data.fullNameAr;
      if (data.fullNameEn) user.profile.fullNameEn = data.fullNameEn;
      if (data.avatarUrl) user.profile.avatarUrl = data.avatarUrl;
      if (data.nationalId) user.profile.nationalId = data.nationalId;
      if (data.companyNameAr) user.profile.companyNameAr = data.companyNameAr;
      if (data.companyNameEn) user.profile.companyNameEn = data.companyNameEn;
      if (data.commercialRegNumber) user.profile.commercialRegNumber = data.commercialRegNumber;
      await user.profile.save();
    }

    return user;
  }

  async uploadKybDocument(userId, documentType, documentUrl) {
    const user = await User.findByPk(userId);
    if (!user) {
      throw new ApiError(404, 'المستخدم غير موجود');
    }

    const document = await KybDocument.create({
      userId,
      documentType,
      documentUrl,
    });

    return document;
  }

  async getAll(query) {
    const { page = 1, limit = 10, role } = query;
    const where = {};

    if (role) where.role = role;

    const { rows: items, count: total } = await User.findAndCountAll({
      where,
      include: [{ model: UserProfile, as: 'profile' }],
      limit,
      offset: (page - 1) * limit,
      order: [['created_at', 'DESC']],
    });

    return {
      items,
      total,
      page: Number(page),
      limit: Number(limit),
      totalPages: Math.ceil(total / limit),
    };
  }

  async updateUserStatus(userId, isActive) {
    const user = await User.findByPk(userId);
    if (!user) {
      throw new ApiError(404, 'المستخدم غير موجود');
    }

    user.isActive = isActive;
    await user.save();

    return user;
  }

  async reviewKybDocument(documentId, status, reviewNotes, reviewedBy) {
    const document = await KybDocument.findByPk(documentId);
    if (!document) {
      throw new ApiError(404, 'الوثيقة غير موجودة');
    }

    document.status = status;
    document.reviewNotes = reviewNotes;
    document.reviewedBy = reviewedBy;
    document.reviewedAt = new Date();
    await document.save();

    return document;
  }
}

module.exports = new UserService();
