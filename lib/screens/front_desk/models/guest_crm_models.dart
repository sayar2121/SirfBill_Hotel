import '../../housekeeping/models/housekeeping_models.dart';
import 'front_desk_booking_models.dart';

class GuestCrmStats {
  final int totalGuests;
  final int vipCount;
  final int loyalCount;
  final int corporateCount;
  final double repeatGuestsPercentage;
  final int newThisMonth;

  const GuestCrmStats({
    this.totalGuests = 0,
    this.vipCount = 0,
    this.loyalCount = 0,
    this.corporateCount = 0,
    this.repeatGuestsPercentage = 0,
    this.newThisMonth = 0,
  });

  factory GuestCrmStats.fromJson(Map<String, dynamic> json) {
    return GuestCrmStats(
      totalGuests: (json['total_guests'] as num?)?.toInt() ?? 0,
      vipCount: (json['vip_count'] as num?)?.toInt() ?? 0,
      loyalCount: (json['loyal_count'] as num?)?.toInt() ?? 0,
      corporateCount: (json['corporate_count'] as num?)?.toInt() ?? 0,
      repeatGuestsPercentage: double.tryParse((json['repeat_guests_percentage'] ?? '0').toString()) ?? 0,
      newThisMonth: (json['new_this_month'] as num?)?.toInt() ?? 0,
    );
  }
}

class GuestCrmReservation {
  final String id;
  final String bookingCode;
  final String source;
  final String status;
  final String checkInDate;
  final String checkOutDate;
  final int nights;
  final double totalEstimatedCharges;
  final String paymentStatus;

  const GuestCrmReservation({
    required this.id,
    required this.bookingCode,
    this.source = 'WalkIn',
    this.status = 'Confirmed',
    this.checkInDate = '',
    this.checkOutDate = '',
    this.nights = 1,
    this.totalEstimatedCharges = 0,
    this.paymentStatus = 'Pending',
  });

  factory GuestCrmReservation.fromJson(Map<String, dynamic> json) {
    return GuestCrmReservation(
      id: json['id']?.toString() ?? '',
      bookingCode: json['booking_code']?.toString() ?? '',
      source: json['source']?.toString() ?? 'WalkIn',
      status: json['status']?.toString() ?? 'Confirmed',
      checkInDate: (json['check_in_date']?.toString() ?? '').split('T').first,
      checkOutDate: (json['check_out_date']?.toString() ?? '').split('T').first,
      nights: (json['nights'] as num?)?.toInt() ?? 1,
      totalEstimatedCharges: double.tryParse((json['total_estimated_charges'] ?? json['total_amount'] ?? '0').toString()) ?? 0,
      paymentStatus: json['payment_status']?.toString() ?? 'Pending',
    );
  }
}

class GuestCrmProfile {
  final String id;
  final String guestCode;
  final String fullName;
  final String phone;
  final String email;
  final String address;
  final String country;
  final String category;
  final String dob;
  final String gender;
  final String notes;
  final Map<String, dynamic> preferences;
  final int loyaltyPoints;
  final int totalStays;
  final double totalSpent;
  final String lastStayDate;
  final double outstandingBalance;
  final double pendingDamageDues;
  final List<DamageReportRecord> damageReports;
  final List<GuestIdDocument> idDocuments;
  final List<GuestCrmReservation> reservations;
  final String createdAt;

  const GuestCrmProfile({
    required this.id,
    this.guestCode = '',
    required this.fullName,
    this.phone = '',
    this.email = '',
    this.address = '',
    this.country = 'India',
    this.category = 'Regular',
    this.dob = '',
    this.gender = '',
    this.notes = '',
    this.preferences = const {},
    this.loyaltyPoints = 0,
    this.totalStays = 0,
    this.totalSpent = 0,
    this.lastStayDate = '',
    this.outstandingBalance = 0,
    this.pendingDamageDues = 0,
    this.damageReports = const [],
    this.idDocuments = const [],
    this.reservations = const [],
    this.createdAt = '',
  });

  factory GuestCrmProfile.fromJson(Map<String, dynamic> json) {
    final rawDocs = json['id_documents'];
    final docs = rawDocs is List
        ? rawDocs.whereType<Map<String, dynamic>>().map(GuestIdDocument.fromJson).toList()
        : const <GuestIdDocument>[];
    final rawRes = json['reservations'];
    final resList = rawRes is List
        ? rawRes.whereType<Map<String, dynamic>>().map(GuestCrmReservation.fromJson).toList()
        : const <GuestCrmReservation>[];
    final rawDmg = json['damage_reports'];
    final dmgList = rawDmg is List
        ? rawDmg.whereType<Map>().map((e) => DamageReportRecord.fromJson(Map<String, dynamic>.from(e))).toList()
        : const <DamageReportRecord>[];
    final prefs = json['preferences'] is Map<String, dynamic>
        ? json['preferences'] as Map<String, dynamic>
        : const <String, dynamic>{};

    return GuestCrmProfile(
      id: json['id']?.toString() ?? '',
      guestCode: json['guest_code']?.toString() ?? '',
      fullName: (json['full_name'] ?? json['name'] ?? 'Guest').toString(),
      phone: json['phone']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      country: (json['country']?.toString().trim().isNotEmpty == true) ? json['country'].toString().trim() : 'India',
      category: (json['category']?.toString().trim().isNotEmpty == true) ? json['category'].toString().trim() : 'Regular',
      dob: json['dob']?.toString() ?? '',
      gender: json['gender']?.toString() ?? '',
      notes: json['notes']?.toString() ?? '',
      preferences: prefs,
      loyaltyPoints: (json['loyalty_points'] as num?)?.toInt() ?? 0,
      totalStays: (json['total_stays'] as num?)?.toInt() ?? 0,
      totalSpent: double.tryParse((json['total_spent'] ?? json['total_spending'] ?? '0').toString()) ?? 0,
      lastStayDate: (json['last_stay_date']?.toString() ?? '').split('T').first,
      outstandingBalance: double.tryParse((json['outstanding_balance'] ?? '0').toString()) ?? 0,
      pendingDamageDues: double.tryParse((json['pending_damage_dues'] ?? '0').toString()) ?? 0,
      damageReports: dmgList,
      idDocuments: docs,
      reservations: resList,
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}
