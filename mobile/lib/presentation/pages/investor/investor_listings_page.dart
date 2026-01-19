import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../core/config/app_theme.dart';
import '../../../data/mock/mock_data.dart';
import '../../../data/models/models.dart';

class InvestorListingsPage extends StatefulWidget {
  const InvestorListingsPage({super.key});

  @override
  State<InvestorListingsPage> createState() => _InvestorListingsPageState();
}

class _InvestorListingsPageState extends State<InvestorListingsPage> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final allListings = MockData.getListings('zone-1') + MockData.getListings('zone-2');
    var myListings = allListings.where((l) => l.investorId == 'investor-1').toList();

    // Apply filter
    if (_filter == 'featured') {
      myListings = myListings.where((l) => l.isFeatured).toList();
    } else if (_filter == 'available') {
      myListings = myListings.where((l) => l.status == 'available').toList();
    } else if (_filter == 'occupied') {
      myListings = myListings.where((l) => l.status != 'available').toList();
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('مواقعي'),
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('سيتم فتح صفحة إضافة موقع جديد')),
                );
              },
            ),
          ],
        ),
        body: Column(
          children: [
            // Filter Chips
            Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _FilterChip(
                    label: 'الكل',
                    isSelected: _filter == 'all',
                    onTap: () => setState(() => _filter = 'all'),
                  ),
                  _FilterChip(
                    label: 'المميزة',
                    isSelected: _filter == 'featured',
                    onTap: () => setState(() => _filter = 'featured'),
                    icon: Icons.star,
                  ),
                  _FilterChip(
                    label: 'متاحة',
                    isSelected: _filter == 'available',
                    onTap: () => setState(() => _filter = 'available'),
                  ),
                  _FilterChip(
                    label: 'مشغولة',
                    isSelected: _filter == 'occupied',
                    onTap: () => setState(() => _filter = 'occupied'),
                  ),
                ],
              ),
            ),
            // Listings
            Expanded(
              child: myListings.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.store_outlined, size: 64, color: AppColors.textSecondary.withOpacity(0.5)),
                          const SizedBox(height: 16),
                          Text('لا توجد مواقع', style: TextStyle(color: AppColors.textSecondary)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: myListings.length,
                      itemBuilder: (context, index) {
                        return _ListingCard(listing: myListings[index]);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData? icon;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: FilterChip(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: isSelected ? Colors.white : AppColors.warning),
              const SizedBox(width: 4),
            ],
            Text(label),
          ],
        ),
        selected: isSelected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.primary,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  final ListingModel listing;

  const _ListingCard({required this.listing});

  Color get _statusColor {
    switch (listing.status) {
      case 'available':
        return AppColors.success;
      case 'reserved':
        return AppColors.warning;
      case 'occupied':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  String get _statusLabel {
    switch (listing.status) {
      case 'available':
        return 'متاح';
      case 'reserved':
        return 'محجوز';
      case 'occupied':
        return 'مشغول';
      default:
        return listing.status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final priceFormatted = NumberFormat('#,###', 'ar').format(listing.basePrice);
    final revenueFormatted = NumberFormat('#,###', 'ar').format(listing.totalRevenue ?? 0);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Image & Status
          Stack(
            children: [
              Container(
                height: 120,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  image: listing.images != null && listing.images!.isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(listing.images!.first),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: listing.images == null || listing.images!.isEmpty
                    ? const Center(child: Icon(Icons.store, size: 48, color: AppColors.primary))
                    : null,
              ),
              // Status Badge
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _statusLabel,
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              // Featured Badge
              if (listing.isFeatured)
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.warning,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.star, color: Colors.white, size: 12),
                        SizedBox(width: 2),
                        Text('مميز', style: TextStyle(color: Colors.white, fontSize: 10)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        listing.displayName,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '$priceFormatted ر.س/شهر',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${listing.zoneName ?? ''} - ${listing.eventName ?? ''}',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
                const SizedBox(height: 12),
                // Stats Row
                Row(
                  children: [
                    _StatItem(
                      icon: Icons.visibility,
                      value: '${listing.viewsCount ?? 0}',
                      label: 'مشاهدة',
                    ),
                    _StatItem(
                      icon: Icons.shopping_bag,
                      value: '${listing.bookingsCount ?? 0}',
                      label: 'حجز',
                    ),
                    _StatItem(
                      icon: Icons.star,
                      value: listing.rating?.toStringAsFixed(1) ?? '0',
                      label: 'تقييم',
                    ),
                    _StatItem(
                      icon: Icons.account_balance_wallet,
                      value: revenueFormatted,
                      label: 'إيرادات',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Actions
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.edit, size: 16),
                        label: const Text('تعديل'),
                        onPressed: () {},
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.bar_chart, size: 16),
                        label: const Text('إحصائيات'),
                        onPressed: () {},
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (!listing.isFeatured)
                      ElevatedButton.icon(
                        icon: const Icon(Icons.star, size: 16),
                        label: const Text('إبراز'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.warning,
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('سيتم فتح خيارات الإبراز')),
                          );
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            ],
          ),
          Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: 10)),
        ],
      ),
    );
  }
}
