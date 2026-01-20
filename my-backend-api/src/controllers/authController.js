const { authService } = require('../services');
const AuditService = require('../services/auditService');
const { asyncHandler, successResponse, createdResponse } = require('../utils');

const register = asyncHandler(async (req, res) => {
  const result = await authService.register(req.body);

  // Log user registration
  AuditService.logUserRegister(result.user.id, {
    email: result.user.email,
    role: result.user.role,
  }, req).catch(err => console.error('Audit log error:', err.message));

  createdResponse(res, result, 'تم إنشاء الحساب بنجاح');
});

const login = asyncHandler(async (req, res) => {
  const { email, password } = req.body;
  const result = await authService.login(email, password);

  // Log user login
  AuditService.logUserLogin(result.user.id, req)
    .catch(err => console.error('Audit log error:', err.message));

  successResponse(res, result, 'تم تسجيل الدخول بنجاح');
});

const refreshToken = asyncHandler(async (req, res) => {
  const { refreshToken } = req.body;
  const result = await authService.refreshTokens(refreshToken);
  successResponse(res, result, 'تم تحديث الرموز بنجاح');
});

const logout = asyncHandler(async (req, res) => {
  const { refreshToken } = req.body;

  // Log user logout
  AuditService.logUserLogout(req.user.id, req)
    .catch(err => console.error('Audit log error:', err.message));

  await authService.logout(req.user.id, refreshToken);
  successResponse(res, null, 'تم تسجيل الخروج بنجاح');
});

const me = asyncHandler(async (req, res) => {
  const user = {
    id: req.user.id,
    email: req.user.email,
    role: req.user.role,
    profile: req.user.profile ? {
      fullNameAr: req.user.profile.fullNameAr,
      fullNameEn: req.user.profile.fullNameEn,
      avatarUrl: req.user.profile.avatarUrl,
    } : null,
  };
  successResponse(res, user);
});

module.exports = {
  register,
  login,
  refreshToken,
  logout,
  me,
};
