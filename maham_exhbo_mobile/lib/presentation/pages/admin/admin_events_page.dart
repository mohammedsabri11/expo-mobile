import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/config/app_theme.dart';

class AdminEventsPage extends StatefulWidget {
  const AdminEventsPage({super.key});

  @override
  State<AdminEventsPage> createState() => _AdminEventsPageState();
}

class _AdminEventsPageState extends State<AdminEventsPage> {
  String _selectedStatus = 'all';
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> _events = [
    {
      'id': '1',
      'nameAr': 'موسم الرياض 2024',
      'nameEn': 'Riyadh Season 2024',
      'location': 'الرياض',
      'startDate': '2024-10-15',
      'endDate': '2025-03-15',
      'status': 'active',
      'zones': 12,
      'listings': 150,
      'bookings': 89,
      'image': 'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=800',
      'description': 'أكبر موسم ترفيهي في المملكة العربية السعودية',
    },
    {
      'id': '2',
      'nameAr': 'معرض جدة الدولي للكتاب',
      'nameEn': 'Jeddah Book Fair',
      'location': 'جدة',
      'startDate': '2024-12-01',
      'endDate': '2024-12-15',
      'status': 'active',
      'zones': 8,
      'listings': 75,
      'bookings': 42,
      'image': 'https://images.unsplash.com/photo-1481627834876-b7833e8f5570?w=800',
      'description': 'معرض الكتاب الدولي السنوي',
    },
    {
      'id': '3',
      'nameAr': 'مهرجان البحر الأحمر',
      'nameEn': 'Red Sea Festival',
      'location': 'جدة',
      'startDate': '2024-11-28',
      'endDate': '2024-12-07',
      'status': 'draft',
      'zones': 5,
      'listings': 30,
      'bookings': 0,
      'image': 'https://images.unsplash.com/photo-1478720568477-152d9b164e26?w=800',
      'description': 'مهرجان سينمائي دولي',
    },
    {
      'id': '4',
      'nameAr': 'معرض الرياض للسيارات',
      'nameEn': 'Riyadh Auto Show',
      'location': 'الرياض',
      'startDate': '2024-06-01',
      'endDate': '2024-06-10',
      'status': 'completed',
      'zones': 10,
      'listings': 100,
      'bookings': 95,
      'image': 'https://images.unsplash.com/photo-1492144534655-ae79c964c9d7?w=800',
      'description': 'أكبر معرض للسيارات في المنطقة',
    },
    {
      'id': '5',
      'nameAr': 'مهرجان الطعام العالمي',
      'nameEn': 'World Food Festival',
      'location': 'الدمام',
      'startDate': '2024-09-01',
      'endDate': '2024-09-15',
      'status': 'completed',
      'zones': 6,
      'listings': 80,
      'bookings': 72,
      'image': 'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?w=800',
      'description': 'تجربة طعام من حول العالم',
    },
  ];

