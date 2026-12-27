enum BookingTier {
  schoolDay(1, 'أيام الدراسة', 'دراسة'),
  weekendHoliday(2, 'الويك اند والإجازات المطولة', 'ويك اند / مطولة'),
  season(3, 'المواسم والأعياد', 'موسم / عيد');

  const BookingTier(this.priority, this.label, this.shortLabel);
  final int priority;
  final String label;
  final String shortLabel;
}

enum EventType {
  season('موسم / عيد'),
  ramadan('رمضان (مكة والمدينة)'),
  weekendHoliday('إجازة مطولة'),
  schoolBreak('إجازة دراسية');

  const EventType(this.label);
  final String label;
}

enum BookingStatus {
  pending('بانتظار المراجعة'),
  approved('معتمد'),
  rejected('مرفوض');

  const BookingStatus(this.label);
  final String label;
}

class CalendarEvent {
  const CalendarEvent({
    required this.id,
    required this.name,
    required this.type,
    required this.start,
    required this.end,
  });

  final String id;
  final String name;
  final EventType type;
  final DateTime start;
  final DateTime end;

  bool covers(DateTime date) {
    final d = normalizeDate(date);
    return !d.isBefore(normalizeDate(start)) && !d.isAfter(normalizeDate(end));
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type.name,
        'start': formatIsoDate(start),
        'end': formatIsoDate(end),
      };

  factory CalendarEvent.fromJson(Map<String, dynamic> json) => CalendarEvent(
        id: json['id'] as String,
        name: json['name'] as String,
        type: EventType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => EventType.weekendHoliday,
        ),
        start: parseIsoDate(json['start'] as String),
        end: parseIsoDate(json['end'] as String),
      );
}

class BookingRuleSettings {
  const BookingRuleSettings({
    this.schoolDays = 3,
    this.weekendDays = 7,
    this.seasonDays = 15,
    this.includeThursday = true,
    this.schoolBreaksAsWeekend = true,
    this.allowException = false,
  });

  final int schoolDays;
  final int weekendDays;
  final int seasonDays;
  final bool includeThursday;
  final bool schoolBreaksAsWeekend;
  final bool allowException;

  BookingRuleSettings copyWith({
    int? schoolDays,
    int? weekendDays,
    int? seasonDays,
    bool? includeThursday,
    bool? schoolBreaksAsWeekend,
    bool? allowException,
  }) {
    return BookingRuleSettings(
      schoolDays: schoolDays ?? this.schoolDays,
      weekendDays: weekendDays ?? this.weekendDays,
      seasonDays: seasonDays ?? this.seasonDays,
      includeThursday: includeThursday ?? this.includeThursday,
      schoolBreaksAsWeekend:
          schoolBreaksAsWeekend ?? this.schoolBreaksAsWeekend,
      allowException: allowException ?? this.allowException,
    );
  }

  Map<String, dynamic> toJson() => {
        'schoolDays': schoolDays,
        'weekendDays': weekendDays,
        'seasonDays': seasonDays,
        'includeThursday': includeThursday,
        'schoolBreaksAsWeekend': schoolBreaksAsWeekend,
        'allowException': allowException,
      };

  factory BookingRuleSettings.fromJson(Map<String, dynamic> json) =>
      BookingRuleSettings(
        schoolDays: (json['schoolDays'] as num?)?.toInt() ?? 3,
        weekendDays: (json['weekendDays'] as num?)?.toInt() ?? 7,
        seasonDays: (json['seasonDays'] as num?)?.toInt() ?? 15,
        includeThursday: (json['includeThursday'] as bool?) ?? true,
        schoolBreaksAsWeekend:
            (json['schoolBreaksAsWeekend'] as bool?) ?? true,
        allowException: (json['allowException'] as bool?) ?? false,
      );
}

class NightClassification {
  const NightClassification({
    required this.date,
    required this.tier,
    required this.requiredDays,
    required this.reason,
    this.ramadanOutsideHaramain = false,
  });

  final DateTime date;
  final BookingTier tier;
  final int requiredDays;
  final String reason;
  final bool ramadanOutsideHaramain;
}

class StayEvaluation {
  const StayEvaluation({
    required this.eligible,
    required this.tier,
    required this.requiredDays,
    required this.actualDays,
    required this.shortfall,
    required this.nightsCount,
    required this.deadline,
    required this.earliestCheckIn,
    required this.reasons,
    required this.nights,
    required this.anyRamadanOutsideHaramain,
    this.errorMessage,
  });

