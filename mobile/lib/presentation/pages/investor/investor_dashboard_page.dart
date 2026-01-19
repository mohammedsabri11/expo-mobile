import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../core/config/app_theme.dart';
import '../../../data/mock/mock_data.dart';
import '../../../data/models/models.dart';

class InvestorDashboardPage extends StatelessWidget {
  const InvestorDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final listings = MockData.getListings('zone-1') + MockData.getListings('zone-2');
    final myListings = listings.where((l) => l.investorId == 'investor-1').toList();

    // Calculate stats
    final totalRevenue = myListings.fold<double>(0, (sum, l) => sum + (l.totalRevenue ?? 0));
    final totalBookings = myListings.fold<int>(0, (sum, l) => sum + (l.bookingsCount ?? 0));
    final avgOccupancy = myListings.isEmpty
        ? 0.0
        : myListings.fold<double>(0, (sum, l) => sum + (l.occupancyRate ?? 0)) / myListings.length;
    final avgRating = myListings.isEmpty
        ? 0.0
        : myListings.fold<double>(0, (sum, l) => sum + (l.rating ?? 0)) / myListings.length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('لوحة تحكم المستثمر'),
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () {},
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.primary.withOpacity(0.7)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 25,
                          backgroundColor: Colors.white.withOpacity(0.2),
                          child: const Icon(Icons.person, color: Colors.white, size: 30),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'مرحباً، أحمد محمد',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'مستثمر معتمد',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _QuickStatChip(
                          icon: Icons.store,
                          label: '${myListings.length} موقع',
                        ),
                        const SizedBox(width: 12),
                        _QuickStatChip(
                          icon: Icons.star,
                          label: avgRating.toStringAsFixed(1),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Stats Grid
              const Text(
                'نظرة عامة',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.4,
                children: [
                  _StatCard(
                    icon: Icons.account_balance_wallet,
                    title: NumberFormat('#,###', 'ar').format(totalRevenue),
                    subtitle: 'إجمالي الإيرادات',
                    color: AppColors.success,
                    suffix: 'ر.س',
                  ),
                  _StatCard(
                    icon: Icons.shopping_bag,
                    title: totalBookings.toString(),
                    subtitle: 'إجمالي الحجوزات',
                    color: AppColors.info,
                  ),
                  _StatCard(
                    icon: Icons.pie_chart,
                    title: '${(avgOccupancy * 100).toStringAsFixed(0)}%',
                    subtitle: 'معدل الإشغال',
                    color: AppColors.warning,
                  ),
                  _StatCard(
                    icon: Icons.visibility,
                    title: NumberFormat.compact().format(
                      myListings.fold<int>(0, (sum, l) => sum + (l.viewsCount ?? 0)),
                    ),
                    subtitle: 'المشاهدات',
                    color: AppColors.secondary,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Quick Actions
              const Text(
                'إجراءات سريعة',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _ActionCard(
                      icon: Icons.store,
                      title: 'مواقعي',
                      subtitle: 'إدارة المواقع',
                      color: AppColors.primary,
                      onTap: () => context.push('/investor/listings'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ActionCard(
                      icon: Icons.payments,
                      title: 'الإيرادات',
                      subtitle: 'تفاصيل الأرباح',
                      color: AppColors.success,
                      onTap: () => context.push('/investor/earnings'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _ActionCard(
                      icon: Icons.star,
                      title: 'إبراز موقع',
                      subtitle: 'ترقية مميزة',
                      color: AppColors.warning,
                      onTap: () => _showFeatureDialog(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ActionCard(
                      icon: Icons.bar_chart,
                      title: 'التقارير',
                      subtitle: 'إحصائيات مفصلة',
                      color: AppColors.info,
                      onTap: () {},
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Recent Listings
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'مواقعي الأخيرة',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: () => context.push('/investor/listings'),
                    child: const Text('عرض الكل'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...myListings.take(3).map((listing) => _ListingTile(listing: listing)),
            ],
          ),
        ),
      ),
    );
  }

  void _showFeatureDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.star, color: AppColors.warning, size: 28),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'إبراز موقعك',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'اجعل موقعك يظهر في المقدمة',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _FeaturePlanCard(
                title: 'أسبوع واحد',
                price: '500',
                features: ['ظهور في المواقع المميزة', 'شارة مميز ذهبية'],
                isPopular: false,
              ),
              const SizedBox(height: 12),
              _FeaturePlanCard(
                title: 'شهر كامل',
                price: '1,500',
                features: ['ظهور في المواقع المميزة', 'شارة مميز ذهبية', 'أولوية في نتائج البحث', 'تقرير أداء أسبوعي'],
                isPopular: true,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickStatChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _QuickStatChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final String? suffix;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    if (suffix != null)
                      Text(
                        ' $suffix',
                        style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                  ],
                ),
                Text(
                  subtitle,
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(
                      subtitle,
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

class _ListingTile extends StatelessWidget {
  final ListingModel listing;

  const _ListingTile({required this.listing});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            image: listing.images != null && listing.images!.isNotEmpty
                ? DecorationImage(
                    image: NetworkImage(listing.images!.first),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: listing.images == null || listing.images!.isEmpty
              ? const Icon(Icons.store, color: AppColors.primary)
              : null,
        ),
        title: Text(listing.displayName, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Row(
          children: [
            Icon(Icons.visibility, size: 12, color: AppColors.textSecondary),
            const SizedBox(width: 4),
            Text('${listing.viewsCount ?? 0}', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            const SizedBox(width: 12),
            Icon(Icons.shopping_bag, size: 12, color: AppColors.textSecondary),
            const SizedBox(width: 4),
            Text('${listing.bookingsCount ?? 0}', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
        trailing: listing.isFeatured
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.star, color: AppColors.warning, size: 12),
                    SizedBox(width: 2),
                    Text('مميز', style: TextStyle(color: AppColors.warning, fontSize: 10)),
                  ],
                ),
              )
            : null,
      ),
    );
  }
}

class _FeaturePlanCard extends StatelessWidget {
  final String title;
  final String price;
  final List<String> features;
  final bool isPopular;

  const _FeaturePlanCard({
    required this.title,
    required this.price,
    required this.features,
    required this.isPopular,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(
          color: isPopular ? AppColors.warning : AppColors.border,
          width: isPopular ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              if (isPopular)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.warning,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'الأفضل',
                    style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                price,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: isPopular ? AppColors.warning : AppColors.primary,
                ),
              ),
              const Text(' ر.س', style: TextStyle(color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 12),
          ...features.map((f) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                Icon(Icons.check_circle, size: 14, color: isPopular ? AppColors.warning : AppColors.success),
                const SizedBox(width: 8),
                Text(f, style: const TextStyle(fontSize: 12)),
              ],
            ),
          )),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isPopular ? AppColors.warning : null,
              ),
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('سيتم توجيهك لصفحة الدفع')),
                );
              },
              child: const Text('اختيار'),
            ),
          ),
        ],
      ),
    );
  }
}
