import 'package:equatable/equatable.dart';

class EventModel extends Equatable {
  final String id;
  final String nameAr;
  final String? nameEn;
  final String? descriptionAr;
  final String? descriptionEn;
  final String? imageUrl;
  final String? location;
  final DateTime? startDate;
  final DateTime? endDate;
  final String status;
  final List<String>? maps;
  final int? zonesCount;
  final int? listingsCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const EventModel({
    required this.id,
    required this.nameAr,
    this.nameEn,
    this.descriptionAr,
    this.descriptionEn,
    this.imageUrl,
    this.location,
    this.startDate,
    this.endDate,
    this.status = 'active',
    this.maps,
    this.zonesCount,
    this.listingsCount,
    this.createdAt,
    this.updatedAt,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id']?.toString() ?? '',
      nameAr: json['nameAr'] ?? json['name_ar'] ?? '',
      nameEn: json['nameEn'] ?? json['name_en'],
      descriptionAr: json['descriptionAr'] ?? json['description_ar'],
      descriptionEn: json['descriptionEn'] ?? json['description_en'],
      imageUrl: json['imageUrl'] ?? json['image_url'],
      location: json['location'],
      startDate: json['startDate'] != null
          ? DateTime.tryParse(json['startDate'])
          : json['start_date'] != null
              ? DateTime.tryParse(json['start_date'])
              : null,
      endDate: json['endDate'] != null
          ? DateTime.tryParse(json['endDate'])
          : json['end_date'] != null
              ? DateTime.tryParse(json['end_date'])
              : null,
      status: json['status'] ?? 'active',
      maps: json['maps'] != null ? List<String>.from(json['maps']) : null,
      zonesCount: json['zonesCount'] ?? json['zones_count'],
      listingsCount: json['listingsCount'] ?? json['listings_count'],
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
      'nameAr': nameAr,
      'nameEn': nameEn,
      'descriptionAr': descriptionAr,
      'descriptionEn': descriptionEn,
      'imageUrl': imageUrl,
      'location': location,
      'startDate': startDate?.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'status': status,
      'maps': maps,
      'zonesCount': zonesCount,
      'listingsCount': listingsCount,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  String get displayName => nameAr;
  String get displayDescription => descriptionAr ?? '';

  bool get isActive => status == 'active';

  @override
  List<Object?> get props => [
        id,
        nameAr,
        nameEn,
        descriptionAr,
        descriptionEn,
        imageUrl,
        location,
        startDate,
        endDate,
        status,
        maps,
        zonesCount,
        listingsCount,
        createdAt,
        updatedAt,
      ];
}
