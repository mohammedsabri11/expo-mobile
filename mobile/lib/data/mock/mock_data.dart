import '../models/models.dart';

/// Mock data for demo/testing purposes
/// Contains sample events, zones, listings, and bookings with demo images
class MockData {
  // Demo image URLs from Unsplash (free to use)
  static const eventImages = [
    'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=800', // Conference
    'https://images.unsplash.com/photo-1492684223066-81342ee5ff30?w=800', // Festival
    'https://images.unsplash.com/photo-1505236858219-8359eb29e329?w=800', // Exhibition
    'https://images.unsplash.com/photo-1464366400600-7168b8af9bc3?w=800', // Event hall
    'https://images.unsplash.com/photo-1531058020387-3be344556be6?w=800', // Trade show
  ];

  static const listingImages = [
    'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=800', // Shop
    'https://images.unsplash.com/photo-1528698827591-e19ccd7bc23d?w=800', // Retail
    'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=800', // Restaurant
    'https://images.unsplash.com/photo-1556742049-0cfed4f6a45d?w=800', // Store
    'https://images.unsplash.com/photo-1604719312566-8912e9227c6a?w=800', // Food court
    'https://images.unsplash.com/photo-1567521464027-f127ff144326?w=800', // Booth
  ];

  static const foodImages = [
    'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800', // Restaurant
    'https://images.unsplash.com/photo-1552566626-52f8b828add9?w=800', // Cafe
    'https://images.unsplash.com/photo-1559329007-40df8a9345d8?w=800', // Food stall
    'https://images.unsplash.com/photo-1466978913421-dad2ebd01d17?w=800', // Coffee shop
  ];

  static const retailImages = [
    'https://images.unsplash.com/photo-1441984904996-e0b6ba687e04?w=800', // Clothing
    'https://images.unsplash.com/photo-1472851294608-062f824d29cc?w=800', // Shopping
    'https://images.unsplash.com/photo-1560472354-b33ff0c44a43?w=800', // Store front
  ];

  /// Get mock events
  static List<EventModel> getEvents() {
    return [
      EventModel(
        id: 'event-1',
        nameAr: 'البوليفارد وورلد',
        nameEn: 'Boulevard World',
        descriptionAr: 'وجهة ترفيهية عالمية تضم تجارب من مختلف دول العالم مع مطاعم ومتاجر وعروض حية',
        descriptionEn: 'A global entertainment destination featuring experiences from around the world',
        startDate: DateTime(2024, 10, 1),
        endDate: DateTime(2025, 3, 31),
        status: 'active',
        location: 'الرياض',
        imageUrl: eventImages[0],
        maps: ['https://maps.example.com/boulevard-world'],
        listingsCount: 250,
        zonesCount: 12,
      ),
      EventModel(
        id: 'event-2',
        nameAr: 'البوليفارد سيتي',
        nameEn: 'Boulevard City',
        descriptionAr: 'مدينة ترفيهية متكاملة تجمع بين التسوق والمطاعم والترفيه في قلب الرياض',
        descriptionEn: 'An integrated entertainment city combining shopping, dining, and entertainment',
        startDate: DateTime(2024, 9, 26),
        endDate: DateTime(2025, 2, 28),
        status: 'active',
        location: 'الرياض',
        imageUrl: eventImages[1],
        listingsCount: 150,
        zonesCount: 8,
      ),
      EventModel(
        id: 'event-3',
        nameAr: 'على خطاه',
        nameEn: 'In His Footsteps',
        descriptionAr: 'معرض تفاعلي يروي السيرة النبوية الشريفة بأحدث التقنيات والوسائل التفاعلية',
        descriptionEn: 'An interactive exhibition narrating the Prophet\'s biography with modern technology',
        startDate: DateTime(2024, 12, 5),
        endDate: DateTime(2025, 6, 30),
        status: 'active',
        location: 'المدينة المنورة',
        imageUrl: eventImages[2],
        listingsCount: 80,
        zonesCount: 5,
      ),
      EventModel(
        id: 'event-4',
        nameAr: 'معرض الكتاب',
        nameEn: 'Book Fair',
        descriptionAr: 'معرض الرياض الدولي للكتاب يجمع أهم دور النشر العربية والعالمية مع فعاليات ثقافية متنوعة',
        descriptionEn: 'Riyadh International Book Fair bringing together major publishers',
        startDate: DateTime(2025, 1, 15),
        endDate: DateTime(2025, 1, 25),
        status: 'upcoming',
        location: 'الرياض',
        imageUrl: eventImages[3],
        listingsCount: 200,
        zonesCount: 10,
      ),
    ];
  }

