import '../models/booking_models.dart';

const List<String> haramainCities = [
  'مكة المكرمة',
  'المدينة المنورة',
];

const List<String> saudiCities = [
  'الرياض',
  'مكة المكرمة',
  'المدينة المنورة',
  'جدة',
  'الخبر',
  'الدمام',
  'أبها',
  'الطائف',
  'العلا',
  'تبوك',
  'نيوم / شرما',
  'ينبع',
  'الباحة',
  'جازان',
  'حائل',
];

const List<String> roomTypes = [
  'غرفة قياسية',
  'غرفة ديلوكس',
  'جناح عائلي',
  'فيلا / شاليه',
];

const Map<String, List<String>> hotelSuggestionsByCity = {
  'الرياض': [
    'فندق الريتز كارلتون الرياض',
    'فندق فورسيزونز برج المملكة',
    'منتجع درة الرياض',
  ],
  'مكة المكرمة': [
    'فندق ساعة مكة فيرمونت',
    'فندق قصر مكة رافلز',
    'فندق كونراد جبل عمر',
  ],
  'المدينة المنورة': [
    'فندق أنوار المدينة موفنبيك',
    'فندق أوبروي المدينة',
    'فندق دار التقوى',
  ],
  'جدة': [
    'فندق روزوود جدة',
    'فندق بارك حياة جدة',
    'منتجع موفنبيك النورس',
  ],
  'الخبر': [
    'فندق كمبنسكي العثمان',
    'منتجع شاطئ الغروب',
    'منتجع موفنبيك الخبر',
  ],
  'الدمام': [
    'فندق شيراتون الدمام',
    'فندق كراون بلازا الدمام',
  ],
  'أبها': [
    'منتجع قصر أبها',
    'منتجع سماء أبها',
  ],
  'الطائف': [
    'فندق إنتركونتيننتال الطائف',
    'منتجع لمار الهدا',
  ],
  'العلا': [
    'منتجع هابيتاس العلا',
    'منتجع بانيان تري العلا',
    'منتجع شادن العلا',
  ],
  'تبوك': ['فندق جراند ميلينيوم تبوك'],
  'نيوم / شرما': [
    'منتجع سانت ريجيس البحر الأحمر',
    'منتجع سيكس سينسز الكثبان الجنوبية',
  ],
  'ينبع': ['منتجع موفنبيك ينبع'],
  'الباحة': ['منتجع رغدان الباحة'],
  'جازان': ['فندق راديسون بلو جازان'],
  'حائل': ['فندق ملينيوم حائل'],
};

