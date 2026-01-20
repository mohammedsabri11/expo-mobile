import 'package:equatable/equatable.dart';

class ListingModel extends Equatable {
  final String id;
  final String zoneId;
  final String? eventId;
  final String unitNumber;
  final String? nameAr;
  final String? nameEn;
  final String? descriptionAr;
  final String? descriptionEn;
  final double basePrice;
  final double? area;
  final List<String>? amenities;
  final List<String>? images;
  final String status;
  final String? zoneName;
  final String? eventName;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  // New fields for featured and investor features
  final bool isFeatured;
  final double? featuredPrice;
  final DateTime? featuredUntil;
  final String? investorId;
  final String? investorName;
  final double? rating;
  final int? viewsCount;
  final int? bookingsCount;
  final double? totalRevenue;
  final double? occupancyRate;

  const ListingModel({
    required this.id,
    required this.zoneId,
    this.eventId,
    required this.unitNumber,
    this.nameAr,
    this.nameEn,
    this.descriptionAr,
    this.descriptionEn,
    required this.basePrice,
    this.area,
    this.amenities,
    this.images,
    this.status = 'available',
    this.zoneName,
    this.eventName,
    this.createdAt,
    this.updatedAt,
    this.isFeatured = false,
    this.featuredPrice,
    this.featuredUntil,
    this.investorId,
    this.investorName,
    this.rating,
    this.viewsCount,
    this.bookingsCount,
    this.totalRevenue,
    this.occupancyRate,
  });

  factory ListingModel.fromJson(Map<String, dynamic> json) {
    // Extract eventId from nested zone -> map -> event if available
    String? eventId = json['eventId']?.toString() ?? json['event_id']?.toString();
    if (eventId == null && json['zone'] != null) {
      final zone = json['zone'];
      if (zone['map'] != null && zone['map']['event'] != null) {
        eventId = zone['map']['event']['id']?.toString();
      }
    }

    // Extract zone/event names from nested objects
    String? zoneName = json['zoneName'] ?? json['zone_name'];
    if (zoneName == null && json['zone'] != null) {
      zoneName = json['zone']['nameAr'] ?? json['zone']['name_ar'];
    }

    String? eventName = json['eventName'] ?? json['event_name'];
    if (eventName == null && json['zone']?['map']?['event'] != null) {
      eventName = json['zone']['map']['event']['nameAr'] ?? json['zone']['map']['event']['name_ar'];
    }

    // Extract images from ListingImage objects
    List<String>? images;
    if (json['images'] != null) {
      if (json['images'] is List && json['images'].isNotEmpty) {
        if (json['images'][0] is String) {
          images = List<String>.from(json['images']);
        } else if (json['images'][0] is Map) {
          images = (json['images'] as List).map((img) => img['imageUrl']?.toString() ?? img['image_url']?.toString() ?? '').toList().cast<String>();
        }
      }
    }

    return ListingModel(
      id: json['id']?.toString() ?? '',
      zoneId: json['zoneId']?.toString() ?? json['zone_id']?.toString() ?? '',
      eventId: eventId,
      unitNumber: json['unitNumber'] ?? json['unit_number'] ?? '',
      nameAr: json['titleAr'] ?? json['title_ar'] ?? json['nameAr'] ?? json['name_ar'],
      nameEn: json['titleEn'] ?? json['title_en'] ?? json['nameEn'] ?? json['name_en'],
      descriptionAr: json['descriptionAr'] ?? json['description_ar'],
      descriptionEn: json['descriptionEn'] ?? json['description_en'],
      basePrice: (json['basePrice'] ?? json['base_price'] ?? 0).toDouble(),
      area: json['areaSqm'] != null ? (json['areaSqm'] as num).toDouble() : json['area'] != null ? (json['area'] as num).toDouble() : null,
      amenities: json['amenities'] != null
          ? List<String>.from(json['amenities'])
          : null,
      images: images,
      status: json['status'] ?? 'available',
      zoneName: zoneName,
      eventName: eventName,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'])
          : null,
      isFeatured: json['isFeatured'] ?? json['is_featured'] ?? false,
      featuredPrice: json['featuredPrice'] != null
          ? (json['featuredPrice'] as num).toDouble()
          : json['featured_price'] != null
              ? (json['featured_price'] as num).toDouble()
              : null,
      featuredUntil: json['featuredUntil'] != null
          ? DateTime.tryParse(json['featuredUntil'])
          : json['featured_until'] != null
              ? DateTime.tryParse(json['featured_until'])
              : null,
      investorId: json['investorId']?.toString() ?? json['investor_id']?.toString(),
      investorName: json['investorName'] ?? json['investor_name'] ?? json['investor']?['fullNameAr'],
      rating: json['rating'] != null ? (json['rating'] as num).toDouble() : null,
      viewsCount: json['viewsCount'] ?? json['views_count'],
      bookingsCount: json['bookingsCount'] ?? json['bookings_count'],
      totalRevenue: json['totalRevenue'] != null
          ? (json['totalRevenue'] as num).toDouble()
          : json['total_revenue'] != null
              ? (json['total_revenue'] as num).toDouble()
              : null,
      occupancyRate: json['occupancyRate'] != null
          ? (json['occupancyRate'] as num).toDouble()
          : json['occupancy_rate'] != null
              ? (json['occupancy_rate'] as num).toDouble()
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'zoneId': zoneId,
      'eventId': eventId,
      'unitNumber': unitNumber,
      'nameAr': nameAr,
      'nameEn': nameEn,
      'descriptionAr': descriptionAr,
      'descriptionEn': descriptionEn,
      'basePrice': basePrice,
      'area': area,
      'amenities': amenities,
      'images': images,
      'status': status,
      'zoneName': zoneName,
      'eventName': eventName,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'isFeatured': isFeatured,
      'featuredPrice': featuredPrice,
      'featuredUntil': featuredUntil?.toIso8601String(),
      'investorId': investorId,
      'investorName': investorName,
      'rating': rating,
      'viewsCount': viewsCount,
      'bookingsCount': bookingsCount,
      'totalRevenue': totalRevenue,
      'occupancyRate': occupancyRate,
    };
  }

