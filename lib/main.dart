import 'package:material_ui/material_ui.dart';

import 'screens/calendar_screen.dart';
import 'screens/new_booking_screen.dart';
import 'screens/requests_screen.dart';
import 'screens/settings_screen.dart';
import 'services/booking_store.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SaudiHotelBookingApp());
}

class SaudiHotelBookingApp extends StatefulWidget {
  const SaudiHotelBookingApp({super.key});

  @override
  State<SaudiHotelBookingApp> createState() => _SaudiHotelBookingAppState();
}

class _SaudiHotelBookingAppState extends State<SaudiHotelBookingApp> {
  final BookingStore _store = BookingStore();

  @override
  void initState() {
    super.initState();
    _store.initLocalPersistence();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'حجز فنادق السعودية',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: HomeShell(store: _store),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.store});

  final BookingStore store;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tabIndex = 0;
  DateTime? _prefillDate;
  String? _prefillCity;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final s = widget.store.settings;
        final pages = [
          NewBookingScreen(
            store: widget.store,
            initialCheckIn: _prefillDate,
            initialCity: _prefillCity,
            onSubmitted: () => setState(() => _tabIndex = 2),
          ),
          CalendarScreen(
            store: widget.store,
            onBookFromDate: (date, city) => setState(() {
              _prefillDate = date;
              _prefillCity = city;
              _tabIndex = 0;
            }),
          ),
          RequestsScreen(store: widget.store),
          SettingsScreen(store: widget.store),
        ];

        final titles = const [
          'طلب حجز جديد',
          'التقويم الدراسي والمواسم',
          'سجل الطلبات',
          'إعدادات القواعد والتقويم',
        ];

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titles[_tabIndex],
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'دراسة ${s.schoolDays}ي • ويك اند ${s.weekendDays}ي • مواسم ${s.seasonDays}ي',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ),
              ],
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Divider(
                height: 1,
                color: Theme.of(context).dividerColor.withValues(alpha: 0.4),
              ),
            ),
          ),
          body: IndexedStack(
            index: _tabIndex,
            children: pages,
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tabIndex,
            onDestinationSelected: (i) => setState(() => _tabIndex = i),
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.add_box_outlined),
                selectedIcon: Icon(Icons.add_box),
                label: 'طلب حجز',
              ),
              const NavigationDestination(
                icon: Icon(Icons.calendar_month_outlined),
                selectedIcon: Icon(Icons.calendar_month),
                label: 'التقويم',
              ),
              NavigationDestination(
                icon: Badge(
                  label: Text('${widget.store.requests.length}'),
                  isLabelVisible: widget.store.requests.isNotEmpty,
                  child: const Icon(Icons.receipt_long_outlined),
                ),
                selectedIcon: Badge(
                  label: Text('${widget.store.requests.length}'),
                  isLabelVisible: widget.store.requests.isNotEmpty,
                  child: const Icon(Icons.receipt_long),
                ),
                label: 'الطلبات',
              ),
              const NavigationDestination(
                icon: Icon(Icons.tune_outlined),
                selectedIcon: Icon(Icons.tune),
                label: 'الإعدادات',
              ),
            ],
          ),
        );
      },
    );
  }
}
