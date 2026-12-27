import 'package:flutter_test/flutter_test.dart';
import 'package:saudi_hotel_booking/main.dart';

void main() {
  testWidgets('SaudiHotelBookingApp renders Arabic RTL tabs cleanly', (tester) async {
    await tester.pumpWidget(const SaudiHotelBookingApp());
    await tester.pump();

    expect(find.text('طلب حجز جديد'), findsOneWidget);
    expect(find.text('التقويم'), findsOneWidget);
    expect(find.text('الطلبات'), findsOneWidget);
    expect(find.text('الإعدادات'), findsOneWidget);
  });
}
