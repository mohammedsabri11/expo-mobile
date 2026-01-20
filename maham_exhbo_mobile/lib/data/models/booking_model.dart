import 'package:equatable/equatable.dart';
import 'listing_model.dart';

class BookingModel extends Equatable {
  final String id;
  final String userId;
  final String listingId;
  final DateTime startDate;
  final DateTime endDate;
  final double totalPrice;
  final String status;
  final String? notes;
  final String? rejectionReason;
  final ListingModel? listing;
  final String? listingName;
  final String? eventName;
  final String? paymentId;
  final DateTime? paidAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const BookingModel({
    required this.id,
    required this.userId,
    required this.listingId,
    required this.startDate,
    required this.endDate,
    required this.totalPrice,
    this.status = 'pending',
    this.notes,
    this.rejectionReason,
    this.listing,
    this.listingName,
    this.eventName,
    this.paymentId,
    this.paidAt,
    this.createdAt,
    this.updatedAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    // Extract listing name and event name from nested objects
    String? listingName = json['listingName'] ?? json['listing_name'];
    String? eventName = json['eventName'] ?? json['event_name'];

    if (json['listing'] != null) {
      listingName ??= json['listing']['unitNumber'] ?? json['listing']['unit_number'];
      if (json['listing']['zone']?['map']?['event'] != null) {
        eventName ??= json['listing']['zone']['map']['event']['nameAr'];
      }
    }

    return BookingModel(
      id: json['id']?.toString() ?? '',
      userId: json['tenantId']?.toString() ?? json['tenant_id']?.toString() ?? json['userId']?.toString() ?? json['user_id']?.toString() ?? '',
      listingId: json['listingId']?.toString() ?? json['listing_id']?.toString() ?? '',
      startDate: DateTime.parse(json['startDate'] ?? json['start_date']),
      endDate: DateTime.parse(json['endDate'] ?? json['end_date']),
      totalPrice: (json['totalPrice'] ?? json['total_price'] ?? 0).toDouble(),
      status: json['status'] ?? 'pending',
      notes: json['notes'],
      rejectionReason: json['rejectionReason'] ?? json['rejection_reason'],
      listing: json['listing'] != null
          ? ListingModel.fromJson(json['listing'])
          : null,
      listingName: listingName,
      eventName: eventName,
      paymentId: json['paymentId'] ?? json['payment_id'],
      paidAt: json['paidAt'] != null
          ? DateTime.tryParse(json['paidAt'])
          : json['paid_at'] != null
              ? DateTime.tryParse(json['paid_at'])
              : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'])
          : json['created_at'] != null
              ? DateTime.tryParse(json['created_at'])
              : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'])
          : json['updated_at'] != null
              ? DateTime.tryParse(json['updated_at'])
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'listingId': listingId,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'totalPrice': totalPrice,
      'status': status,
      'notes': notes,
      'rejectionReason': rejectionReason,
      'listing': listing?.toJson(),
      'listingName': listingName,
      'eventName': eventName,
      'paymentId': paymentId,
      'paidAt': paidAt?.toIso8601String(),
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  String get statusLabel {
    switch (status) {
      case 'pending':
        return 'قيد المراجعة';
      case 'approved':
        return 'تمت الموافقة';
      case 'rejected':
        return 'مرفوض';
      case 'paid':
        return 'مدفوع';
      case 'cancelled':
        return 'ملغي';
      case 'completed':
        return 'مكتمل';
      default:
        return status;
    }
  }

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
  bool get isPaid => status == 'paid';
  bool get canPay => status == 'approved';

  String get formattedPrice {
    final priceInt = totalPrice.toInt();
    return priceInt.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        listingId,
        startDate,
        endDate,
        totalPrice,
        status,
        notes,
        rejectionReason,
        listing,
        listingName,
        eventName,
        paymentId,
        paidAt,
        createdAt,
        updatedAt,
      ];
}
