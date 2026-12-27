import 'package:material_ui/material_ui.dart';

import '../models/booking_models.dart';
import '../services/booking_store.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.store});

  final BookingStore store;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _evNameCtrl = TextEditingController();
  EventType _evType = EventType.weekendHoliday;
  DateTime _evStart = DateTime.utc(2027, 4, 15);
  DateTime _evEnd = DateTime.utc(2027, 4, 16);

  @override
  void dispose() {
    _evNameCtrl.dispose();
    super.dispose();
  }

  void _updateRule(BookingRuleSettings next) {
    widget.store.updateSettings(next);
  }

  Future<void> _pickEventDate(bool isStart) async {
    final current = isStart ? _evStart : _evEnd;
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(current.year, current.month, current.day),
      firstDate: DateTime(2026, 1, 1),
      lastDate: DateTime(2030, 12, 31),
    );
    if (picked == null) return;
    setState(() {
      final dt = DateTime.utc(picked.year, picked.month, picked.day);
      if (isStart) {
        _evStart = dt;
        if (_evEnd.isBefore(_evStart)) _evEnd = _evStart;
      } else {
        _evEnd = dt.isBefore(_evStart) ? _evStart : dt;
      }
    });
  }

  void _addEvent() {
    final name = _evNameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال اسم الإجازة أو الموسم')),
      );
      return;
    }
    widget.store.addEvent(
      CalendarEvent(
        id: 'ev-custom-${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        type: _evType,
        start: _evStart,
        end: _evEnd,
      ),
    );
    _evNameCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تمت إضافة المناسبة إلى التقويم')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.store.settings;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'قواعد مهلة الحجز (بالأيام)',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        widget.store.resetDefaults();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('تمت استعادة الإعدادات الافتراضية'),
                          ),
                        );
                      },
                      child: const Text('استعادة الافتراضي'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _RuleStepper(
                  title: 'أيام الدراسة العادية',
                  subtitle: 'المتوافقة مع تقويم وزارة التعليم',
                  color: AppTheme.schoolColor,
                  value: s.schoolDays,
                  onChanged: (v) => _updateRule(s.copyWith(schoolDays: v)),
                ),
                const SizedBox(height: 8),
                _RuleStepper(
                  title: 'الويك اند والإجازات المطولة',
                  subtitle: 'ليلة الخميس والجمعة والسبت والإجازات الإضافية',
                  color: AppTheme.weekendColor,
                  value: s.weekendDays,
                  onChanged: (v) => _updateRule(s.copyWith(weekendDays: v)),
                ),
                const SizedBox(height: 8),
                _RuleStepper(
                  title: 'المواسم والأعياد',
                  subtitle: 'الفطر، الأضحى، رمضان (مكة/المدينة)، الوطني، التأسيس',
                  color: AppTheme.seasonColor,
                  value: s.seasonDays,
                  onChanged: (v) => _updateRule(s.copyWith(seasonDays: v)),
                ),
                const Divider(height: 24),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: s.includeThursday,
                  onChanged: (v) => _updateRule(s.copyWith(includeThursday: v)),
                  title: const Text(
                    'احتساب ليلة الخميس ضمن الويك اند',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: s.schoolBreaksAsWeekend,
                  onChanged: (v) =>
                      _updateRule(s.copyWith(schoolBreaksAsWeekend: v)),
                  title: const Text(
                    'إجازات الفصول والصيف ضمن مهلة الويك اند',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: s.allowException,
                  onChanged: (v) => _updateRule(s.copyWith(allowException: v)),
                  title: const Text(
                    'السماح بطلب استثنائي عند عدم استيفاء المهلة',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'إضافة إجازة أو موسم جديد',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _evNameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'اسم الإجازة / الموسم',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<EventType>(
                  initialValue: _evType,
                  decoration: const InputDecoration(labelText: 'التصنيف'),
                  items: EventType.values
                      .map(
                        (t) => DropdownMenuItem(value: t, child: Text(t.label)),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _evType = v);
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickEventDate(true),
                        icon: const Icon(Icons.date_range, size: 17),
                        label: Text('من: ${formatIsoDate(_evStart)}'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickEventDate(false),
                        icon: const Icon(Icons.date_range, size: 17),
                        label: Text('إلى: ${formatIsoDate(_evEnd)}'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _addEvent,
                    icon: const Icon(Icons.add),
                    label: const Text('إضافة إلى التقويم'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'الإجازات والمواسم المسجلة (${widget.store.events.length})',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ...widget.store.events.map(
                  (ev) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      ev.name,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      '${formatIsoDate(ev.start)} ← ${formatIsoDate(ev.end)} • ${ev.type.label}',
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, size: 18),
                      color: AppTheme.seasonColor,
                      onPressed: () => widget.store.removeEvent(ev.id),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _RuleStepper extends StatelessWidget {
  const _RuleStepper({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final Color color;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(subtitle, style: const TextStyle(fontSize: 11.5)),
              ],
            ),
          ),
          IconButton(
            onPressed: value > 0 ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove_circle_outline),
            color: color,
          ),
          Text(
            '$value',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          IconButton(
            onPressed: value < 180 ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add_circle_outline),
            color: color,
          ),
        ],
      ),
    );
  }
}