  List<Map<String, dynamic>> get _filteredEvents {
    var events = _events;

    if (_selectedStatus != 'all') {
      events = events.where((e) => e['status'] == _selectedStatus).toList();
    }

    if (_searchController.text.isNotEmpty) {
      final query = _searchController.text.toLowerCase();
      events = events.where((e) =>
        (e['nameAr'] as String).toLowerCase().contains(query) ||
        (e['nameEn'] as String).toLowerCase().contains(query) ||
        (e['location'] as String).toLowerCase().contains(query)
      ).toList();
    }

    return events;
  }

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
        backgroundColor: AppColors.background,
        appBar: _buildAppBar(),
        body: Column(
          children: [
            _buildSearchBar(),
            _buildFilterChips(),
            Expanded(
              child: _filteredEvents.isEmpty
                  ? _buildEmptyState()
                  : _buildEventsList(),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showCreateEventDialog(),
          backgroundColor: AppColors.primary,
          icon: const Icon(Icons.add_rounded),
          label: Text(
            'فعالية جديدة',
            style: GoogleFonts.tajawal(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      title: Text(
        'إدارة الفعاليات',
        style: GoogleFonts.tajawal(
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),
      centerTitle: true,
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.arrow_back_ios_rounded, size: 18),
        ),
        onPressed: () => context.go('/admin'),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (_) => setState(() {}),
        style: GoogleFonts.tajawal(),
        decoration: InputDecoration(
          hintText: 'البحث عن فعالية...',
          hintStyle: GoogleFonts.tajawal(color: AppColors.textHint),
          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _buildFilterChip('all', 'الكل', Icons.apps_rounded),
          const SizedBox(width: 10),
          _buildFilterChip('active', 'نشطة', Icons.play_circle_rounded),
          const SizedBox(width: 10),
          _buildFilterChip('draft', 'مسودة', Icons.edit_note_rounded),
          const SizedBox(width: 10),
          _buildFilterChip('completed', 'منتهية', Icons.check_circle_rounded),
          const SizedBox(width: 10),
          _buildFilterChip('cancelled', 'ملغاة', Icons.cancel_rounded),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String value, String label, IconData icon) {
    final isSelected = _selectedStatus == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedStatus = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? Colors.white : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.tajawal(
                color: isSelected ? Colors.white : AppColors.textPrimary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventsList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _filteredEvents.length,
      itemBuilder: (context, index) {
        return _buildEventCard(_filteredEvents[index]);
      },
    );
  }

  Widget _buildEventCard(Map<String, dynamic> event) {
    final statusInfo = _getStatusInfo(event['status']);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Header
            Stack(
              children: [
                CachedNetworkImage(
                  imageUrl: event['image'],
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 160,
                    color: AppColors.background,
                    child: const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    height: 160,
                    color: AppColors.primary.withValues(alpha: 0.1),
                    child: const Icon(
                      Icons.event_rounded,
                      size: 50,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                // Gradient Overlay
                Container(
                  height: 160,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.7),
                      ],
                    ),
                  ),
                ),
                // Status Badge
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusInfo['color'],
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: (statusInfo['color'] as Color).withValues(alpha: 0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          statusInfo['icon'],
                          color: Colors.white,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          statusInfo['label'],
                          style: GoogleFonts.tajawal(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Title on Image
                Positioned(
                  bottom: 12,
                  right: 16,
                  left: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event['nameAr'],
                        style: GoogleFonts.tajawal(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            color: Colors.white70,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            event['location'],
                            style: GoogleFonts.tajawal(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Menu Button
                Positioned(
                  top: 12,
                  left: 12,
                  child: Material(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(10),
                    child: PopupMenuButton<String>(
                      icon: const Icon(Icons.more_horiz_rounded, size: 20),
                      onSelected: (value) => _handleEventAction(event, value),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      itemBuilder: (context) => [
                        _buildPopupItem('edit', Icons.edit_rounded, 'تعديل'),
                        _buildPopupItem('zones', Icons.map_rounded, 'إدارة المناطق'),
                        _buildPopupItem('listings', Icons.store_rounded, 'عرض المواقع'),
                        _buildPopupItem('bookings', Icons.calendar_month_rounded, 'عرض الحجوزات'),
                        const PopupMenuDivider(),
                        _buildPopupItem('duplicate', Icons.copy_rounded, 'نسخ'),
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              const Icon(Icons.delete_rounded, color: AppColors.error, size: 20),
                              const SizedBox(width: 12),
                              Text(
                                'حذف',
                                style: GoogleFonts.tajawal(color: AppColors.error),
                              ),
                            ],
                          ),
                        ),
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
                  // Date
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 16,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${event['startDate']} - ${event['endDate']}',
                          style: GoogleFonts.tajawal(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Stats Row
                  Row(
                    children: [
                      _buildEventStat(
                        Icons.grid_view_rounded,
                        '${event['zones']}',
                        'مناطق',
                        const Color(0xFF4CAF50),
                      ),
                      const SizedBox(width: 12),
                      _buildEventStat(
                        Icons.store_rounded,
                        '${event['listings']}',
                        'مواقع',
                        const Color(0xFF2196F3),
                      ),
                      const SizedBox(width: 12),
                      _buildEventStat(
                        Icons.calendar_month_rounded,
                        '${event['bookings']}',
                        'حجوزات',
                        const Color(0xFFFF9800),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.edit_rounded, size: 18),
                          label: Text(
                            'تعديل',
                            style: GoogleFonts.tajawal(fontWeight: FontWeight.w600),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.visibility_rounded, size: 18),
                          label: Text(
                            'عرض التفاصيل',
                            style: GoogleFonts.tajawal(fontWeight: FontWeight.w600),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventStat(IconData icon, String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(
              value,
              style: GoogleFonts.tajawal(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.tajawal(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<String> _buildPopupItem(String value, IconData icon, String label) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 20),
          const SizedBox(width: 12),
          Text(label, style: GoogleFonts.tajawal()),
        ],
      ),
    );
  }

  Map<String, dynamic> _getStatusInfo(String status) {
    switch (status) {
      case 'active':
        return {
          'label': 'نشطة',
          'color': const Color(0xFF4CAF50),
          'icon': Icons.play_circle_rounded,
        };
      case 'draft':
        return {
          'label': 'مسودة',
          'color': const Color(0xFFFF9800),
          'icon': Icons.edit_note_rounded,
        };
      case 'completed':
        return {
          'label': 'منتهية',
          'color': const Color(0xFF2196F3),
          'icon': Icons.check_circle_rounded,
        };
      case 'cancelled':
        return {
          'label': 'ملغاة',
          'color': const Color(0xFFF44336),
          'icon': Icons.cancel_rounded,
        };
      default:
        return {
          'label': status,
          'color': Colors.grey,
          'icon': Icons.info_rounded,
        };
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.event_busy_rounded,
              size: 50,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'لا توجد فعاليات',
            style: GoogleFonts.tajawal(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'قم بإنشاء فعالية جديدة للبدء',
            style: GoogleFonts.tajawal(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  void _handleEventAction(Map<String, dynamic> event, String action) {
    switch (action) {
      case 'delete':
        _showDeleteDialog(event);
        break;
      case 'edit':
        // Navigate to edit
        break;
    }
  }

  void _showCreateEventDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: DraggableScrollableSheet(
            initialChildSize: 0.9,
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
                      'إنشاء فعالية جديدة',
                      style: GoogleFonts.tajawal(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildTextField('اسم الفعالية بالعربية', Icons.event_rounded),
                    const SizedBox(height: 16),
                    _buildTextField('اسم الفعالية بالإنجليزية', Icons.translate_rounded, isLtr: true),
                    const SizedBox(height: 16),
                    _buildTextField('الموقع', Icons.location_on_rounded),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _buildTextField('تاريخ البداية', Icons.calendar_today_rounded)),
                        const SizedBox(width: 16),
                        Expanded(child: _buildTextField('تاريخ النهاية', Icons.event_rounded)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildTextField('الوصف', Icons.description_rounded, maxLines: 3),
                    const SizedBox(height: 24),

                    // Image Upload Placeholder
                    Container(
                      height: 150,
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.border,
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.cloud_upload_rounded,
                              size: 40,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'اضغط لإضافة صورة الفعالية',
                              style: GoogleFonts.tajawal(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'إلغاء',
                              style: GoogleFonts.tajawal(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(context),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'إنشاء',
                              style: GoogleFonts.tajawal(fontWeight: FontWeight.w600),
                            ),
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
      ),
    );
  }

  Widget _buildTextField(String label, IconData icon, {bool isLtr = false, int maxLines = 1}) {
    return TextField(
      textDirection: isLtr ? TextDirection.ltr : TextDirection.rtl,
      maxLines: maxLines,
      style: GoogleFonts.tajawal(),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.tajawal(),
        prefixIcon: Icon(icon, color: AppColors.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        filled: true,
        fillColor: AppColors.background,
      ),
    );
  }

  void _showDeleteDialog(Map<String, dynamic> event) {
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.delete_rounded,
                  color: AppColors.error,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'حذف الفعالية',
                style: GoogleFonts.tajawal(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Text(
            'هل أنت متأكد من رغبتك في حذف "${event['nameAr']}"؟',
            style: GoogleFonts.tajawal(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('إلغاء', style: GoogleFonts.tajawal()),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'حذف',
                style: GoogleFonts.tajawal(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
