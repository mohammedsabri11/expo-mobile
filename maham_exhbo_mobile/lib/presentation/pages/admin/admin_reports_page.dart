import 'package:flutter/material.dart';
import '../../../core/config/app_theme.dart';

class AdminReportsPage extends StatefulWidget {
  const AdminReportsPage({super.key});

  @override
  State<AdminReportsPage> createState() => _AdminReportsPageState();
}

class _AdminReportsPageState extends State<AdminReportsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedPeriod = 'هذا الشهر';

  final List<String> _periods = ['اليوم', 'هذا الأسبوع', 'هذا الشهر', 'هذا العام', 'مخصص'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('التقارير'),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.file_download_outlined),
              onPressed: _exportReport,
              tooltip: 'تصدير',
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => setState(() {}),
              tooltip: 'تحديث',
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabs: const [
              Tab(text: 'نظرة عامة'),
              Tab(text: 'الإيرادات'),
              Tab(text: 'الحجوزات'),
              Tab(text: 'المستخدمين'),
            ],
          ),
        ),
        body: Column(
          children: [
            // Period Selector
            _buildPeriodSelector(),

            // Tab Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildOverviewTab(),
                  _buildRevenueTab(),
                  _buildBookingsTab(),
                  _buildUsersTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _periods.map((period) {
            final isSelected = _selectedPeriod == period;
            return Padding(
              padding: const EdgeInsets.only(left: 8),
              child: ChoiceChip(
                label: Text(period),
                selected: isSelected,
                onSelected: (_) => setState(() => _selectedPeriod = period),
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // Overview Tab
  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary Cards
          _buildSummaryCards(),
          const SizedBox(height: 24),

          // Revenue Chart Placeholder
          _buildChartCard(
            title: 'الإيرادات',
            child: _buildRevenueChart(),
          ),
          const SizedBox(height: 16),

          // Bookings Chart Placeholder
          _buildChartCard(
            title: 'الحجوزات',
            child: _buildBookingsChart(),
          ),
          const SizedBox(height: 16),

          // Top Performers
          _buildTopPerformers(),
        ],
      ),
    );
  }

  Widget _buildSummaryCards() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildSummaryCard(
          title: 'إجمالي الإيرادات',
          value: '152,500 ر.س',
          change: '+18.5%',
          isPositive: true,
          icon: Icons.attach_money,
          color: Colors.green,
        ),
        _buildSummaryCard(
          title: 'الحجوزات',
          value: '234',
          change: '+12%',
          isPositive: true,
          icon: Icons.bookmark,
          color: Colors.blue,
        ),
        _buildSummaryCard(
          title: 'المستخدمين الجدد',
          value: '89',
          change: '+25%',
          isPositive: true,
          icon: Icons.people,
          color: Colors.purple,
        ),
        _buildSummaryCard(
          title: 'معدل الإلغاء',
          value: '3.2%',
          change: '-0.5%',
          isPositive: true,
          icon: Icons.cancel,
          color: Colors.orange,
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required String change,
    required bool isPositive,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isPositive
                      ? Colors.green.withValues(alpha: 0.1)
                      : Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  change,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isPositive ? Colors.green : Colors.red,
                  ),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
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
        ],
      ),
    );
  }

  Widget _buildChartCard({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildRevenueChart() {
    // Placeholder for revenue chart
    return SizedBox(
      height: 200,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _buildChartBar('يناير', 0.6, Colors.blue),
          _buildChartBar('فبراير', 0.8, Colors.blue),
          _buildChartBar('مارس', 0.5, Colors.blue),
          _buildChartBar('أبريل', 0.9, Colors.blue),
          _buildChartBar('مايو', 0.7, Colors.blue),
          _buildChartBar('يونيو', 1.0, AppColors.primary),
        ],
      ),
    );
  }

  Widget _buildBookingsChart() {
    // Placeholder for bookings chart
    return SizedBox(
      height: 200,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _buildChartBar('يناير', 0.5, Colors.green),
          _buildChartBar('فبراير', 0.7, Colors.green),
          _buildChartBar('مارس', 0.4, Colors.green),
          _buildChartBar('أبريل', 0.85, Colors.green),
          _buildChartBar('مايو', 0.6, Colors.green),
          _buildChartBar('يونيو', 0.95, AppColors.success),
        ],
      ),
    );
  }

  Widget _buildChartBar(String label, double height, Color color) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 30,
          height: 150 * height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildTopPerformers() {
    final topEvents = [
      {'name': 'معرض الرياض للتقنية', 'revenue': '45,000', 'bookings': 89},
      {'name': 'مهرجان جدة الثقافي', 'revenue': '38,500', 'bookings': 76},
      {'name': 'موسم الدمام', 'revenue': '32,000', 'bookings': 65},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'أفضل الفعاليات',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...topEvents.asMap().entries.map((entry) {
            final index = entry.key;
            final event = entry.value;
            return _buildPerformerItem(
              rank: index + 1,
              name: event['name'] as String,
              revenue: event['revenue'] as String,
              bookings: event['bookings'] as int,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPerformerItem({
    required int rank,
    required String name,
    required String revenue,
    required int bookings,
  }) {
    final colors = [Colors.amber, Colors.grey.shade400, Colors.brown.shade300];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: rank <= 3 ? colors[rank - 1] : Colors.grey.shade200,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$rank',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: rank <= 3 ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  '$bookings حجز',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '$revenue ر.س',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  // Revenue Tab
  Widget _buildRevenueTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Revenue Summary
          _buildRevenueSummary(),
          const SizedBox(height: 16),

          // Revenue by Category
          _buildRevenueByCategory(),
          const SizedBox(height: 16),

          // Recent Transactions
          _buildRecentTransactions(),
        ],
      ),
    );
  }

  Widget _buildRevenueSummary() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFF1565C0)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text(
            'إجمالي الإيرادات',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '152,500 ر.س',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildRevenueMetric('المبلغ المحصل', '145,000'),
              Container(
                width: 1,
                height: 40,
                color: Colors.white30,
              ),
              _buildRevenueMetric('المبلغ المعلق', '7,500'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueMetric(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$value ر.س',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildRevenueByCategory() {
    final categories = [
      {'name': 'حجوزات أكشاك', 'amount': 65000, 'percentage': 42.6},
      {'name': 'حجوزات محلات', 'amount': 55000, 'percentage': 36.1},
      {'name': 'عربات طعام', 'amount': 22500, 'percentage': 14.8},
      {'name': 'أجنحة', 'amount': 10000, 'percentage': 6.5},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'الإيرادات حسب الفئة',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...categories.map((cat) => _buildCategoryItem(
                name: cat['name'] as String,
                amount: cat['amount'] as int,
                percentage: cat['percentage'] as double,
              )),
        ],
      ),
    );
  }

  Widget _buildCategoryItem({
    required String name,
    required int amount,
    required double percentage,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name),
              Text(
                '$amount ر.س',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: percentage / 100,
            backgroundColor: Colors.grey.shade200,
            valueColor: const AlwaysStoppedAnimation(AppColors.primary),
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '$percentage%',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTransactions() {
    final transactions = [
      {'id': 'TRX-001', 'amount': 5000, 'type': 'حجز', 'date': 'اليوم', 'status': 'completed'},
      {'id': 'TRX-002', 'amount': 3500, 'type': 'حجز', 'date': 'أمس', 'status': 'completed'},
      {'id': 'TRX-003', 'amount': 8000, 'type': 'حجز', 'date': 'أمس', 'status': 'pending'},
      {'id': 'TRX-004', 'amount': 2500, 'type': 'استرداد', 'date': 'منذ يومين', 'status': 'refunded'},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'آخر المعاملات',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () {},
                child: const Text('عرض الكل'),
              ),
            ],
          ),
          ...transactions.map((trx) {
            final statusInfo = _getTransactionStatus(trx['status'] as String);
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: statusInfo['color'].withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  statusInfo['icon'],
                  color: statusInfo['color'],
                  size: 20,
                ),
              ),
              title: Text(trx['id'] as String),
              subtitle: Text('${trx['type']} - ${trx['date']}'),
              trailing: Text(
                '${trx['status'] == 'refunded' ? '-' : '+'}${trx['amount']} ر.س',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: trx['status'] == 'refunded' ? Colors.red : Colors.green,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Map<String, dynamic> _getTransactionStatus(String status) {
    switch (status) {
      case 'completed':
        return {'icon': Icons.check_circle, 'color': Colors.green};
      case 'pending':
        return {'icon': Icons.pending, 'color': Colors.orange};
      case 'refunded':
        return {'icon': Icons.undo, 'color': Colors.red};
      default:
        return {'icon': Icons.info, 'color': Colors.grey};
    }
  }

  // Bookings Tab
  Widget _buildBookingsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Booking Stats
          _buildBookingStats(),
          const SizedBox(height: 16),

          // Booking Status Distribution
          _buildBookingStatusDistribution(),
          const SizedBox(height: 16),

          // Booking Trends
          _buildChartCard(
            title: 'اتجاهات الحجوزات',
            child: _buildBookingsChart(),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingStats() {
    return Row(
      children: [
        Expanded(
          child: _buildBookingStatCard(
            title: 'إجمالي الحجوزات',
            value: '567',
            icon: Icons.bookmark,
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildBookingStatCard(
            title: 'معدل التأكيد',
            value: '92%',
            icon: Icons.verified,
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildBookingStatCard(
            title: 'معدل الإلغاء',
            value: '3.2%',
            icon: Icons.cancel,
            color: Colors.red,
          ),
        ),
      ],
    );
  }

  Widget _buildBookingStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBookingStatusDistribution() {
    final statuses = [
      {'status': 'مؤكد', 'count': 320, 'color': Colors.green},
      {'status': 'قيد الانتظار', 'count': 145, 'color': Colors.orange},
      {'status': 'مكتمل', 'count': 89, 'color': Colors.blue},
      {'status': 'ملغي', 'count': 13, 'color': Colors.red},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'توزيع حالات الحجوزات',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...statuses.map((s) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: s['color'] as Color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(s['status'] as String)),
                    Text(
                      '${s['count']}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  // Users Tab
  Widget _buildUsersTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // User Stats
          _buildUserStats(),
          const SizedBox(height: 16),

          // User Growth Chart
          _buildChartCard(
            title: 'نمو المستخدمين',
            child: _buildUserGrowthChart(),
          ),
          const SizedBox(height: 16),

          // User Distribution
          _buildUserDistribution(),
          const SizedBox(height: 16),

          // Top Users
          _buildTopUsers(),
        ],
      ),
    );
  }

  Widget _buildUserStats() {
    return Row(
      children: [
        Expanded(
          child: _buildBookingStatCard(
            title: 'إجمالي المستخدمين',
            value: '1,234',
            icon: Icons.people,
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildBookingStatCard(
            title: 'مستخدمين نشطين',
            value: '856',
            icon: Icons.person,
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildBookingStatCard(
            title: 'جدد هذا الشهر',
            value: '+89',
            icon: Icons.person_add,
            color: Colors.purple,
          ),
        ),
      ],
    );
  }

  Widget _buildUserGrowthChart() {
    return SizedBox(
      height: 200,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _buildChartBar('يناير', 0.4, Colors.purple),
          _buildChartBar('فبراير', 0.5, Colors.purple),
          _buildChartBar('مارس', 0.6, Colors.purple),
          _buildChartBar('أبريل', 0.75, Colors.purple),
          _buildChartBar('مايو', 0.85, Colors.purple),
          _buildChartBar('يونيو', 1.0, AppColors.primary),
        ],
      ),
    );
  }

  Widget _buildUserDistribution() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'توزيع المستخدمين حسب الدور',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildUserRoleCard('مستأجرين', '876', Colors.blue, 0.71),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildUserRoleCard('مستثمرين', '345', Colors.green, 0.28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildUserRoleCard('مدراء', '13', Colors.orange, 0.01),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUserRoleCard(String role, String count, Color color, double percentage) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            count,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            role,
            style: const TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            '${(percentage * 100).toStringAsFixed(0)}%',
            style: TextStyle(
              fontSize: 10,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopUsers() {
    final topUsers = [
      {'name': 'محمد الأحمد', 'role': 'مستثمر', 'bookings': 45, 'revenue': 225000},
      {'name': 'فهد العتيبي', 'role': 'مستأجر', 'bookings': 12, 'revenue': 48000},
      {'name': 'سارة العلي', 'role': 'مستثمر', 'bookings': 38, 'revenue': 190000},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'أنشط المستخدمين',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...topUsers.map((user) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  child: Text(
                    (user['name'] as String).substring(0, 1),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(user['name'] as String),
                subtitle: Text('${user['role']} - ${user['bookings']} حجز'),
                trailing: Text(
                  '${user['revenue']} ر.س',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              )),
        ],
      ),
    );
  }

  void _exportReport() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'تصدير التقرير',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.table_chart, color: Colors.green),
                ),
                title: const Text('Excel'),
                subtitle: const Text('تصدير كملف Excel (.xlsx)'),
                onTap: () {
                  Navigator.pop(context);
                  _showExportSuccess('Excel');
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.picture_as_pdf, color: Colors.red),
                ),
                title: const Text('PDF'),
                subtitle: const Text('تصدير كملف PDF'),
                onTap: () {
                  Navigator.pop(context);
                  _showExportSuccess('PDF');
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.code, color: Colors.blue),
                ),
                title: const Text('CSV'),
                subtitle: const Text('تصدير كملف CSV'),
                onTap: () {
                  Navigator.pop(context);
                  _showExportSuccess('CSV');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showExportSuccess(String format) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('جاري تصدير التقرير بصيغة $format...'),
        backgroundColor: AppColors.primary,
      ),
    );
  }
}