  String get displayName => nameAr ?? 'موقع $unitNumber';
  String get displayDescription => descriptionAr ?? '';

  bool get isAvailable => status == 'available';

  String get formattedPrice {
    final priceInt = basePrice.toInt();
    if (priceInt >= 1000) {
      return '${(priceInt / 1000).toStringAsFixed(priceInt % 1000 == 0 ? 0 : 1)}K';
    }
    return priceInt.toString();
  }

  String get amenitiesText {
    if (amenities == null || amenities!.isEmpty) return '';
    return amenities!.map((a) => _getAmenityLabel(a)).join(' - ');
  }

  String _getAmenityLabel(String amenity) {
    switch (amenity.toLowerCase()) {
      case 'wifi':
        return 'واي فاي';
      case 'electricity':
      case 'power':
        return 'كهرباء';
      case 'water':
        return 'مياه';
      case 'ac':
      case 'air_conditioning':
        return 'تكييف';
      case 'storage':
        return 'مستودع';
      case 'parking':
        return 'موقف';
      default:
        return amenity;
    }
  }

  @override
  List<Object?> get props => [
        id,
        zoneId,
        eventId,
        unitNumber,
        nameAr,
        nameEn,
        descriptionAr,
        descriptionEn,
        basePrice,
        area,
        amenities,
        images,
        status,
        zoneName,
        eventName,
        createdAt,
        updatedAt,
        isFeatured,
        featuredPrice,
        featuredUntil,
        investorId,
        investorName,
        rating,
        viewsCount,
        bookingsCount,
        totalRevenue,
        occupancyRate,
      ];
}
