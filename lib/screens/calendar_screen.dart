import 'package:material_ui/material_ui.dart';

import '../data/saudi_calendar_data.dart';
import '../models/booking_models.dart';
import '../services/booking_store.dart';
import '../theme/app_theme.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    super.key,
    required this.store,
    required this.onBookFromDate,
  });

  final BookingStore store;
  final void Function(DateTime date, String city) onBookFromDate;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late int _year;
  late int _month;
  bool _haramainMode = false;
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _year = widget.store.today.year;
    _month = widget.store.today.month;
    _selectedDay = widget.store.today;
  }

  void _shiftMonth(int delta) {
    setState(() {
      _month += delta;
      if (_month < 1) {
        _month = 12;
        _year--;
      } else if (_month > 12) {
        _month = 1;
        _year++;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final city = _haramainMode ? 'مكة المكرمة' : 'الرياض';
    final firstOfMonth = DateTime.utc(_year, _month, 1);
    final leadingBlanks = firstOfMonth.weekday % 7; // Sunday = 0
    final daysInMonth = DateTime.utc(_year, _month + 1, 0).day;
    final totalCells = leadingBlanks + daysInMonth;
    final selectedInfo = _selectedDay == null
        ? null
        : widget.store.classifyDate(_selectedDay!, city);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => _shiftMonth(-1),
                      icon: const Icon(Icons.chevron_left),
                      tooltip: 'الشهر السابق',
                    ),
                    Expanded(
                      child: Text(
                        '${arabicMonths[_month - 1]} $_year',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _shiftMonth(1),
                      icon: const Icon(Icons.chevron_right),
                      tooltip: 'الشهر التالي',
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(
                      value: false,
                      label: Text('باقي مدن المملكة'),
                    ),
                    ButtonSegment(
                      value: true,
                      label: Text('مكة والمدينة'),
                    ),
                  ],
                  selected: {_haramainMode},
                  onSelectionChanged: (s) =>
                      setState(() => _haramainMode = s.first),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    _LegendDot(
                      color: AppTheme.schoolColor,
                      text: 'الدراسة (${widget.store.settings.schoolDays}ي)',
                    ),
                    _LegendDot(
                      color: AppTheme.weekendColor,
                      text: 'ويك اند/مطولة (${widget.store.settings.weekendDays}ي)',
                    ),
                    _LegendDot(
                      color: AppTheme.seasonColor,
                      text: 'مواسم (${widget.store.settings.seasonDays}ي)',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: arabicWeekdays
                      .map(
                        (d) => Expanded(
                          child: Text(
                            d.replaceFirst('ال', ''),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 6),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: totalCells,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 5,
                    crossAxisSpacing: 5,
                    childAspectRatio: 0.92,
                  ),
                  itemBuilder: (_, index) {
                    if (index < leadingBlanks) {
                      return const SizedBox.shrink();
                    }
                    final day = index - leadingBlanks + 1;
                    final dt = DateTime.utc(_year, _month, day);
                    final info = widget.store.classifyDate(dt, city);
                    final color = AppTheme.tierColor(info.tier);
                    final isSelected = _selectedDay != null &&
                        daysBetween(_selectedDay!, dt) == 0;

                    return InkWell(
                      onTap: () => setState(() => _selectedDay = dt),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : color.withValues(alpha: 0.35),
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$day',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${info.requiredDays}ي',
                              style: TextStyle(
                                fontSize: 10.5,
                                color: color,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        if (selectedInfo != null) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          formatArabicDate(selectedInfo.date),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.tierColor(selectedInfo.tier)
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          '${selectedInfo.tier.shortLabel} • ${selectedInfo.requiredDays} أيام',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.tierColor(selectedInfo.tier),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    selectedInfo.ramadanOutsideHaramain
                        ? '${selectedInfo.reason} — يوافق رمضان لكن خارج مكة والمدينة.'
                        : selectedInfo.reason,
                    style: const TextStyle(fontSize: 12.5),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.tonalIcon(
                      onPressed: () =>
                          widget.onBookFromDate(selectedInfo.date, city),
                      icon: const Icon(Icons.add_circle_outline),
                      label: const Text('إنشاء طلب حجز من هذا التاريخ'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'دليل الإجازات والمواسم (1448–1449هـ)',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                ...widget.store.events.map((ev) {
                  final color = (ev.type == EventType.season ||
                          ev.type == EventType.ramadan)
                      ? AppTheme.seasonColor
                      : AppTheme.weekendColor;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 5),
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ev.name,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${formatIsoDate(ev.start)} ← ${formatIsoDate(ev.end)} (${ev.type.label})',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.color,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