  /// Get mock zones for an event
  static List<ZoneModel> getZones(String eventId) {
    return [
      ZoneModel(
        id: 'zone-1',
        eventId: eventId,
        nameAr: 'منطقة المطاعم',
        nameEn: 'Food Court',
        zoneType: 'food_court',
        colorHex: '#FF6B35',
        listingsCount: 25,
      ),
      ZoneModel(
        id: 'zone-2',
        eventId: eventId,
        nameAr: 'المنطقة التجارية',
        nameEn: 'Retail Zone',
        zoneType: 'retail',
        colorHex: '#4ECDC4',
        listingsCount: 40,
      ),
      ZoneModel(
        id: 'zone-3',
        eventId: eventId,
        nameAr: 'منطقة الترفيه',
        nameEn: 'Entertainment Zone',
        zoneType: 'entertainment',
        colorHex: '#9B59B6',
        listingsCount: 15,
      ),
      ZoneModel(
        id: 'zone-4',
        eventId: eventId,
        nameAr: 'منطقة الخدمات',
        nameEn: 'Services Zone',
        zoneType: 'services',
        colorHex: '#3498DB',
        listingsCount: 20,
      ),
      ZoneModel(
        id: 'zone-5',
        eventId: eventId,
        nameAr: 'المنطقة الرئيسية',
        nameEn: 'Main Zone',
        zoneType: 'main',
        colorHex: '#2ECC71',
        listingsCount: 30,
      ),
    ];
  }

  /// Get mock listings for a zone
  static List<ListingModel> getListings(String zoneId) {
    final isFood = zoneId == 'zone-1';
    final images = isFood ? foodImages : listingImages;

    return List.generate(10, (index) {
      final id = '$zoneId-listing-${index + 1}';
      final isFeatured = index < 3; // First 3 listings are featured
      return ListingModel(
        id: id,
        zoneId: zoneId,
        unitNumber: 'U${100 + index}',
        nameAr: isFood
            ? ['مطعم الشرق', 'كافيه لاتيه', 'مشويات الريف', 'حلويات السلطان', 'عصائر طازجة', 'برجر هاوس', 'بيتزا إيطاليانو', 'شاورما الأصيل', 'آيس كريم', 'كريب ستيشن'][index]
            : ['متجر الأزياء', 'إلكترونيات', 'هدايا وتذكارات', 'مجوهرات', 'ساعات', 'نظارات', 'أحذية', 'حقائب', 'عطور', 'مستحضرات تجميل'][index],
        nameEn: isFood
            ? ['Al Sharq Restaurant', 'Latte Cafe', 'Reef Grills', 'Sultan Sweets', 'Fresh Juices', 'Burger House', 'Pizza Italiano', 'Authentic Shawarma', 'Ice Cream', 'Crepe Station'][index]
            : ['Fashion Store', 'Electronics', 'Gifts & Souvenirs', 'Jewelry', 'Watches', 'Eyewear', 'Shoes', 'Bags', 'Perfumes', 'Cosmetics'][index],
        basePrice: (5000 + (index * 1000)).toDouble(),
        area: (20 + (index * 5)).toDouble(),
        status: index < 7 ? 'available' : (index < 9 ? 'reserved' : 'occupied'),
        images: [images[index % images.length]],
        amenities: ['electricity', 'wifi', if (index % 2 == 0) 'ac', if (index % 3 == 0) 'water'],
        zoneName: isFood ? 'منطقة المطاعم' : 'المنطقة التجارية',
        eventName: 'البوليفارد وورلد',
        isFeatured: isFeatured,
        featuredPrice: isFeatured ? 500.0 : null,
        featuredUntil: isFeatured ? DateTime.now().add(const Duration(days: 30)) : null,
        investorId: 'investor-${(index % 3) + 1}',
        investorName: ['أحمد محمد', 'سارة العلي', 'محمد الخالد'][index % 3],
        rating: 3.5 + (index % 5) * 0.3,
        viewsCount: 100 + (index * 50),
        bookingsCount: index * 2,
        totalRevenue: (index * 5000).toDouble(),
        occupancyRate: 0.5 + (index % 5) * 0.1,
      );
    });
  }

