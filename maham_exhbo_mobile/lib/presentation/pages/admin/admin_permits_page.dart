import 'package:flutter/material.dart';
import '../../../core/config/app_theme.dart';

class AdminPermitsPage extends StatefulWidget {
  const AdminPermitsPage({super.key});

  @override
  State<AdminPermitsPage> createState() => _AdminPermitsPageState();
}

class _AdminPermitsPageState extends State<AdminPermitsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _selectedStatus = 'الكل';

  final List<String> _statuses = ['الكل', 'قيد المراجعة', 'مقبول', 'مرفوض', 'منتهي'];

  // Mock permits data
  final List<Map<String, dynamic>> _permits = [
    {
      'id': 'PRM-001',
      'applicantName': 'محمد الأحمد',
      'applicantType': 'investor',
      'businessName': 'مطعم الشرق',
      'businessType': 'مطعم',
      'eventName': 'معرض الرياض للتقنية',
      'listingUnit': 'A-101',
      'status': 'pending',
      'submittedAt': DateTime.now().subtract(const Duration(hours: 2)),
      'documents': ['السجل التجاري', 'الهوية', 'شهادة صحية'],
      'phone': '0501234567',
      'email': 'mohamed@example.com',
      'notes': '',
    },
    {
      'id': 'PRM-002',
      'applicantName': 'سارة العلي',
      'applicantType': 'investor',
      'businessName': 'بوتيك الأناقة',
      'businessType': 'ملابس',
      'eventName': 'معرض الرياض للتقنية',
      'listingUnit': 'B-205',
      'status': 'approved',
      'submittedAt': DateTime.now().subtract(const Duration(days: 1)),
      'approvedAt': DateTime.now().subtract(const Duration(hours: 5)),
      'documents': ['السجل التجاري', 'الهوية', 'رخصة البلدية'],
      'phone': '0509876543',
      'email': 'sara@example.com',
      'permitNumber': 'LIC-2024-0045',
      'expiryDate': DateTime.now().add(const Duration(days: 30)),
      'notes': 'تمت الموافقة بعد مراجعة الوثائق',
    },
    {
      'id': 'PRM-003',
      'applicantName': 'أحمد محمد',
      'applicantType': 'tenant',
      'businessName': 'كشك القهوة',
      'businessType': 'مشروبات',
      'eventName': 'مهرجان جدة',
      'listingUnit': 'C-302',
      'status': 'rejected',
      'submittedAt': DateTime.now().subtract(const Duration(days: 2)),
      'rejectedAt': DateTime.now().subtract(const Duration(days: 1)),
      'documents': ['الهوية'],
      'phone': '0551234567',
      'email': 'ahmed@example.com',
      'rejectionReason': 'الوثائق غير مكتملة - يرجى إرفاق السجل التجاري',
      'notes': '',
    },
    {
      'id': 'PRM-004',
      'applicantName': 'فهد العتيبي',
      'applicantType': 'investor',
      'businessName': 'معرض الإلكترونيات',
      'businessType': 'إلكترونيات',
      'eventName': 'موسم الدمام',
      'listingUnit': 'D-101',
      'status': 'expired',
      'submittedAt': DateTime.now().subtract(const Duration(days: 45)),
      'approvedAt': DateTime.now().subtract(const Duration(days: 40)),
      'documents': ['السجل التجاري', 'الهوية', 'رخصة البلدية'],
      'phone': '0567891234',
      'email': 'fahad@example.com',
      'permitNumber': 'LIC-2024-0032',
      'expiryDate': DateTime.now().subtract(const Duration(days: 5)),
      'notes': 'انتهت صلاحية التصريح',
    },
    {
      'id': 'PRM-005',
      'applicantName': 'نورة السعيد',
      'applicantType': 'tenant',
      'businessName': 'حلويات نورة',
      'businessType': 'حلويات',
      'eventName': 'معرض الرياض للتقنية',
      'listingUnit': 'A-205',
      'status': 'pending',
      'submittedAt': DateTime.now().subtract(const Duration(hours: 5)),
      'documents': ['السجل التجاري', 'الهوية', 'شهادة صحية', 'رخصة البلدية'],
      'phone': '0543216789',
      'email': 'noura@example.com',
      'notes': 'طلب عاجل',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('إدارة التصاريح'),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: _showFilterDialog,
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabs: const [
              Tab(text: 'الكل'),
              Tab(text: 'قيد المراجعة'),
              Tab(text: 'مقبول'),
              Tab(text: 'مرفوض'),
            ],
            onTap: (index) {
              setState(() {
                switch (index) {
                  case 0:
                    _selectedStatus = 'الكل';
                    break;
                  case 1:
                    _selectedStatus = 'قيد المراجعة';
                    break;
                  case 2:
                    _selectedStatus = 'مقبول';
                    break;
                  case 3:
                    _selectedStatus = 'مرفوض';
                    break;
                }
              });
            },
          ),
        ),
        body: Column(
          children: [
            // Stats Cards
            _buildStatsRow(),

            // Search
            _buildSearchSection(),

            // Permits List
            Expanded(
              child: _buildPermitsList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsRow() {
    final pending = _permits.where((p) => p['status'] == 'pending').length;
    final approved = _permits.where((p) => p['status'] == 'approved').length;
    final rejected = _permits.where((p) => p['status'] == 'rejected').length;
    final expired = _permits.where((p) => p['status'] == 'expired').length;

    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              title: 'قيد المراجعة',
              value: '$pending',
              icon: Icons.pending_actions,
              color: Colors.orange,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildStatCard(
              title: 'مقبول',
              value: '$approved',
              icon: Icons.check_circle,
              color: Colors.green,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildStatCard(
              title: 'مرفوض',
              value: '$rejected',
              icon: Icons.cancel,
              color: Colors.red,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildStatCard(
              title: 'منتهي',
              value: '$expired',
              icon: Icons.schedule,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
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
              fontSize: 9,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'البحث عن تصريح...',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        onChanged: (value) => setState(() {}),
      ),
    );
  }

  Widget _buildPermitsList() {
    final filteredPermits = _getFilteredPermits();

    if (filteredPermits.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'لا توجد تصاريح',
              style: TextStyle(
                fontSize: 18,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredPermits.length,
      itemBuilder: (context, index) {
        return _buildPermitCard(filteredPermits[index]);
      },
    );
  }

  Widget _buildPermitCard(Map<String, dynamic> permit) {
    final statusInfo = _getStatusInfo(permit['status'] as String);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => _showPermitDetails(permit),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: statusInfo['color'].withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.assignment,
                      color: statusInfo['color'],
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          permit['businessName'] as String,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          permit['applicantName'] as String,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusInfo['color'].withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statusInfo['label'],
                      style: TextStyle(
                        color: statusInfo['color'],
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),

              // Details Row
              Row(
                children: [
                  _buildDetailChip(Icons.event, permit['eventName'] as String),
                  const SizedBox(width: 8),
                  _buildDetailChip(Icons.location_on, permit['listingUnit'] as String),
                  const SizedBox(width: 8),
                  _buildDetailChip(Icons.category, permit['businessType'] as String),
                ],
              ),
              const SizedBox(height: 12),

              // Footer Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.access_time, size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        _formatDateTime(permit['submittedAt'] as DateTime),
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    permit['id'] as String,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),

              // Action Buttons for pending permits
              if (permit['status'] == 'pending') ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _showRejectDialog(permit),
                        icon: const Icon(Icons.close, size: 18),
                        label: const Text('رفض'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _showApproveDialog(permit),
                        icon: const Icon(Icons.check, size: 18),
                        label: const Text('قبول'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _getStatusInfo(String status) {
    switch (status) {
      case 'pending':
        return {'label': 'قيد المراجعة', 'color': Colors.orange};
      case 'approved':
        return {'label': 'مقبول', 'color': Colors.green};
      case 'rejected':
        return {'label': 'مرفوض', 'color': Colors.red};
      case 'expired':
        return {'label': 'منتهي', 'color': Colors.grey};
      default:
        return {'label': status, 'color': Colors.grey};
    }
  }

  List<Map<String, dynamic>> _getFilteredPermits() {
    return _permits.where((permit) {
      // Search filter
      if (_searchController.text.isNotEmpty) {
        final searchLower = _searchController.text.toLowerCase();
        final businessName = (permit['businessName'] as String).toLowerCase();
        final applicantName = (permit['applicantName'] as String).toLowerCase();
        final id = (permit['id'] as String).toLowerCase();
        if (!businessName.contains(searchLower) &&
            !applicantName.contains(searchLower) &&
            !id.contains(searchLower)) {
          return false;
        }
      }

      // Status filter
      if (_selectedStatus != 'الكل') {
        final statusMap = {
          'قيد المراجعة': 'pending',
          'مقبول': 'approved',
          'مرفوض': 'rejected',
          'منتهي': 'expired',
        };
        if (permit['status'] != statusMap[_selectedStatus]) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 60) {
      return 'منذ ${difference.inMinutes} دقيقة';
    } else if (difference.inHours < 24) {
      return 'منذ ${difference.inHours} ساعة';
    } else if (difference.inDays < 7) {
      return 'منذ ${difference.inDays} يوم';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }

  void _showPermitDetails(Map<String, dynamic> permit) {
    final statusInfo = _getStatusInfo(permit['status'] as String);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle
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

                  // Header
                  Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: statusInfo['color'].withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.assignment,
                          color: statusInfo['color'],
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              permit['businessName'] as String,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusInfo['color'].withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    statusInfo['label'],
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: statusInfo['color'],
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  permit['id'] as String,
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Applicant Info
                  _buildDetailSection('معلومات مقدم الطلب', [
                    _buildDetailItem('الاسم', permit['applicantName'] as String),
                    _buildDetailItem('النوع', permit['applicantType'] == 'investor' ? 'مستثمر' : 'مستأجر'),
                    _buildDetailItem('الهاتف', permit['phone'] as String),
                    _buildDetailItem('البريد الإلكتروني', permit['email'] as String),
                  ]),

                  // Business Info
                  _buildDetailSection('معلومات النشاط', [
                    _buildDetailItem('اسم النشاط', permit['businessName'] as String),
                    _buildDetailItem('نوع النشاط', permit['businessType'] as String),
                    _buildDetailItem('الفعالية', permit['eventName'] as String),
                    _buildDetailItem('الموقع', permit['listingUnit'] as String),
                  ]),

                  // Documents
                  _buildDetailSection('المستندات المرفقة', [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: (permit['documents'] as List).map((doc) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.blue.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.description, size: 16, color: Colors.blue),
                              const SizedBox(width: 6),
                              Text(
                                doc,
                                style: const TextStyle(
                                  color: Colors.blue,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ]),

                  // Permit Info (if approved)
                  if (permit['status'] == 'approved' && permit['permitNumber'] != null) ...[
                    _buildDetailSection('معلومات التصريح', [
                      _buildDetailItem('رقم التصريح', permit['permitNumber'] as String),
                      _buildDetailItem('تاريخ الموافقة', _formatDate(permit['approvedAt'] as DateTime)),
                      _buildDetailItem('تاريخ الانتهاء', _formatDate(permit['expiryDate'] as DateTime)),
                    ]),
                  ],

                  // Rejection Reason (if rejected)
                  if (permit['status'] == 'rejected' && permit['rejectionReason'] != null) ...[
                    _buildDetailSection('سبب الرفض', [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          permit['rejectionReason'] as String,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ]),
                  ],

                  // Timeline
                  _buildTimeline(permit),

                  const SizedBox(height: 24),

                  // Actions
                  if (permit['status'] == 'pending')
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              _showRejectDialog(permit);
                            },
                            icon: const Icon(Icons.close),
                            label: const Text('رفض'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.red),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                              _showApproveDialog(permit);
                            },
                            icon: const Icon(Icons.check),
                            label: const Text('قبول'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),

                  if (permit['status'] == 'approved')
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _printPermit(permit),
                            icon: const Icon(Icons.print),
                            label: const Text('طباعة التصريح'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _renewPermit(permit),
                            icon: const Icon(Icons.refresh),
                            label: const Text('تجديد'),
                          ),
                        ),
                      ],
                    ),

                  if (permit['status'] == 'expired')
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _renewPermit(permit),
                        icon: const Icon(Icons.refresh),
                        label: const Text('تجديد التصريح'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDetailSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: items,
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: AppColors.textSecondary),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline(Map<String, dynamic> permit) {
    final events = <Map<String, dynamic>>[];

    events.add({
      'title': 'تم تقديم الطلب',
      'date': permit['submittedAt'],
      'icon': Icons.send,
      'color': Colors.blue,
    });

    if (permit['approvedAt'] != null) {
      events.add({
        'title': 'تمت الموافقة',
        'date': permit['approvedAt'],
        'icon': Icons.check_circle,
        'color': Colors.green,
      });
    }

    if (permit['rejectedAt'] != null) {
      events.add({
        'title': 'تم الرفض',
        'date': permit['rejectedAt'],
        'icon': Icons.cancel,
        'color': Colors.red,
      });
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'سجل الطلب',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...events.asMap().entries.map((entry) {
          final index = entry.key;
          final event = entry.value;
          final isLast = index == events.length - 1;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: (event['color'] as Color).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      event['icon'] as IconData,
                      color: event['color'] as Color,
                      size: 16,
                    ),
                  ),
                  if (!isLast)
                    Container(
                      width: 2,
                      height: 30,
                      color: Colors.grey.shade300,
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event['title'] as String,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      Text(
                        _formatDate(event['date'] as DateTime),
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تصفية التصاريح'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: _selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'الحالة',
                  border: OutlineInputBorder(),
                ),
                items: _statuses.map((status) {
                  return DropdownMenuItem(value: status, child: Text(status));
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedStatus = value!);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() => _selectedStatus = 'الكل');
                Navigator.pop(context);
              },
              child: const Text('إعادة تعيين'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('تطبيق'),
            ),
          ],
        ),
      ),
    );
  }

  void _showApproveDialog(Map<String, dynamic> permit) {
    final permitNumberController = TextEditingController();
    final expiryDays = ValueNotifier<int>(30);

    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('الموافقة على التصريح'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'هل أنت متأكد من الموافقة على تصريح "${permit['businessName']}"؟',
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: permitNumberController,
                  decoration: const InputDecoration(
                    labelText: 'رقم التصريح',
                    hintText: 'LIC-2024-XXXX',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('مدة صلاحية التصريح:'),
                const SizedBox(height: 8),
                ValueListenableBuilder<int>(
                  valueListenable: expiryDays,
                  builder: (context, value, _) {
                    return Column(
                      children: [
                        Slider(
                          value: value.toDouble(),
                          min: 7,
                          max: 365,
                          divisions: 50,
                          label: '$value يوم',
                          onChanged: (v) => expiryDays.value = v.round(),
                        ),
                        Text('$value يوم'),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  permit['status'] = 'approved';
                  permit['approvedAt'] = DateTime.now();
                  permit['permitNumber'] = permitNumberController.text.isNotEmpty
                      ? permitNumberController.text
                      : 'LIC-2024-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
                  permit['expiryDate'] = DateTime.now().add(Duration(days: expiryDays.value));
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تمت الموافقة على التصريح بنجاح'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text('موافقة'),
            ),
          ],
        ),
      ),
    );
  }

  void _showRejectDialog(Map<String, dynamic> permit) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('رفض التصريح'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'هل أنت متأكد من رفض تصريح "${permit['businessName']}"؟',
              ),
              const SizedBox(height: 16),
              TextField(
                controller: reasonController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'سبب الرفض',
                  hintText: 'أدخل سبب الرفض...',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                if (reasonController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('يرجى إدخال سبب الرفض'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                  return;
                }
                Navigator.pop(context);
                setState(() {
                  permit['status'] = 'rejected';
                  permit['rejectedAt'] = DateTime.now();
                  permit['rejectionReason'] = reasonController.text;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم رفض التصريح'),
                    backgroundColor: AppColors.error,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('رفض'),
            ),
          ],
        ),
      ),
    );
  }

  void _printPermit(Map<String, dynamic> permit) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('جاري تحضير التصريح للطباعة...'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  void _renewPermit(Map<String, dynamic> permit) {
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تجديد التصريح'),
          content: Text(
            'هل تريد تجديد تصريح "${permit['businessName']}" لمدة 30 يوم إضافية؟',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  permit['status'] = 'approved';
                  permit['expiryDate'] = DateTime.now().add(const Duration(days: 30));
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم تجديد التصريح بنجاح'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
              child: const Text('تجديد'),
            ),
          ],
        ),
      ),
    );
  }
}
