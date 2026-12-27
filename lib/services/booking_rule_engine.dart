import '../data/saudi_calendar_data.dart';
import '../models/booking_models.dart';

class BookingRuleEngine {
  const BookingRuleEngine._();

  /// Classifies a single night according to Saudi hotel booking rules:
  /// 1. Seasons & holidays (Eid Al-Fitr, Eid Al-Adha, Ramadan ONLY in Makkah/Madinah,
  ///    Saudi National Day, Saudi Founding Day)
  /// 2. Weekends (Fri/Sat, optionally Thu) & extended/school holidays
  /// 3. Regular school days
  static NightClassification classifyDate({
    required DateTime date,
    required String city,
    required BookingRuleSettings settings,
    required List<CalendarEvent> events,
  }) {
    final d = normalizeDate(date);
    final haramain = isHaramainCity(city);

    CalendarEvent? matchedSeason;
    CalendarEvent? matchedHoliday;
    CalendarEvent? matchedRamadanOutside;

    for (final ev in events) {
      if (!ev.covers(d)) continue;

      if (ev.type == EventType.season) {
        matchedSeason = ev;
        break;
      }
      if (ev.type == EventType.ramadan) {
        if (haramain) {
          matchedSeason = ev;
          break;
        } else {
          matchedRamadanOutside = ev;
        }
      }
      if (ev.type == EventType.weekendHoliday) {
        matchedHoliday ??= ev;
      }
      if (ev.type == EventType.schoolBreak && settings.schoolBreaksAsWeekend) {
        matchedHoliday ??= ev;
      }
    }

    if (matchedSeason != null) {
      return NightClassification(
        date: d,
        tier: BookingTier.season,
        requiredDays: settings.seasonDays,
        reason: matchedSeason.name,
      );
    }

    final isWeekend = d.weekday == DateTime.friday ||
        d.weekday == DateTime.saturday ||
        (settings.includeThursday && d.weekday == DateTime.thursday);

    if (matchedHoliday != null || isWeekend) {
      final reasons = <String>[];
      if (matchedHoliday != null) reasons.add(matchedHoliday.name);
      if (isWeekend) {
        reasons.add(
          d.weekday == DateTime.thursday
              ? 'ليلة الخميس (ويك اند)'
              : 'ويك اند (${arabicWeekdayName(d)})',
        );
      }
      return NightClassification(
        date: d,
        tier: BookingTier.weekendHoliday,
        requiredDays: settings.weekendDays,
        reason: reasons.join(' + '),
        ramadanOutsideHaramain: matchedRamadanOutside != null,
      );
    }

    return NightClassification(
      date: d,
      tier: BookingTier.schoolDay,
      requiredDays: settings.schoolDays,
      reason: 'يوم دراسي (وفق التقويم الدراسي السعودي)',
      ramadanOutsideHaramain: matchedRamadanOutside != null,
    );
  }

  /// Evaluates an entire stay `[checkIn, checkOut)` and returns the strictest applicable rule.
  static StayEvaluation evaluateStay({
    required DateTime requestDate,
    required DateTime checkIn,
    required DateTime checkOut,
    required String city,
    required BookingRuleSettings settings,
    required List<CalendarEvent> events,
  }) {
    final req = normalizeDate(requestDate);
    final ci = normalizeDate(checkIn);
    final co = normalizeDate(checkOut);
    final nightsCount = daysBetween(ci, co);

    if (nightsCount <= 0) {
      return StayEvaluation(
        eligible: false,
        tier: BookingTier.schoolDay,
        requiredDays: settings.schoolDays,
        actualDays: 0,
        shortfall: 0,
        nightsCount: 0,
        deadline: null,
        earliestCheckIn: null,
        reasons: const [],
        nights: const [],
        anyRamadanOutsideHaramain: false,
        errorMessage: 'يجب أن يكون تاريخ المغادرة بعد تاريخ الدخول بيوم واحد على الأقل.',
      );
    }

    if (nightsCount > 60) {
      return StayEvaluation(
        eligible: false,
        tier: BookingTier.schoolDay,
        requiredDays: settings.schoolDays,
        actualDays: 0,
        shortfall: 0,
        nightsCount: nightsCount,
        deadline: null,
        earliestCheckIn: null,
        reasons: const [],
        nights: const [],
        anyRamadanOutsideHaramain: false,
        errorMessage: 'الحد الأقصى لطول الإقامة للطلب الواحد هو 60 ليلة.',
      );
    }

    final nights = <NightClassification>[];
    BookingTier maxTier = BookingTier.schoolDay;
    int maxRequired = settings.schoolDays;
    bool anyRamadanOutside = false;

    for (int i = 0; i < nightsCount; i++) {
      final info = classifyDate(
        date: ci.add(Duration(days: i)),
        city: city,
        settings: settings,
        events: events,
      );
      nights.add(info);
      if (info.tier.priority >= maxTier.priority) {
        maxTier = info.tier;
      }
      if (info.requiredDays > maxRequired) {
        maxRequired = info.requiredDays;
      }
      if (info.ramadanOutsideHaramain) {
        anyRamadanOutside = true;
      }
    }

    final reasons = <String>{
      for (final n in nights)
        if (n.tier == maxTier) n.reason,
    }.toList();

    final actualDays = daysBetween(req, ci);
    final eligible = actualDays >= maxRequired;
    final shortfall = eligible ? 0 : (maxRequired - actualDays);
    final deadline = ci.subtract(Duration(days: maxRequired));

    // Find earliest eligible check-in date for the same stay duration.
    DateTime earliestCheckIn = req.add(Duration(days: settings.schoolDays));
    for (int offset = 0; offset <= 365; offset++) {
      final candIn = req.add(Duration(days: offset));
      int candMaxReq = settings.schoolDays;
      for (int j = 0; j < nightsCount; j++) {
        final info = classifyDate(
          date: candIn.add(Duration(days: j)),
          city: city,
          settings: settings,
          events: events,
        );
        if (info.requiredDays > candMaxReq) {
          candMaxReq = info.requiredDays;
        }
      }
      if (offset >= candMaxReq) {
        earliestCheckIn = candIn;
        break;
      }
    }

    return StayEvaluation(
      eligible: eligible,
      tier: maxTier,
      requiredDays: maxRequired,
      actualDays: actualDays,
      shortfall: shortfall,
      nightsCount: nightsCount,
      deadline: deadline,
      earliestCheckIn: earliestCheckIn,
      reasons: reasons,
      nights: nights,
      anyRamadanOutsideHaramain: anyRamadanOutside,
    );
  }
}