  /// Get featured listings across all zones
  static List<ListingModel> getFeaturedListings() {
    final allListings = <ListingModel>[];
    for (int i = 1; i <= 5; i++) {
      allListings.addAll(getListings('zone-$i'));
    }
    return allListings.where((l) => l.isFeatured).toList();
  }

  /// Get mock bookings for user
  static List<BookingModel> getBookings() {
    return [
      BookingModel(
        id: 'booking-1',
        listingId: 'zone-1-listing-1',
        userId: 'user-1',
        startDate: DateTime(2024, 11, 1),
        endDate: DateTime(2024, 12, 31),
        totalPrice: 12000,
        status: 'paid',
        listingName: 'مطعم الشرق',
        eventName: 'البوليفارد وورلد',
      ),
      BookingModel(
        id: 'booking-2',
        listingId: 'zone-2-listing-3',
        userId: 'user-1',
        startDate: DateTime(2024, 12, 1),
        endDate: DateTime(2025, 1, 31),
        totalPrice: 14000,
        status: 'approved',
        listingName: 'هدايا وتذكارات',
        eventName: 'البوليفارد سيتي',
      ),
      BookingModel(
        id: 'booking-3',
        listingId: 'zone-1-listing-5',
        userId: 'user-1',
        startDate: DateTime(2025, 1, 15),
        endDate: DateTime(2025, 2, 15),
        totalPrice: 9000,
        status: 'pending',
        listingName: 'عصائر طازجة',
        eventName: 'معرض الكتاب',
      ),
      BookingModel(
        id: 'booking-4',
        listingId: 'zone-3-listing-2',
        userId: 'user-1',
        startDate: DateTime(2024, 10, 1),
        endDate: DateTime(2024, 10, 31),
        totalPrice: 8000,
        status: 'completed',
        listingName: 'منطقة الألعاب',
        eventName: 'البوليفارد وورلد',
      ),
      BookingModel(
        id: 'booking-5',
        listingId: 'zone-2-listing-7',
        userId: 'user-1',
        startDate: DateTime(2024, 9, 1),
        endDate: DateTime(2024, 9, 30),
        totalPrice: 11000,
        status: 'rejected',
        rejectionReason: 'الموقع محجوز مسبقاً لهذه الفترة',
        listingName: 'أحذية',
        eventName: 'على خطاه',
      ),
    ];
  }

  /// Get featured events (active and upcoming)
  static List<EventModel> getFeaturedEvents() {
    return getEvents().where((e) => e.status == 'active' || e.status == 'upcoming').take(3).toList();
  }

  /// Get listing details by ID
  static ListingModel? getListingById(String listingId) {
    // Parse zone from listing ID
    final parts = listingId.split('-');
    if (parts.length >= 2) {
      final zoneId = '${parts[0]}-${parts[1]}';
      final listings = getListings(zoneId);
      try {
        return listings.firstWhere((l) => l.id == listingId);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  /// Get event details by ID
  static EventModel? getEventById(String eventId) {
    try {
      return getEvents().firstWhere((e) => e.id == eventId);
    } catch (_) {
      return null;
    }
  }
}
