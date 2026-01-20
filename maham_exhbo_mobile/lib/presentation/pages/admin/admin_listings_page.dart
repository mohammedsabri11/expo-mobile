import 'package:flutter/material.dart';
import '../../../core/config/app_theme.dart';

class AdminListingsPage extends StatefulWidget {
  const AdminListingsPage({super.key});

  @override
  State<AdminListingsPage> createState() => _AdminListingsPageState();
}

class _AdminListingsPageState extends State<AdminListingsPage> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedStatus = 'الكل';
  String _selectedEvent = 'الكل';

  final List<String> _statuses = ['الكل', 'متاح', 'محجوز', 'معلق', 'غير متاح'];
  final List<String> _events = ['الكل', 'معرض الرياض', 'مهرجان جدة', 'موسم الدمام'];

  // Mock listings data
  final List<Map<String, dynamic>> _listings = [
    {
      'id': '1',
      'unitNumber': 'A-101',
      'type': 'كشك',
      'status': 'available',
      'basePrice': 5000,
      'area': 25,
      'event': 'معرض الرياض',
      'zone': 'المنطقة A',
      'investor': 'محمد الأحمد',
      'bookingsCount': 5,
      'rating': 4.5,
    },
    {
      'id': '2',
      'unitNumber': 'B-205',
      'type': 'محل',
      'status': 'booked',
      'basePrice': 15000,
      'area': 50,
      'event': 'معرض الرياض',
      'zone': 'المنطقة B',
      'investor': 'سارة العلي',
      'bookingsCount': 12,
      'rating': 4.8,
    },
    {
      'id': '3',
      'unitNumber': 'C-302',
      'type': 'عربة طعام',
      'status': 'pending',
      'basePrice': 3000,
      'area': 15,
      'event': 'مهرجان جدة',
      'zone': 'منطقة الطعام',
      'investor': 'أحمد محمد',
      'bookingsCount': 0,
      'rating': null,
    },
    {
      'id': '4',
      'unitNumber': 'D-101',
      'type': 'جناح',
      'status': 'unavailable',
      'basePrice': 25000,
      'area': 100,
      'event': 'موسم الدمام',
      'zone': 'المنطقة الرئيسية',
      'investor': 'فهد العتيبي',
      'bookingsCount': 8,
      'rating': 4.2,
    },
    {
      'id': '5',
      'unitNumber': 'A-205',
      'type': 'كشك',
      'status': 'available',
      'basePrice': 4500,
      'area': 20,
      'event': 'معرض الرياض',
      'zone': 'المنطقة A',
      'investor': 'نورة السعيد',
      'bookingsCount': 3,
      'rating': 4.0,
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
          title: const Text('إدارة المواقع'),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: _showFilterDialog,
            ),
          ],
        ),
        body: Column(
          children: [
            // Stats Cards
            _buildStatsRow(),

            // Search and Filters
            _buildSearchSection(),

            // Listings Grid
            Expanded(
              child: _buildListingsGrid(),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _showAddListingDialog,
          icon: const Icon(Icons.add),
          label: const Text('إضافة موقع'),
        ),
      ),
    );
  }

  Widget _buildStatsRow() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              title: 'إجمالي المواقع',
              value: '156',
              icon: Icons.store,
              color: Colors.blue,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              title: 'متاح',
              value: '48',
              icon: Icons.check_circle,
              color: Colors.green,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              title: 'محجوز',
              value: '89',
              icon: Icons.event_busy,
              color: Colors.orange,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              title: 'معلق',
              value: '19',
              icon: Icons.pending,
              color: Colors.purple,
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
          const SizedBox(height: 8),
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
              fontSize: 10,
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
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'البحث عن موقع...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            onChanged: (value) => setState(() {}),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('الكل', _selectedStatus == 'الكل', () {
                  setState(() => _selectedStatus = 'الكل');
                }),
                _buildFilterChip('متاح', _selectedStatus == 'متاح', () {
                  setState(() => _selectedStatus = 'متاح');
                }),
                _buildFilterChip('محجوز', _selectedStatus == 'محجوز', () {
                  setState(() => _selectedStatus = 'محجوز');
                }),
                _buildFilterChip('معلق', _selectedStatus == 'معلق', () {
                  setState(() => _selectedStatus = 'معلق');
                }),
                _buildFilterChip('غير متاح', _selectedStatus == 'غير متاح', () {
                  setState(() => _selectedStatus = 'غير متاح');
                }),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.primary.withValues(alpha: 0.2),
        checkmarkColor: AppColors.primary,
        labelStyle: TextStyle(
          color: isSelected ? AppColors.primary : AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildListingsGrid() {
    final filteredListings = _getFilteredListings();

    if (filteredListings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.store_mall_directory, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'لا توجد مواقع',
              style: TextStyle(
                fontSize: 18,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: filteredListings.length,
      itemBuilder: (context, index) {
        return _buildListingCard(filteredListings[index]);
      },
    );
  }

  Widget _buildListingCard(Map<String, dynamic> listing) {
    final statusInfo = _getStatusInfo(listing['status'] as String);

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => _showListingDetails(listing),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      listing['unitNumber'] as String,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, size: 20),
                    onSelected: (value) => _handleListingAction(value, listing),
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'edit', child: Text('تعديل')),
                      const PopupMenuItem(value: 'view', child: Text('عرض التفاصيل')),
                      const PopupMenuItem(value: 'status', child: Text('تغيير الحالة')),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('حذف', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Type & Status
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      listing['type'] as String,
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: statusInfo['color'].withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      statusInfo['label'],
                      style: TextStyle(
                        fontSize: 11,
                        color: statusInfo['color'],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Price
              Text(
                '${listing['basePrice']} ر.س',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 4),

              // Area
              Text(
                '${listing['area']} م²',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),

              // Event & Zone
              Text(
                listing['event'] as String,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                listing['zone'] as String,
                style: TextStyle(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                ),
              ),

              // Rating
              if (listing['rating'] != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star, size: 14, color: Colors.amber),
                    const SizedBox(width: 2),
                    Text(
                      '${listing['rating']}',
                      style: const TextStyle(fontSize: 11),
                    ),
                    Text(
                      ' (${listing['bookingsCount']} حجز)',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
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

  Map<String, dynamic> _getStatusInfo(String status) {
    switch (status) {
      case 'available':
        return {'label': 'متاح', 'color': Colors.green};
      case 'booked':
        return {'label': 'محجوز', 'color': Colors.orange};
      case 'pending':
        return {'label': 'معلق', 'color': Colors.purple};
      case 'unavailable':
        return {'label': 'غير متاح', 'color': Colors.red};
      default:
        return {'label': status, 'color': Colors.grey};
    }
  }

  List<Map<String, dynamic>> _getFilteredListings() {
    return _listings.where((listing) {
      // Search filter
      if (_searchController.text.isNotEmpty) {
        final searchLower = _searchController.text.toLowerCase();
        final unitNumber = (listing['unitNumber'] as String).toLowerCase();
        final event = (listing['event'] as String).toLowerCase();
        final investor = (listing['investor'] as String).toLowerCase();
        if (!unitNumber.contains(searchLower) &&
            !event.contains(searchLower) &&
            !investor.contains(searchLower)) {
          return false;
        }
      }

      // Status filter
      if (_selectedStatus != 'الكل') {
        final statusMap = {
          'متاح': 'available',
          'محجوز': 'booked',
          'معلق': 'pending',
          'غير متاح': 'unavailable',
        };
        if (listing['status'] != statusMap[_selectedStatus]) {
          return false;
        }
      }

      // Event filter
      if (_selectedEvent != 'الكل' && listing['event'] != _selectedEvent) {
        return false;
      }

      return true;
    }).toList();
  }

  void _handleListingAction(String action, Map<String, dynamic> listing) {
    switch (action) {
      case 'edit':
        _showEditListingDialog(listing);
        break;
      case 'view':
        _showListingDetails(listing);
        break;
      case 'status':
        _showStatusChangeDialog(listing);
        break;
      case 'delete':
        _showDeleteConfirmation(listing);
        break;
    }
  }

  void _showListingDetails(Map<String, dynamic> listing) {
    final statusInfo = _getStatusInfo(listing['status'] as String);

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
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.store,
                          color: AppColors.primary,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              listing['unitNumber'] as String,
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
                                  listing['type'] as String,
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

                  // Details
                  _buildDetailSection('معلومات الموقع', [
                    _buildDetailItem('الفعالية', listing['event'] as String),
                    _buildDetailItem('المنطقة', listing['zone'] as String),
                    _buildDetailItem('المساحة', '${listing['area']} م²'),
                    _buildDetailItem('السعر الأساسي', '${listing['basePrice']} ر.س'),
                  ]),

                  _buildDetailSection('معلومات المستثمر', [
                    _buildDetailItem('المستثمر', listing['investor'] as String),
                    _buildDetailItem('عدد الحجوزات', '${listing['bookingsCount']}'),
                    _buildDetailItem(
                      'التقييم',
                      listing['rating'] != null ? '${listing['rating']} / 5' : 'لا يوجد',
                    ),
                  ]),

                  const SizedBox(height: 24),

                  // Actions
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            _showEditListingDialog(listing);
                          },
                          icon: const Icon(Icons.edit),
                          label: const Text('تعديل'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            _showStatusChangeDialog(listing);
                          },
                          icon: const Icon(Icons.sync),
                          label: const Text('تغيير الحالة'),
                        ),
                      ),
                    ],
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
          child: Column(children: items),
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

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تصفية المواقع'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: _selectedEvent,
                decoration: const InputDecoration(
                  labelText: 'الفعالية',
                  border: OutlineInputBorder(),
                ),
                items: _events.map((event) {
                  return DropdownMenuItem(value: event, child: Text(event));
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedEvent = value!);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  _selectedStatus = 'الكل';
                  _selectedEvent = 'الكل';
                });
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

  void _showAddListingDialog() {
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('إضافة موقع جديد'),
          content: const SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  decoration: InputDecoration(
                    labelText: 'رقم الوحدة',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 16),
                TextField(
                  decoration: InputDecoration(
                    labelText: 'النوع',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 16),
                TextField(
                  decoration: InputDecoration(
                    labelText: 'السعر الأساسي',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                SizedBox(height: 16),
                TextField(
                  decoration: InputDecoration(
                    labelText: 'المساحة (م²)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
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
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم إضافة الموقع بنجاح'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
              child: const Text('إضافة'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditListingDialog(Map<String, dynamic> listing) {
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text('تعديل ${listing['unitNumber']}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: listing['unitNumber'] as String,
                  decoration: const InputDecoration(
                    labelText: 'رقم الوحدة',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: listing['type'] as String,
                  decoration: const InputDecoration(
                    labelText: 'النوع',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: '${listing['basePrice']}',
                  decoration: const InputDecoration(
                    labelText: 'السعر الأساسي',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: '${listing['area']}',
                  decoration: const InputDecoration(
                    labelText: 'المساحة (م²)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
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
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم تحديث الموقع بنجاح'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  void _showStatusChangeDialog(Map<String, dynamic> listing) {
    String newStatus = listing['status'] as String;

    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('تغيير حالة الموقع'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildStatusOption(
                    'متاح',
                    'available',
                    Colors.green,
                    newStatus,
                    (value) => setDialogState(() => newStatus = value),
                  ),
                  _buildStatusOption(
                    'محجوز',
                    'booked',
                    Colors.orange,
                    newStatus,
                    (value) => setDialogState(() => newStatus = value),
                  ),
                  _buildStatusOption(
                    'معلق',
                    'pending',
                    Colors.purple,
                    newStatus,
                    (value) => setDialogState(() => newStatus = value),
                  ),
                  _buildStatusOption(
                    'غير متاح',
                    'unavailable',
                    Colors.red,
                    newStatus,
                    (value) => setDialogState(() => newStatus = value),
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
                    Navigator.pop(context);
                    setState(() {
                      listing['status'] = newStatus;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تم تغيير الحالة بنجاح'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  },
                  child: const Text('تأكيد'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatusOption(
    String label,
    String value,
    Color color,
    String currentValue,
    Function(String) onChanged,
  ) {
    return RadioListTile<String>(
      title: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
      value: value,
      groupValue: currentValue,
      onChanged: (v) => onChanged(v!),
      contentPadding: EdgeInsets.zero,
    );
  }

  void _showDeleteConfirmation(Map<String, dynamic> listing) {
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('حذف الموقع'),
          content: Text(
            'هل أنت متأكد من حذف الموقع "${listing['unitNumber']}"؟\nهذا الإجراء لا يمكن التراجع عنه.',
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
                  _listings.removeWhere((l) => l['id'] == listing['id']);
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم حذف الموقع'),
                    backgroundColor: AppColors.error,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
              ),
              child: const Text('حذف'),
            ),
          ],
        ),
      ),
    );
  }
}
