import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../../core/config/app_theme.dart';
import '../../../data/mock/mock_data.dart';

class InvestorEarningsPage extends StatefulWidget {
  const InvestorEarningsPage({super.key});

  @override
  State<InvestorEarningsPage> createState() => _InvestorEarningsPageState();
}

class _InvestorEarningsPageState extends State<InvestorEarningsPage> {
  String _period = 'month';

  @override
  Widget build(BuildContext context) {
    final allListings = MockData.getListings('zone-1') + MockData.getListings('zone-2');
    final myListings = allListings.where((l) => l.investorId == 'investor-1').toList();

    final totalRevenue = myListings.fold<double>(0, (sum, l) => sum + (l.totalRevenue ?? 0));
    final pendingAmount = totalRevenue * 0.3; // 30% pending
    final withdrawnAmount = totalRevenue * 0.5; // 50% withdrawn
    final availableAmount = totalRevenue * 0.2; // 20% available

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الإيرادات'),
          actions: [
            IconButton(
              icon: const Icon(Icons.download),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('جاري تحميل التقرير...')),
                );
              },
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Total Earnings Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.success, AppColors.success.withOpacity(0.7)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'إجمالي الإيرادات',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          NumberFormat('#,###', 'ar').format(totalRevenue),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(bottom: 6, right: 4),
                          child: Text(
                            'ر.س',
                            style: TextStyle(color: Colors.white70, fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Period Selector
                    Row(
                      children: [
                        _PeriodChip(
                          label: 'أسبوع',
                          isSelected: _period == 'week',
                          onTap: () => setState(() => _period = 'week'),
                        ),
                        const SizedBox(width: 8),
                        _PeriodChip(
                          label: 'شهر',
                          isSelected: _period == 'month',
                          onTap: () => setState(() => _period = 'month'),
                        ),
                        const SizedBox(width: 8),
                        _PeriodChip(
                          label: 'سنة',
                          isSelected: _period == 'year',
                          onTap: () => setState(() => _period = 'year'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Balance Cards
              Row(
                children: [
                  Expanded(
                    child: _BalanceCard(
                      title: 'متاح للسحب',
                      amount: availableAmount,
                      color: AppColors.success,
                      icon: Icons.account_balance_wallet,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _BalanceCard(
                      title: 'قيد المعالجة',
                      amount: pendingAmount,
                      color: AppColors.warning,
                      icon: Icons.hourglass_empty,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _BalanceCard(
                title: 'تم السحب',
                amount: withdrawnAmount,
                color: AppColors.info,
                icon: Icons.check_circle,
                isFullWidth: true,
              ),
              const SizedBox(height: 24),

              // Withdraw Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.account_balance),
                  label: const Text('طلب سحب'),
                  onPressed: () => _showWithdrawDialog(context, availableAmount),
                ),
              ),
              const SizedBox(height: 24),

              // Recent Transactions
              const Text(
                'آخر العمليات',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ..._buildTransactions(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildTransactions() {
    final transactions = [
      _Transaction(
        type: 'earning',
        title: 'إيراد حجز - مطعم الشرق',
        amount: 5000,
        date: DateTime.now().subtract(const Duration(days: 1)),
      ),
      _Transaction(
        type: 'withdrawal',
        title: 'سحب إلى حساب بنكي',
        amount: -10000,
        date: DateTime.now().subtract(const Duration(days: 3)),
      ),
      _Transaction(
        type: 'earning',
        title: 'إيراد حجز - متجر الأزياء',
        amount: 7000,
        date: DateTime.now().subtract(const Duration(days: 5)),
      ),
      _Transaction(
        type: 'featured',
        title: 'رسوم إبراز موقع',
        amount: -500,
        date: DateTime.now().subtract(const Duration(days: 7)),
      ),
      _Transaction(
        type: 'earning',
        title: 'إيراد حجز - كافيه لاتيه',
        amount: 6000,
        date: DateTime.now().subtract(const Duration(days: 10)),
      ),
    ];

    return transactions.map((t) => _TransactionTile(transaction: t)).toList();
  }

  void _showWithdrawDialog(BuildContext context, double availableAmount) {
    final controller = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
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
              const Text(
                'طلب سحب',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'المبلغ المتاح: ${NumberFormat('#,###', 'ar').format(availableAmount)} ر.س',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: 'المبلغ',
                  suffixText: 'ر.س',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.info.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: AppColors.info, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'سيتم تحويل المبلغ خلال 3-5 أيام عمل',
                        style: TextStyle(fontSize: 12, color: AppColors.info),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تم إرسال طلب السحب بنجاح'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  },
                  child: const Text('تأكيد السحب'),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _PeriodChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PeriodChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.success : Colors.white,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  final String title;
  final double amount;
  final Color color;
  final IconData icon;
  final bool isFullWidth;

  const _BalanceCard({
    required this.title,
    required this.amount,
    required this.color,
    required this.icon,
    this.isFullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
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
                  Text(title, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(
                    '${NumberFormat('#,###', 'ar').format(amount)} ر.س',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Transaction {
  final String type;
  final String title;
  final double amount;
  final DateTime date;

  _Transaction({
    required this.type,
    required this.title,
    required this.amount,
    required this.date,
  });
}

class _TransactionTile extends StatelessWidget {
  final _Transaction transaction;

  const _TransactionTile({required this.transaction});

  IconData get _icon {
    switch (transaction.type) {
      case 'earning':
        return Icons.arrow_downward;
      case 'withdrawal':
        return Icons.arrow_upward;
      case 'featured':
        return Icons.star;
      default:
        return Icons.swap_horiz;
    }
  }

  Color get _color {
    switch (transaction.type) {
      case 'earning':
        return AppColors.success;
      case 'withdrawal':
        return AppColors.error;
      case 'featured':
        return AppColors.warning;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPositive = transaction.amount > 0;
    final dateFormatted = DateFormat('d MMM', 'ar').format(transaction.date);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(_icon, color: _color, size: 20),
        ),
        title: Text(transaction.title, style: const TextStyle(fontSize: 14)),
        subtitle: Text(dateFormatted, style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
        trailing: Text(
          '${isPositive ? '+' : ''}${NumberFormat('#,###', 'ar').format(transaction.amount)} ر.س',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isPositive ? AppColors.success : AppColors.error,
          ),
        ),
      ),
    );
  }
}
