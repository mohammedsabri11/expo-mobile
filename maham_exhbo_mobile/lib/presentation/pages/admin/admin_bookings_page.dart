import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/app_theme.dart';

class AdminBookingsPage extends StatefulWidget {
  const AdminBookingsPage({super.key});

  @override
  State<AdminBookingsPage> createState() => _AdminBookingsPageState();
}

class _AdminBookingsPageState extends State<AdminBookingsPage> {
  String _selectedStatus = 'all';

  final List<Map<String, dynamic>> _bookings = [
    {
      'id': 'BK001',
      'tenant': 'فهد سلطان الدوسري',
      'tenantEmail': 'tenant1@maham.sa',
      'listing': 'موقع A01',
      'event': 'موسم الرياض 2024',
      'investor': 'محمد أحمد العلي',
      'startDate': '2024-11-01',
      'endDate': '2024-11-15',
      'price': 7500,
      'status': 'confirmed',
      'paymentStatus': 'paid',
      'createdAt': '2024-10-20',
    },
    {
      'id': 'BK002',
      'tenant': 'سارة محمد الغامدي',
      'tenantEmail': 'tenant2@maham.sa',
      'listing': 'موقع B02',
      'event': 'موسم الرياض 2024',
      'investor': 'عبدالله سعد المالكي',
      'startDate': '2024-11-05',
      'endDate': '2024-11-20',
      'price': 9000,
      'status': 'pending',
      'paymentStatus': 'pending',
      'createdAt': '2024-10-22',
    },
    {
      'id': 'BK003',
      'tenant': 'نورة عبدالرحمن الشهري',
      'tenantEmail': 'tenant3@maham.sa',
      'listing': 'موقع C01',
      'event': 'معرض جدة للكتاب',
      'investor': 'خالد عمر الحربي',
      'startDate': '2024-12-01',
      'endDate': '2024-12-10',
      'price': 5000,
      'status': 'cancelled',
      'paymentStatus': 'refunded',
      'createdAt': '2024-10-18',
    },
  ];

  List<Map<String, dynamic>> get _filteredBookings {
    if (_selectedStatus == 'all') return _bookings;
    return _bookings.where((b) => b['status'] == _selectedStatus).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('إدارة الحجوزات'),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/admin'),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.download),
              onPressed: () {},
              tooltip: 'تصدير',
            ),
          ],
        ),
        body: Column(
          children: [
            // Stats Cards
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  _buildStatCard(
                    'إجمالي الحجوزات',
                    '${_bookings.length}',
                    Icons.bookmark,
                    Colors.blue,
                  ),
                  const SizedBox(width: 12),
                  _buildStatCard(
                    'الإيرادات',
                    '${_bookings.fold<int>(0, (sum, b) => sum + (b['price'] as int))} ر.س',
                    Icons.attach_money,
                    Colors.green,
                  ),
                ],
              ),
            ),

            // Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _buildFilterChip('all', 'الكل', null),
                  const SizedBox(width: 8),
                  _buildFilterChip('pending', 'قيد الانتظار', Colors.orange),
                  const SizedBox(width: 8),
                  _buildFilterChip('confirmed', 'مؤكدة', Colors.green),
                  const SizedBox(width: 8),
                  _buildFilterChip('cancelled', 'ملغاة', Colors.red),
                  const SizedBox(width: 8),
                  _buildFilterChip('completed', 'مكتملة', Colors.blue),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Bookings List
            Expanded(
              child: _filteredBookings.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _filteredBookings.length,
                      itemBuilder: (context, index) {
                        return _buildBookingCard(_filteredBookings[index]);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String value, String label, Color? color) {
    final isSelected = _selectedStatus == value;
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (color != null) ...[
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(label),
        ],
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() => _selectedStatus = value);
      },
      selectedColor: (color ?? AppColors.primary).withValues(alpha: 0.2),
      checkmarkColor: color ?? AppColors.primary,
    );
  }

  Widget _buildBookingCard(Map<String, dynamic> booking) {
    final statusColor = _getStatusColor(booking['status']);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showBookingDetails(booking),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '#${booking['id']}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getStatusText(booking['status']),
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Tenant Info
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    child: Text(
                      booking['tenant'].substring(0, 1),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          booking['tenant'],
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          booking['tenantEmail'],
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${booking['price']} ر.س',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: AppColors.success,
                        ),
                      ),
                      _buildPaymentBadge(booking['paymentStatus']),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 12),

              // Details
              _buildDetailRow(Icons.store, booking['listing']),
              const SizedBox(height: 8),
              _buildDetailRow(Icons.event, booking['event']),
              const SizedBox(height: 8),
              _buildDetailRow(
                Icons.calendar_today,
                '${booking['startDate']} - ${booking['endDate']}',
              ),
              const SizedBox(height: 12),

              // Actions
              if (booking['status'] == 'pending')
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _handleAction(booking, 'reject'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: BorderSide(color: AppColors.error),
                        ),
                        child: const Text('رفض'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _handleAction(booking, 'approve'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.success,
                        ),
                        child: const Text('قبول'),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentBadge(String status) {
    Color color;
    String text;
    switch (status) {
      case 'paid':
        color = Colors.green;
        text = 'مدفوع';
        break;
      case 'pending':
        color = Colors.orange;
        text = 'بانتظار الدفع';
        break;
      case 'refunded':
        color = Colors.blue;
        text = 'مسترد';
        break;
      default:
        color = Colors.grey;
        text = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'confirmed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      case 'completed':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'confirmed':
        return 'مؤكد';
      case 'pending':
        return 'قيد الانتظار';
      case 'cancelled':
        return 'ملغى';
      case 'completed':
        return 'مكتمل';
      default:
        return status;
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.bookmark_border, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'لا توجد حجوزات',
            style: TextStyle(fontSize: 18, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  void _showBookingDetails(Map<String, dynamic> booking) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) => SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'تفاصيل الحجز #${booking['id']}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),

                // Booking details sections...
                _buildSection('معلومات المستأجر', [
                  _buildInfoRow('الاسم', booking['tenant']),
                  _buildInfoRow('البريد', booking['tenantEmail']),
                ]),

                _buildSection('معلومات الحجز', [
                  _buildInfoRow('الموقع', booking['listing']),
                  _buildInfoRow('الفعالية', booking['event']),
                  _buildInfoRow('المستثمر', booking['investor']),
                  _buildInfoRow('الفترة', '${booking['startDate']} - ${booking['endDate']}'),
                ]),

                _buildSection('معلومات الدفع', [
                  _buildInfoRow('المبلغ', '${booking['price']} ر.س'),
                  _buildInfoRow('حالة الدفع', booking['paymentStatus']),
                ]),

                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.history),
                        label: const Text('سجل النشاط'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.receipt),
                        label: const Text('الفاتورة'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(children: children),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label, style: TextStyle(color: AppColors.textSecondary)),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  void _handleAction(Map<String, dynamic> booking, String action) {
    final isApprove = action == 'approve';
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text(isApprove ? 'تأكيد الحجز' : 'رفض الحجز'),
          content: Text(
            isApprove
                ? 'هل أنت متأكد من رغبتك في قبول هذا الحجز؟'
                : 'هل أنت متأكد من رغبتك في رفض هذا الحجز؟',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: isApprove ? AppColors.success : AppColors.error,
              ),
              child: Text(isApprove ? 'قبول' : 'رفض'),
            ),
          ],
        ),
      ),
    );
  }
}
