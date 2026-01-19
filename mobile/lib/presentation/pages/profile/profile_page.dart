import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../../core/config/app_theme.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('حسابي')),
        body: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is AuthAuthenticated) {
              return _buildProfile(context, state.user);
            }
            return _buildGuestView(context);
          },
        ),
      ),
    );
  }

  Widget _buildGuestView(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_outline, size: 80, color: AppColors.textSecondary),
          const SizedBox(height: 16),
          Text('لم تقم بتسجيل الدخول', style: TextStyle(color: AppColors.textSecondary, fontSize: 18)),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.go('/login'),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Text('تسجيل الدخول'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfile(BuildContext context, Map<String, dynamic> user) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Profile Header
          CircleAvatar(
            radius: 50,
            backgroundColor: AppColors.primary,
            child: Text(
              (user['profile']?['fullNameAr']?[0] ?? user['email'][0]).toUpperCase(),
              style: const TextStyle(fontSize: 32, color: Colors.white),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            user['profile']?['fullNameAr'] ?? user['email'],
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(user['email'], style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              user['role'] == 'investor' ? 'مستثمر' : 'مستأجر',
              style: const TextStyle(color: AppColors.primary),
            ),
          ),
          const SizedBox(height: 32),

          // Menu Items
          _MenuItem(icon: Icons.person_outline, title: 'تعديل الملف الشخصي', onTap: () {}),
          _MenuItem(icon: Icons.bookmark_outline, title: 'حجوزاتي', onTap: () => context.go('/bookings')),
          if (user['role'] == 'investor')
            _MenuItem(
              icon: Icons.dashboard,
              title: 'لوحة تحكم المستثمر',
              onTap: () => context.push('/investor'),
              color: AppColors.primary,
            ),
          _MenuItem(icon: Icons.notifications_outlined, title: 'الإشعارات', onTap: () {}),
          _MenuItem(icon: Icons.language, title: 'اللغة', onTap: () {}),
          _MenuItem(icon: Icons.help_outline, title: 'المساعدة والدعم', onTap: () {}),
          const Divider(height: 32),
          _MenuItem(
            icon: Icons.logout,
            title: 'تسجيل الخروج',
            color: AppColors.error,
            onTap: () {
              context.read<AuthBloc>().add(AuthLogoutRequested());
              context.go('/login');
            },
          ),
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? color;

  const _MenuItem({required this.icon, required this.title, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: Icon(icon, color: color ?? AppColors.textSecondary),
        title: Text(title, style: TextStyle(color: color)),
        trailing: Icon(Icons.arrow_forward_ios, size: 16, color: color ?? AppColors.textSecondary),
        onTap: onTap,
      ),
    );
  }
}