const List<String> arabicMonths = [
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

/// Indexed by DateTime.weekday % 7 -> 0: Sunday ... 6: Saturday
const List<String> arabicWeekdays = [
  'الأحد',
  'الإثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
];

String arabicWeekdayName(DateTime dt) => arabicWeekdays[dt.weekday % 7];

String formatArabicDate(DateTime dt) {
  final d = normalizeDate(dt);
  return '${arabicWeekdayName(d)} ${d.day} ${arabicMonths[d.month - 1]} ${d.year}';
}

String formatShortArabicDate(DateTime dt) {
  final d = normalizeDate(dt);
  return '${d.day} ${arabicMonths[d.month - 1]} ${d.year}';
}

bool isHaramainCity(String city) => haramainCities.contains(city);

/// Official Saudi Ministry of Education academic calendar 1448-1449H (2026-2027)
/// plus key Islamic/national dates for 1449-1450H (2027-2028).
List<CalendarEvent> defaultSaudiEvents() => [
      CalendarEvent(
        id: 'ev-nat-2026',
        name: 'اليوم الوطني السعودي 1448هـ',
        type: EventType.season,
        start: DateTime.utc(2026, 9, 22),
        end: DateTime.utc(2026, 9, 24),
      ),
      CalendarEvent(
        id: 'ev-ext-2026-10',
        name: 'إجازة إضافية مطولة (أكتوبر)',
        type: EventType.weekendHoliday,
        start: DateTime.utc(2026, 10, 25),
        end: DateTime.utc(2026, 10, 25),
      ),
      CalendarEvent(
        id: 'ev-autumn-2026',
        name: 'إجازة الخريف الدراسية 1448هـ',
        type: EventType.schoolBreak,
        start: DateTime.utc(2026, 11, 20),
        end: DateTime.utc(2026, 11, 28),
      ),
      CalendarEvent(
        id: 'ev-ext-2026-11',
        name: 'إجازة إضافية مطولة (نوفمبر)',
        type: EventType.weekendHoliday,
        start: DateTime.utc(2026, 11, 29),
        end: DateTime.utc(2026, 11, 29),
      ),
      CalendarEvent(
        id: 'ev-ext-2027-01',
        name: 'إجازة إضافية مطولة (يناير)',
        type: EventType.weekendHoliday,
        start: DateTime.utc(2027, 1, 7),
        end: DateTime.utc(2027, 1, 7),
      ),
      CalendarEvent(
        id: 'ev-mid-2027',
        name: 'إجازة منتصف العام الدراسي 1448هـ',
        type: EventType.schoolBreak,
        start: DateTime.utc(2027, 1, 8),
        end: DateTime.utc(2027, 1, 16),
      ),
      CalendarEvent(
        id: 'ev-ram-2027',
        name: 'شهر رمضان المبارك 1448هـ (تقديري)',
        type: EventType.ramadan,
        start: DateTime.utc(2027, 2, 8),
        end: DateTime.utc(2027, 3, 8),
      ),
      CalendarEvent(
        id: 'ev-found-2027',
        name: 'إجازة يوم التأسيس السعودي 1448هـ',
        type: EventType.season,
        start: DateTime.utc(2027, 2, 19),
        end: DateTime.utc(2027, 2, 22),
      ),
      CalendarEvent(
        id: 'ev-fitr-2027',
        name: 'إجازة عيد الفطر المبارك 1448هـ',
        type: EventType.season,
        start: DateTime.utc(2027, 2, 26),
        end: DateTime.utc(2027, 3, 13),
      ),
      CalendarEvent(
        id: 'ev-ext-2027-04',
        name: 'إجازة إضافية مطولة (أبريل)',
        type: EventType.weekendHoliday,
        start: DateTime.utc(2027, 4, 11),
        end: DateTime.utc(2027, 4, 11),
      ),
      CalendarEvent(
        id: 'ev-adha-2027',
        name: 'إجازة عيد الأضحى المبارك 1448هـ',
        type: EventType.season,
        start: DateTime.utc(2027, 5, 7),
        end: DateTime.utc(2027, 5, 22),
      ),
      CalendarEvent(
        id: 'ev-summer-2027',
        name: 'إجازة نهاية العام الدراسي 1448هـ',
        type: EventType.schoolBreak,
        start: DateTime.utc(2027, 6, 25),
        end: DateTime.utc(2027, 8, 21),
      ),
      CalendarEvent(
        id: 'ev-nat-2027',
        name: 'اليوم الوطني السعودي 1449هـ',
        type: EventType.season,
        start: DateTime.utc(2027, 9, 22),
        end: DateTime.utc(2027, 9, 25),
      ),
      CalendarEvent(
        id: 'ev-ram-2028',
        name: 'شهر رمضان المبارك 1449هـ (تقديري)',
        type: EventType.ramadan,
        start: DateTime.utc(2028, 1, 28),
        end: DateTime.utc(2028, 2, 25),
      ),
      CalendarEvent(
        id: 'ev-found-2028',
        name: 'يوم التأسيس السعودي 1449هـ',
        type: EventType.season,
        start: DateTime.utc(2028, 2, 21),
        end: DateTime.utc(2028, 2, 23),
      ),
      CalendarEvent(
        id: 'ev-fitr-2028',
        name: 'إجازة عيد الفطر المبارك 1449هـ (تقديري)',
        type: EventType.season,
        start: DateTime.utc(2028, 2, 26),
        end: DateTime.utc(2028, 3, 4),
      ),
      CalendarEvent(
        id: 'ev-adha-2028',
        name: 'إجازة عيد الأضحى المبارك 1449هـ (تقديري)',
        type: EventType.season,
        start: DateTime.utc(2028, 5, 1),
        end: DateTime.utc(2028, 5, 11),
      ),
    ];

List<BookingRequest> sampleBookingRequests(DateTime today) {
  final base = normalizeDate(today);
  return [
    BookingRequest(
      id: 'REQ-1001',
      requestDate: base,
      propertyType: 'فندق',
      propertyName: 'فندق الريتز كارلتون الرياض',
      city: 'الرياض',
      checkIn: DateTime.utc(2027, 1, 19),
      checkOut: DateTime.utc(2027, 1, 21),
      nights: 2,
      rooms: 1,
      adults: 2,
      children: 0,
      roomType: 'غرفة ديلوكس',
      guestName: 'فهد سعد القحطاني',
      guestPhone: '0551234567',
      guestEmail: 'fahad@example.sa',
      notes: 'طلب تجريبي — أيام دراسة عادية',
      tier: BookingTier.schoolDay,
      requiredDays: 3,
      actualDays: daysBetween(base, DateTime.utc(2027, 1, 19)),
      reasons: const ['يوم دراسي (وفق التقويم الدراسي السعودي)'],
      status: BookingStatus.approved,
    ),
    BookingRequest(
      id: 'REQ-1002',
      requestDate: base,
      propertyType: 'منتجع',
      propertyName: 'منتجع قصر أبها',
      city: 'أبها',
      checkIn: DateTime.utc(2027, 1, 22),
      checkOut: DateTime.utc(2027, 1, 24),
      nights: 2,
      rooms: 2,
      adults: 4,
      children: 2,
      roomType: 'فيلا / شاليه',
      guestName: 'نورة عبدالرحمن الحربي',
      guestPhone: '0509876543',
      notes: 'طلب تجريبي — ويك اند',
      tier: BookingTier.weekendHoliday,
      requiredDays: 7,
      actualDays: daysBetween(base, DateTime.utc(2027, 1, 22)),
      reasons: const ['ويك اند (الجمعة)'],
      status: BookingStatus.pending,
    ),
    BookingRequest(
      id: 'REQ-1003',
      requestDate: base,
      propertyType: 'فندق',
      propertyName: 'فندق ساعة مكة فيرمونت',
      city: 'مكة المكرمة',
      checkIn: DateTime.utc(2027, 2, 12),
      checkOut: DateTime.utc(2027, 2, 15),
      nights: 3,
      rooms: 1,
      adults: 2,
      children: 1,
      roomType: 'جناح عائلي',
      guestName: 'خالد إبراهيم الزهراني',
      guestPhone: '0544567890',
      notes: 'طلب تجريبي — شهر رمضان في مكة المكرمة',
      tier: BookingTier.season,
      requiredDays: 15,
      actualDays: daysBetween(base, DateTime.utc(2027, 2, 12)),
      reasons: const ['شهر رمضان المبارك 1448هـ (تقديري)'],
      status: BookingStatus.pending,
    ),
  ];
}
