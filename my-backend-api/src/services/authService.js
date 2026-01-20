const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const { v4: uuidv4 } = require('uuid');
const { User, UserProfile, RefreshToken, UserRole } = require('../models');
const config = require('../config');
const ApiError = require('../utils/ApiError');

class AuthService {
  async register(data) {
    const { email, password, phone, role, fullNameAr, fullNameEn } = data;

    // Check if user exists
    const existingUser = await User.findOne({ where: { email: email.toLowerCase() } });
    if (existingUser) {
      throw new ApiError(409, 'البريد الإلكتروني مسجل مسبقاً');
    }

    // Hash password
    const passwordHash = await bcrypt.hash(password, 10);

    // Create user
    const user = await User.create({
      email: email.toLowerCase(),
      passwordHash,
      phone,
      role: role || UserRole.TENANT,
      isActive: true,
      isVerified: false,
    });

    // Create profile
    const profile = await UserProfile.create({
      userId: user.id,
      fullNameAr,
      fullNameEn,
    });

    return this.generateAuthResponse(user, profile);
  }

  async login(email, password) {
    const user = await User.findOne({
      where: { email: email.toLowerCase() },
      include: [{ model: UserProfile, as: 'profile' }],
    });

    if (!user) {
      throw new ApiError(401, 'بيانات الدخول غير صحيحة');
    }

    if (!user.isActive) {
      throw new ApiError(401, 'الحساب معطل');
    }

    const isPasswordValid = await bcrypt.compare(password, user.passwordHash);
    if (!isPasswordValid) {
      throw new ApiError(401, 'بيانات الدخول غير صحيحة');
    }

    return this.generateAuthResponse(user, user.profile);
  }

  async refreshTokens(refreshToken) {
    const storedToken = await RefreshToken.findOne({
      where: { token: refreshToken },
      include: [{ model: User, as: 'user', include: [{ model: UserProfile, as: 'profile' }] }],
    });

    if (!storedToken) {
      throw new ApiError(401, 'رمز التحديث غير صالح');
    }

    if (storedToken.expiresAt < new Date()) {
      await storedToken.destroy();
      throw new ApiError(401, 'رمز التحديث منتهي الصلاحية');
    }

    await storedToken.destroy();
    return this.generateAuthResponse(storedToken.user, storedToken.user.profile);
  }

  async validateToken(token) {
    try {
      const payload = jwt.verify(token, config.jwt.secret);
      const user = await User.findOne({
        where: { id: payload.sub },
        include: [{ model: UserProfile, as: 'profile' }],
      });

      if (!user || !user.isActive) {
        return null;
      }

      return user;
    } catch {
      return null;
    }
  }

  async logout(userId, refreshToken = null) {
    if (refreshToken) {
      await RefreshToken.destroy({ where: { userId, token: refreshToken } });
    } else {
      await RefreshToken.destroy({ where: { userId } });
    }
  }

  async generateAuthResponse(user, profile) {
    const payload = {
      sub: user.id,
      email: user.email,
      role: user.role,
    };

    const accessToken = jwt.sign(payload, config.jwt.secret, { expiresIn: config.jwt.expiresIn });
    const refreshToken = uuidv4();

    // Store refresh token
    const expiresAt = new Date();
    expiresAt.setDate(expiresAt.getDate() + 7);

    await RefreshToken.create({
      userId: user.id,
      token: refreshToken,
      expiresAt,
    });

    return {
      accessToken,
      refreshToken,
      expiresIn: 900,
      user: {
        id: user.id,
        email: user.email,
        role: user.role,
        profile: profile ? {
          fullNameAr: profile.fullNameAr,
          fullNameEn: profile.fullNameEn,
          avatarUrl: profile.avatarUrl,
        } : null,
      },
    };
  }
}

module.exports = new AuthService();
