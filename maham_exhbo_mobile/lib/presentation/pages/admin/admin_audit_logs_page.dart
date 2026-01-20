import 'package:flutter/material.dart';
import '../../../core/config/app_theme.dart';

class AdminAuditLogsPage extends StatefulWidget {
  const AdminAuditLogsPage({super.key});

  @override
  State<AdminAuditLogsPage> createState() => _AdminAuditLogsPageState();
}

class _AdminAuditLogsPageState extends State<AdminAuditLogsPage> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedAction = 'الكل';
  String _selectedEntity = 'الكل';
  DateTimeRange? _dateRange;

  final List<String> _actions = ['الكل', 'إنشاء', 'تعديل', 'حذف', 'تسجيل دخول', 'تسجيل خروج'];
  final List<String> _entities = ['الكل', 'مستخدم', 'فعالية', 'حجز', 'موقع', 'منطقة'];

  // Mock audit logs data
  final List<Map<String, dynamic>> _auditLogs = [
    {
      'id': '1',
      'action': 'CREATE',
      'entity': 'Event',
      'entityId': 'evt_001',
      'description': 'تم إنشاء فعالية جديدة: معرض الرياض للتقنية',
      'userId': 'usr_001',
      'userName': 'محمد أحمد',
      'userRole': 'admin',
      'ipAddress': '192.168.1.100',
      'timestamp': DateTime.now().subtract(const Duration(minutes: 5)),
      'changes': {'title': 'معرض الرياض للتقنية', 'status': 'draft'},
    },
    {
      'id': '2',
      'action': 'UPDATE',
      'entity': 'User',
      'entityId': 'usr_002',
      'description': 'تم تعديل بيانات المستخدم: أحمد محمد',
      'userId': 'usr_001',
      'userName': 'محمد أحمد',
      'userRole': 'admin',
      'ipAddress': '192.168.1.100',
      'timestamp': DateTime.now().subtract(const Duration(minutes: 15)),
      'changes': {'phone': '0501234567', 'status': 'active'},
    },
    {
      'id': '3',
      'action': 'LOGIN',
      'entity': 'Auth',
      'entityId': 'usr_003',
      'description': 'تسجيل دخول ناجح',
      'userId': 'usr_003',
      'userName': 'سارة علي',
      'userRole': 'investor',
      'ipAddress': '192.168.1.105',
      'timestamp': DateTime.now().subtract(const Duration(hours: 1)),
      'changes': null,
    },
    {
      'id': '4',
      'action': 'DELETE',
      'entity': 'Listing',
      'entityId': 'lst_005',
      'description': 'تم حذف موقع: كشك A5',
      'userId': 'usr_001',
      'userName': 'محمد أحمد',
      'userRole': 'admin',
      'ipAddress': '192.168.1.100',
      'timestamp': DateTime.now().subtract(const Duration(hours: 2)),
      'changes': {'deletedItem': 'كشك A5'},
    },
    {
      'id': '5',
      'action': 'CREATE',
      'entity': 'Booking',
      'entityId': 'bkg_010',
      'description': 'تم إنشاء حجز جديد',
      'userId': 'usr_004',
      'userName': 'فهد العتيبي',
      'userRole': 'tenant',
      'ipAddress': '192.168.1.110',
      'timestamp': DateTime.now().subtract(const Duration(hours: 3)),
      'changes': {'listingId': 'lst_003', 'totalAmount': 5000},
    },
    {
      'id': '6',
      'action': 'UPDATE',
      'entity': 'Booking',
      'entityId': 'bkg_008',
      'description': 'تم تأكيد الحجز',
      'userId': 'usr_002',
      'userName': 'أحمد محمد',
      'userRole': 'investor',
      'ipAddress': '192.168.1.108',
      'timestamp': DateTime.now().subtract(const Duration(hours: 4)),
      'changes': {'status': 'confirmed'},
    },
    {
      'id': '7',
      'action': 'LOGOUT',
      'entity': 'Auth',
      'entityId': 'usr_005',
      'description': 'تسجيل خروج',
      'userId': 'usr_005',
      'userName': 'نورة السعيد',
      'userRole': 'tenant',
      'ipAddress': '192.168.1.115',
      'timestamp': DateTime.now().subtract(const Duration(hours: 5)),
      'changes': null,
    },
    {
      'id': '8',
      'action': 'CREATE',
      'entity': 'Zone',
      'entityId': 'zn_003',
      'description': 'تم إنشاء منطقة جديدة: المنطقة C',
      'userId': 'usr_001',
      'userName': 'محمد أحمد',
      'userRole': 'admin',
      'ipAddress': '192.168.1.100',
      'timestamp': DateTime.now().subtract(const Duration(hours: 6)),
      'changes': {'name': 'المنطقة C', 'eventId': 'evt_001'},
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('سجل التدقيق'),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.file_download_outlined),
              onPressed: _exportLogs,
              tooltip: 'تصدير السجل',
            ),
          ],
        ),
        body: Column(
          children: [
            // Filters Section
            _buildFiltersSection(),

            // Logs List
            Expanded(
              child: _buildLogsList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFiltersSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Search
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'البحث في السجل...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            onChanged: (value) => setState(() {}),
          ),
          const SizedBox(height: 12),

          // Filter Row
          Row(
            children: [
              // Action Filter
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedAction,
                  decoration: InputDecoration(
                    labelText: 'الإجراء',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  items: _actions.map((action) {
                    return DropdownMenuItem(value: action, child: Text(action));
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedAction = value!);
                  },
                ),
              ),
              const SizedBox(width: 12),

              // Entity Filter
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedEntity,
                  decoration: InputDecoration(
                    labelText: 'النوع',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  items: _entities.map((entity) {
                    return DropdownMenuItem(value: entity, child: Text(entity));
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedEntity = value!);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Date Range Picker
          InkWell(
            onTap: _selectDateRange,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.date_range, color: AppColors.textSecondary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _dateRange != null
                          ? '${_formatDate(_dateRange!.start)} - ${_formatDate(_dateRange!.end)}'
                          : 'اختر الفترة الزمنية',
                      style: TextStyle(
                        color: _dateRange != null
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                  if (_dateRange != null)
                    IconButton(
                      icon: const Icon(Icons.clear, size: 20),
                      onPressed: () => setState(() => _dateRange = null),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogsList() {
    final filteredLogs = _getFilteredLogs();

    if (filteredLogs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'لا توجد سجلات',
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
      itemCount: filteredLogs.length,
      itemBuilder: (context, index) {
        return _buildLogCard(filteredLogs[index]);
      },
    );
  }

  Widget _buildLogCard(Map<String, dynamic> log) {
    final action = log['action'] as String;
    final actionInfo = _getActionInfo(action);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => _showLogDetails(log),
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
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: actionInfo['color'].withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      actionInfo['icon'],
                      color: actionInfo['color'],
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          log['description'] as String,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            _buildTag(actionInfo['label'], actionInfo['color']),
                            const SizedBox(width: 8),
                            _buildTag(
                              _getEntityLabel(log['entity'] as String),
                              Colors.grey,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),

              // User & Time Row
              Row(
                children: [
                  const Icon(Icons.person_outline, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    log['userName'] as String,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Icon(Icons.badge_outlined, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    _getRoleLabel(log['userRole'] as String),
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.access_time, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    _formatDateTime(log['timestamp'] as DateTime),
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Icon(Icons.computer, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    log['ipAddress'] as String,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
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

  Widget _buildTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Map<String, dynamic> _getActionInfo(String action) {
    switch (action) {
      case 'CREATE':
        return {'icon': Icons.add_circle, 'color': Colors.green, 'label': 'إنشاء'};
      case 'UPDATE':
        return {'icon': Icons.edit, 'color': Colors.blue, 'label': 'تعديل'};
      case 'DELETE':
        return {'icon': Icons.delete, 'color': Colors.red, 'label': 'حذف'};
      case 'LOGIN':
        return {'icon': Icons.login, 'color': Colors.teal, 'label': 'دخول'};
      case 'LOGOUT':
        return {'icon': Icons.logout, 'color': Colors.orange, 'label': 'خروج'};
      default:
        return {'icon': Icons.info, 'color': Colors.grey, 'label': action};
    }
  }

  String _getEntityLabel(String entity) {
    switch (entity) {
      case 'User':
        return 'مستخدم';
      case 'Event':
        return 'فعالية';
      case 'Booking':
        return 'حجز';
      case 'Listing':
        return 'موقع';
      case 'Zone':
        return 'منطقة';
      case 'Auth':
        return 'مصادقة';
      default:
        return entity;
    }
  }

  String _getRoleLabel(String role) {
    switch (role) {
      case 'admin':
        return 'مدير';
      case 'investor':
        return 'مستثمر';
      case 'tenant':
        return 'مستأجر';
      default:
        return role;
    }
  }

  List<Map<String, dynamic>> _getFilteredLogs() {
    return _auditLogs.where((log) {
      // Search filter
      if (_searchController.text.isNotEmpty) {
        final searchLower = _searchController.text.toLowerCase();
        final description = (log['description'] as String).toLowerCase();
        final userName = (log['userName'] as String).toLowerCase();
        if (!description.contains(searchLower) && !userName.contains(searchLower)) {
          return false;
        }
      }

      // Action filter
      if (_selectedAction != 'الكل') {
        final actionMap = {
          'إنشاء': 'CREATE',
          'تعديل': 'UPDATE',
          'حذف': 'DELETE',
          'تسجيل دخول': 'LOGIN',
          'تسجيل خروج': 'LOGOUT',
        };
        if (log['action'] != actionMap[_selectedAction]) {
          return false;
        }
      }

      // Entity filter
      if (_selectedEntity != 'الكل') {
        final entityMap = {
          'مستخدم': 'User',
          'فعالية': 'Event',
          'حجز': 'Booking',
          'موقع': 'Listing',
          'منطقة': 'Zone',
        };
        if (log['entity'] != entityMap[_selectedEntity]) {
          return false;
        }
      }

      // Date range filter
      if (_dateRange != null) {
        final timestamp = log['timestamp'] as DateTime;
        if (timestamp.isBefore(_dateRange!.start) ||
            timestamp.isAfter(_dateRange!.end.add(const Duration(days: 1)))) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange,
      locale: const Locale('ar'),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _dateRange = picked);
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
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
      return _formatDate(dateTime);
    }
  }

  void _showLogDetails(Map<String, dynamic> log) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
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

                  // Title
                  Text(
                    'تفاصيل السجل',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 24),

                  // Details
                  _buildDetailRow('الوصف', log['description'] as String),
                  _buildDetailRow('الإجراء', _getActionInfo(log['action'])['label']),
                  _buildDetailRow('النوع', _getEntityLabel(log['entity'] as String)),
                  _buildDetailRow('معرف العنصر', log['entityId'] as String),
                  _buildDetailRow('المستخدم', log['userName'] as String),
                  _buildDetailRow('الدور', _getRoleLabel(log['userRole'] as String)),
                  _buildDetailRow('عنوان IP', log['ipAddress'] as String),
                  _buildDetailRow('التاريخ والوقت', _formatDate(log['timestamp'] as DateTime)),

                  // Changes section
                  if (log['changes'] != null) ...[
                    const SizedBox(height: 24),
                    const Text(
                      'التغييرات',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: (log['changes'] as Map<String, dynamic>)
                            .entries
                            .map((entry) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${entry.key}: ',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Expanded(
                                        child: Text('${entry.value}'),
                                      ),
                                    ],
                                  ),
                                ))
                            .toList(),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _exportLogs() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('جاري تصدير السجل...'),
        backgroundColor: AppColors.primary,
      ),
    );
  }
}