  final bool eligible;
  final BookingTier tier;
  final int requiredDays;
  final int actualDays;
  final int shortfall;
  final int nightsCount;
  final DateTime? deadline;
  final DateTime? earliestCheckIn;
  final List<String> reasons;
  final List<NightClassification> nights;
  final bool anyRamadanOutsideHaramain;
  final String? errorMessage;

  bool get hasDateError => errorMessage != null;
}

class BookingRequest {
  BookingRequest({
    required this.id,
    required this.requestDate,
    required this.propertyType,
    required this.propertyName,
    required this.city,
    required this.checkIn,
    required this.checkOut,
    required this.nights,
    required this.rooms,
    required this.adults,
    required this.children,
    required this.roomType,
    required this.guestName,
    required this.guestPhone,
    this.guestEmail = '',
    this.notes = '',
    required this.tier,
    required this.requiredDays,
    required this.actualDays,
    required this.reasons,
    this.status = BookingStatus.pending,
    this.isException = false,
  });

  final String id;
  final DateTime requestDate;
  final String propertyType;
  final String propertyName;
  final String city;
  final DateTime checkIn;
  final DateTime checkOut;
  final int nights;
  final int rooms;
  final int adults;
  final int children;
  final String roomType;
  final String guestName;
  final String guestPhone;
  final String guestEmail;
  final String notes;
  final BookingTier tier;
  final int requiredDays;
  final int actualDays;
  final List<String> reasons;
  BookingStatus status;
  final bool isException;

  Map<String, dynamic> toJson() => {
        'id': id,
        'requestDate': formatIsoDate(requestDate),
        'propertyType': propertyType,
        'propertyName': propertyName,
        'city': city,
        'checkIn': formatIsoDate(checkIn),
        'checkOut': formatIsoDate(checkOut),
        'nights': nights,
        'rooms': rooms,
        'adults': adults,
        'children': children,
        'roomType': roomType,
        'guestName': guestName,
        'guestPhone': guestPhone,
        'guestEmail': guestEmail,
        'notes': notes,
        'tier': tier.name,
        'requiredDays': requiredDays,
        'actualDays': actualDays,
        'reasons': reasons,
        'status': status.name,
        'isException': isException,
      };

  factory BookingRequest.fromJson(Map<String, dynamic> json) => BookingRequest(
        id: json['id'] as String,
        requestDate: parseIsoDate(json['requestDate'] as String),
        propertyType: json['propertyType'] as String,
        propertyName: json['propertyName'] as String,
        city: json['city'] as String,
        checkIn: parseIsoDate(json['checkIn'] as String),
        checkOut: parseIsoDate(json['checkOut'] as String),
        nights: (json['nights'] as num).toInt(),
        rooms: (json['rooms'] as num).toInt(),
        adults: (json['adults'] as num).toInt(),
        children: (json['children'] as num).toInt(),
        roomType: json['roomType'] as String,
        guestName: json['guestName'] as String,
        guestPhone: json['guestPhone'] as String,
        guestEmail: (json['guestEmail'] as String?) ?? '',
        notes: (json['notes'] as String?) ?? '',
        tier: BookingTier.values.firstWhere(
          (e) => e.name == json['tier'],
          orElse: () => BookingTier.schoolDay,
        ),
        requiredDays: (json['requiredDays'] as num).toInt(),
        actualDays: (json['actualDays'] as num).toInt(),
        reasons: (json['reasons'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList(),
        status: BookingStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => BookingStatus.pending,
        ),
        isException: (json['isException'] as bool?) ?? false,
      );
}

DateTime normalizeDate(DateTime dt) => DateTime.utc(dt.year, dt.month, dt.day);

DateTime parseIsoDate(String iso) {
  final parts = iso.split('-').map(int.parse).toList();
  return DateTime.utc(parts[0], parts[1], parts[2]);
}

String formatIsoDate(DateTime dt) {
  final y = dt.year.toString().padLeft(4, '0');
  final m = dt.month.toString().padLeft(2, '0');
  final d = dt.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

int daysBetween(DateTime from, DateTime to) {
  final a = normalizeDate(from);
  final b = normalizeDate(to);
  return b.difference(a).inDays;
}
