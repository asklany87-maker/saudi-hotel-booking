import 'package:material_ui/material_ui.dart';

import '../data/saudi_calendar_data.dart';
import '../models/booking_models.dart';
import '../services/booking_store.dart';
import '../theme/app_theme.dart';

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key, required this.store});

  final BookingStore store;

  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  String _query = '';
  BookingStatus? _statusFilter;

  void _showDetails(BookingRequest r) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        final stColor = AppTheme.statusColor(r.status);
        final tierColor = AppTheme.tierColor(r.tier);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'طلب ${r.id}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    _Pill(label: r.status.label, color: stColor),
                  ],
                ),
                const SizedBox(height: 10),
                _Pill(
                  label: '${r.tier.label} (${r.requiredDays} أيام)',
                  color: tierColor,
                ),
                const SizedBox(height: 12),
                _DetailLine(label: 'الضيف', value: r.guestName),
                _DetailLine(label: 'الجوال', value: r.guestPhone),
                _DetailLine(
                  label: 'المنشأة',
                  value: '${r.propertyType}: ${r.propertyName} — ${r.city}',
                ),
                _DetailLine(
                  label: 'الإقامة',
                  value:
                      '${formatShortArabicDate(r.checkIn)} ← ${formatShortArabicDate(r.checkOut)} (${r.nights} ليالٍ)',
                ),
                _DetailLine(
                  label: 'التفاصيل',
                  value:
                      '${r.roomType} • ${r.rooms} غرف • ${r.adults} بالغين • ${r.children} أطفال',
                ),
                _DetailLine(
                  label: 'المهلة عند الطلب',
                  value: '${r.actualDays} يوم (المطلوب ${r.requiredDays} أيام)',
                ),
                if (r.notes.isNotEmpty)
                  _DetailLine(label: 'ملاحظات', value: r.notes),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          widget.store.updateStatus(r.id, BookingStatus.rejected);
                          Navigator.pop(ctx);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.seasonColor,
                        ),
                        child: const Text('رفض'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        onPressed: () {
                          widget.store.updateStatus(r.id, BookingStatus.approved);
                          Navigator.pop(ctx);
                        },
                        child: const Text('اعتماد'),
                      ),
                    ),
                  ],
                ),
                Center(
                  child: TextButton.icon(
                    onPressed: () {
                      widget.store.deleteRequest(r.id);
                      Navigator.pop(ctx);
                    },
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('حذف الطلب'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.seasonColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = widget.store.requests;
    final filtered = all.where((r) {
      if (_statusFilter != null && r.status != _statusFilter) return false;
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        final hay =
            '${r.id} ${r.guestName} ${r.propertyName} ${r.city} ${r.guestPhone}'
                .toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();

    final pending = all.where((r) => r.status == BookingStatus.pending).length;
    final approved =
        all.where((r) => r.status == BookingStatus.approved).length;
    final rejected =
        all.where((r) => r.status == BookingStatus.rejected).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Row(
          children: [
            _KpiCard(label: 'الإجمالي', count: all.length),
            const SizedBox(width: 8),
            _KpiCard(
              label: 'انتظار',
              count: pending,
              color: AppTheme.weekendColor,
            ),
            const SizedBox(width: 8),
            _KpiCard(
              label: 'معتمد',
              count: approved,
              color: AppTheme.successColor,
            ),
            const SizedBox(width: 8),
            _KpiCard(
              label: 'مرفوض',
              count: rejected,
              color: AppTheme.seasonColor,
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          onChanged: (v) => setState(() => _query = v.trim()),
          decoration: const InputDecoration(
            hintText: 'بحث برقم الطلب أو الاسم أو الفندق أو المدينة...',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          children: [
            ChoiceChip(
              label: const Text('الكل'),
              selected: _statusFilter == null,
              onSelected: (_) => setState(() => _statusFilter = null),
            ),
            ...BookingStatus.values.map(
              (s) => ChoiceChip(
                label: Text(s.label),
                selected: _statusFilter == s,
                onSelected: (_) => setState(() => _statusFilter = s),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(28),
              child: Center(
                child: Text('لا توجد طلبات مطابقة للبحث الحالي.'),
              ),
            ),
          )
        else
          ...filtered.map((r) {
            final tierColor = AppTheme.tierColor(r.tier);
            final statusColor = AppTheme.statusColor(r.status);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: InkWell(
                  onTap: () => _showDetails(r),
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${r.id} • ${r.guestName}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            _Pill(label: r.status.label, color: statusColor),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${r.propertyType}: ${r.propertyName} (${r.city})',
                          style: const TextStyle(fontSize: 12.5),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${formatIsoDate(r.checkIn)} ← ${formatIsoDate(r.checkOut)} (${r.nights} ليالٍ)',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            _Pill(
                              label: r.tier.shortLabel,
                              color: tierColor,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.count,
    this.color,
  });

  final String label;
  final int count;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          child: Column(
            children: [
              Text(label, style: const TextStyle(fontSize: 11.5)),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 104,
            child: Text(
              '$label:',
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 12.5)),
          ),
        ],
      ),
    );
  }
}
