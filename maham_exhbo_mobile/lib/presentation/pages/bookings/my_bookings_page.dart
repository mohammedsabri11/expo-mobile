import 'package:flutter/material.dart';
import '../../../core/config/app_theme.dart';

class MyBookingsPage extends StatelessWidget {
  const MyBookingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bookings = [
      {'id': '1', 'listing': 'F-101', 'event': 'بوليفارد وورلد', 'status': 'pending', 'price': 50000},
      {'id': '2', 'listing': 'R-201', 'event': 'بوليفارد سيتي', 'status': 'approved', 'price': 60000},
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('حجوزاتي')),
        body: bookings.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bookmark_outline, size: 80, color: AppColors.textSecondary),
                    const SizedBox(height: 16),
                    Text('لا توجد حجوزات', style: TextStyle(color: AppColors.textSecondary, fontSize: 18)),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: bookings.length,
                itemBuilder: (context, index) {
                  final booking = bookings[index];
                  final statusColors = {
                    'pending': AppColors.warning,
                    'approved': AppColors.info,
                    'paid': AppColors.success,
                    'rejected': AppColors.error,
                  };
                  final statusLabels = {
                    'pending': 'قيد المراجعة',
                    'approved': 'تمت الموافقة',
                    'paid': 'مدفوع',
                    'rejected': 'مرفوض',
                  };

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'موقع ${booking['listing']}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: statusColors[booking['status']]!.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  statusLabels[booking['status']]!,
                                  style: TextStyle(color: statusColors[booking['status']], fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            booking['event'] as String,
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${booking['price']} ريال',
                                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                              ),
                              if (booking['status'] == 'approved')
                                ElevatedButton(
                                  onPressed: () {},
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                  ),
                                  child: const Text('الدفع'),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
