import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/app_theme.dart';

class EventDetailsPage extends StatelessWidget {
  final String eventId;
  const EventDetailsPage({super.key, required this.eventId});

  @override
  Widget build(BuildContext context) {
    // Sample zones data
    final zones = [
      {'id': 'z1', 'name': 'منطقة المطاعم', 'type': 'food_court', 'color': AppColors.warning, 'count': 15},
      {'id': 'z2', 'name': 'المنطقة التجارية', 'type': 'retail', 'color': AppColors.info, 'count': 20},
      {'id': 'z3', 'name': 'المنطقة الترفيهية', 'type': 'entertainment', 'color': AppColors.secondary, 'count': 10},
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: const Text('بوليفارد وورلد'),
                background: Container(
                  color: AppColors.primary,
                  child: Icon(Icons.event, size: 80, color: Colors.white.withOpacity(0.3)),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'عن الفعالية',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'وجهة ترفيهية عالمية تضم مناطق ثقافية متنوعة من حول العالم',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _InfoChip(icon: Icons.calendar_today, label: '15 أكتوبر - 31 مارس'),
                        const SizedBox(width: 8),
                        _InfoChip(icon: Icons.location_on, label: 'الرياض'),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'المناطق',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final zone = zones[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: (zone['color'] as Color).withOpacity(0.2),
                        child: Icon(Icons.place, color: zone['color'] as Color),
                      ),
                      title: Text(zone['name'] as String),
                      subtitle: Text('${zone['count']} موقع متاح'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        // Navigate to zone listings
                      },
                    ),
                  );
                },
                childCount: zones.length,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 80)),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {},
          icon: const Icon(Icons.map),
          label: const Text('عرض الخريطة'),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.border.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
