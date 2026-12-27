import 'package:flutter_test/flutter_test.dart';
import 'package:saudi_hotel_booking/data/saudi_calendar_data.dart';
import 'package:saudi_hotel_booking/models/booking_models.dart';
import 'package:saudi_hotel_booking/services/booking_rule_engine.dart';

void main() {
  final events = defaultSaudiEvents();
  const settings = BookingRuleSettings();

  group('BookingRuleEngine — Saudi Hotel Booking Rules', () {
    test('Regular school day requires 3 days advance notice', () {
      // Tuesday 2027-01-19 is a regular school day (Semester 2 started Jan 17).
      final pass = BookingRuleEngine.evaluateStay(
        requestDate: DateTime.utc(2027, 1, 16),
        checkIn: DateTime.utc(2027, 1, 19),
        checkOut: DateTime.utc(2027, 1, 21),
        city: 'الرياض',
        settings: settings,
        events: events,
      );
      expect(pass.tier, BookingTier.schoolDay);
      expect(pass.requiredDays, 3);
      expect(pass.eligible, isTrue);

      final fail = BookingRuleEngine.evaluateStay(
        requestDate: DateTime.utc(2027, 1, 17),
        checkIn: DateTime.utc(2027, 1, 19),
        checkOut: DateTime.utc(2027, 1, 21),
        city: 'الرياض',
        settings: settings,
        events: events,
      );
      expect(fail.eligible, isFalse);
      expect(fail.shortfall, 1);
    });

    test('Weekend (Fri/Sat) requires 7 days advance notice', () {
      final pass = BookingRuleEngine.evaluateStay(
        requestDate: DateTime.utc(2027, 1, 15),
        checkIn: DateTime.utc(2027, 1, 22), // Friday
        checkOut: DateTime.utc(2027, 1, 24),
        city: 'جدة',
        settings: settings,
        events: events,
      );
      expect(pass.tier, BookingTier.weekendHoliday);
      expect(pass.requiredDays, 7);
      expect(pass.eligible, isTrue);

      final fail = BookingRuleEngine.evaluateStay(
        requestDate: DateTime.utc(2027, 1, 16),
        checkIn: DateTime.utc(2027, 1, 22),
        checkOut: DateTime.utc(2027, 1, 24),
        city: 'جدة',
        settings: settings,
        events: events,
      );
      expect(fail.eligible, isFalse);
      expect(fail.shortfall, 1);
    });

    test('Extended Saudi MoE holiday requires 7 days advance notice', () {
      // Extra holiday: Sunday 2027-04-11
      final eval = BookingRuleEngine.evaluateStay(
        requestDate: DateTime.utc(2027, 4, 6),
        checkIn: DateTime.utc(2027, 4, 11),
        checkOut: DateTime.utc(2027, 4, 12),
        city: 'أبها',
        settings: settings,
        events: events,
      );
      expect(eval.tier, BookingTier.weekendHoliday);
      expect(eval.requiredDays, 7);
      expect(eval.eligible, isFalse);
      expect(eval.shortfall, 2);
    });

    test('Ramadan is Season (15 days) in Makkah & Madinah only', () {
      // 2027-02-15 is Monday inside Ramadan 1448H (Feb 8 - Mar 8).
      final makkahFail = BookingRuleEngine.evaluateStay(
        requestDate: DateTime.utc(2027, 2, 1), // 14 days before Feb 15
        checkIn: DateTime.utc(2027, 2, 15),
        checkOut: DateTime.utc(2027, 2, 17),
        city: 'مكة المكرمة',
        settings: settings,
        events: events,
      );
      expect(makkahFail.tier, BookingTier.season);
      expect(makkahFail.requiredDays, 15);
      expect(makkahFail.eligible, isFalse);
      expect(makkahFail.shortfall, 1);

      final madinahPass = BookingRuleEngine.evaluateStay(
        requestDate: DateTime.utc(2027, 1, 31), // 15 days before Feb 15
        checkIn: DateTime.utc(2027, 2, 15),
        checkOut: DateTime.utc(2027, 2, 17),
        city: 'المدينة المنورة',
        settings: settings,
        events: events,
      );
      expect(madinahPass.tier, BookingTier.season);
      expect(madinahPass.requiredDays, 15);
      expect(madinahPass.eligible, isTrue);

      final jeddah = BookingRuleEngine.evaluateStay(
        requestDate: DateTime.utc(2027, 2, 10),
        checkIn: DateTime.utc(2027, 2, 15),
        checkOut: DateTime.utc(2027, 2, 17),
        city: 'جدة',
        settings: settings,
        events: events,
      );
      expect(jeddah.tier, BookingTier.schoolDay);
      expect(jeddah.requiredDays, 3);
      expect(jeddah.anyRamadanOutsideHaramain, isTrue);
      expect(jeddah.eligible, isTrue);
    });

    test('National Day, Founding Day, Eid Al-Fitr, Eid Al-Adha are Seasons (15 days) everywhere', () {
      final seasonDates = [
        DateTime.utc(2027, 9, 23), // National Day
        DateTime.utc(2027, 2, 22), // Founding Day
        DateTime.utc(2027, 3, 9), // Eid Al-Fitr
        DateTime.utc(2027, 5, 16), // Eid Al-Adha
      ];
      for (final d in seasonDates) {
        final info = BookingRuleEngine.classifyDate(
          date: d,
          city: 'الرياض',
          settings: settings,
          events: events,
        );
        expect(info.tier, BookingTier.season, reason: 'Failed for $d');
        expect(info.requiredDays, 15);
      }
    });

    test('Weekend includes Thursday, Friday, and Saturday nights by default', () {
      final thursday = DateTime.utc(2027, 1, 21); // Thursday
      final defaultThu = BookingRuleEngine.classifyDate(
        date: thursday,
        city: 'الرياض',
        settings: settings,
        events: events,
      );
      expect(defaultThu.tier, BookingTier.weekendHoliday);
      expect(defaultThu.requiredDays, 7);

      final disabledThu = BookingRuleEngine.classifyDate(
        date: thursday,
        city: 'الرياض',
        settings: settings.copyWith(includeThursday: false),
        events: events,
      );
      expect(disabledThu.tier, BookingTier.schoolDay);
      expect(disabledThu.requiredDays, 3);
    });
  });
}
