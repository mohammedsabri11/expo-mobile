import 'package:equatable/equatable.dart';

class ZoneModel extends Equatable {
  final String id;
  final String eventId;
  final String nameAr;
  final String? nameEn;
  final String? descriptionAr;
  final String? descriptionEn;
  final String zoneType;
  final String? colorHex;
  final int? listingsCount;
  final int? availableListingsCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ZoneModel({
    required this.id,
    required this.eventId,
    required this.nameAr,
    this.nameEn,
    this.descriptionAr,
    this.descriptionEn,
    required this.zoneType,
    this.colorHex,
    this.listingsCount,
    this.availableListingsCount,
    this.createdAt,
    this.updatedAt,
  });

  factory ZoneModel.fromJson(Map<String, dynamic> json) {
    return ZoneModel(
      id: json['id']?.toString() ?? '',
      eventId: json['eventId']?.toString() ?? json['event_id']?.toString() ?? '',
      nameAr: json['nameAr'] ?? json['name_ar'] ?? '',
      nameEn: json['nameEn'] ?? json['name_en'],
      descriptionAr: json['descriptionAr'] ?? json['description_ar'],
      descriptionEn: json['descriptionEn'] ?? json['description_en'],
      zoneType: json['zoneType'] ?? json['zone_type'] ?? 'general',
      colorHex: json['colorHex'] ?? json['color_hex'],
      listingsCount: json['listingsCount'] ?? json['listings_count'],
      availableListingsCount: json['availableListingsCount'] ?? json['available_listings_count'],
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'eventId': eventId,
      'nameAr': nameAr,
      'nameEn': nameEn,
      'descriptionAr': descriptionAr,
      'descriptionEn': descriptionEn,
      'zoneType': zoneType,
      'colorHex': colorHex,
      'listingsCount': listingsCount,
      'availableListingsCount': availableListingsCount,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  String get displayName => nameAr;

  String get zoneTypeLabel {
    switch (zoneType) {
      case 'food_court':
        return 'منطقة المطاعم';
      case 'retail':
        return 'المنطقة التجارية';
      case 'entertainment':
        return 'المنطقة الترفيهية';
      case 'services':
        return 'منطقة الخدمات';
      default:
        return 'منطقة عامة';
    }
  }

  @override
  List<Object?> get props => [
        id,
        eventId,
        nameAr,
        nameEn,
        descriptionAr,
        descriptionEn,
        zoneType,
        colorHex,
        listingsCount,
        availableListingsCount,
        createdAt,
        updatedAt,
      ];
}
