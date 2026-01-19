import 'package:flutter/material.dart';
import '../../../core/config/app_theme.dart';

class ListingDetailsPage extends StatelessWidget {
  final String listingId;
  const ListingDetailsPage({super.key, required this.listingId});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 250,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  color: AppColors.info,
                  child: Icon(Icons.storefront, size: 80, color: Colors.white.withOpacity(0.3)),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'موقع F-101',
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.success.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text('متاح', style: TextStyle(color: AppColors.success)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'منطقة المطاعم - بوليفارد وورلد',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),

                    // Price
                    Row(
                      children: [
                        const Text('السعر', style: TextStyle(fontWeight: FontWeight.w600)),
                        const Spacer(),
                        const Text(
                          '50,000',
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary),
                        ),
                        const Text(' ريال/شهر', style: TextStyle(color: AppColors.textSecondary)),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Details
                    const Text('التفاصيل', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    _DetailRow(icon: Icons.square_foot, label: 'المساحة', value: '25 متر مربع'),
                    _DetailRow(icon: Icons.numbers, label: 'رقم الموقع', value: 'F-101'),
                    _DetailRow(icon: Icons.access_time, label: 'ساعات العمل', value: '9 ص - 11 م'),
                    const SizedBox(height: 24),

                    // Amenities
                    const Text('المرافق', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _AmenityChip(icon: Icons.wifi, label: 'واي فاي'),
                        _AmenityChip(icon: Icons.power, label: 'كهرباء'),
                        _AmenityChip(icon: Icons.water_drop, label: 'مياه'),
                        _AmenityChip(icon: Icons.ac_unit, label: 'تكييف'),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Description
                    const Text('الوصف', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(
                      'موقع مميز في منطقة المطاعم بمساحة 25 متر مربع، مجهز بكافة المرافق الأساسية.',
                      style: TextStyle(color: AppColors.textSecondary, height: 1.5),
                    ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('السعر الإجمالي', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    const Text('50,000 ريال', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {},
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: Text('طلب حجز'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _DetailRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: AppColors.textSecondary)),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _AmenityChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _AmenityChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(color: AppColors.primary, fontSize: 12)),
        ],
      ),
    );
  }
}
