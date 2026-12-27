import 'package:material_ui/material_ui.dart';

import '../data/saudi_calendar_data.dart';
import '../models/booking_models.dart';
import '../services/booking_store.dart';
import '../theme/app_theme.dart';

class NewBookingScreen extends StatefulWidget {
  const NewBookingScreen({
    super.key,
    required this.store,
    required this.onSubmitted,
    this.initialCheckIn,
    this.initialCity,
  });

  final BookingStore store;
  final VoidCallback onSubmitted;
  final DateTime? initialCheckIn;
  final String? initialCity;

  @override
  State<NewBookingScreen> createState() => _NewBookingScreenState();
}

class _NewBookingScreenState extends State<NewBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  late DateTime _requestDate;
  late DateTime _checkIn;
  late DateTime _checkOut;
  String _propertyType = 'فندق';
  String _city = 'الرياض';
  String _roomType = roomTypes.first;
  int _rooms = 1;
  int _adults = 2;
  int _children = 0;
  bool _allowExceptionCheck = false;
  bool _showNightBreakdown = true;

  final _propertyCtrl = TextEditingController();
  final _guestNameCtrl = TextEditingController();
  final _guestPhoneCtrl = TextEditingController();
  final _guestEmailCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _requestDate = widget.store.today;
    _checkIn = widget.initialCheckIn ?? _requestDate.add(const Duration(days: 23));
    _checkOut = _checkIn.add(const Duration(days: 2));
    if (widget.initialCity != null && saudiCities.contains(widget.initialCity)) {
      _city = widget.initialCity!;
    }
  }

  @override
  void didUpdateWidget(covariant NewBookingScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCheckIn != null &&
        widget.initialCheckIn != oldWidget.initialCheckIn) {
      setState(() {
        _checkIn = normalizeDate(widget.initialCheckIn!);
        _checkOut = _checkIn.add(const Duration(days: 2));
      });
    }
    if (widget.initialCity != null &&
        widget.initialCity != oldWidget.initialCity &&
        saudiCities.contains(widget.initialCity)) {
      setState(() => _city = widget.initialCity!);
    }
  }

  @override
  void dispose() {
    _propertyCtrl.dispose();
    _guestNameCtrl.dispose();
    _guestPhoneCtrl.dispose();
    _guestEmailCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate({
    required DateTime current,
    required DateTime firstDate,
    required DateTime lastDate,
    required ValueChanged<DateTime> onPicked,
  }) async {
    final safeCurrent = current.isBefore(firstDate)
        ? firstDate
        : (current.isAfter(lastDate) ? lastDate : current);
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(safeCurrent.year, safeCurrent.month, safeCurrent.day),
      firstDate: DateTime(firstDate.year, firstDate.month, firstDate.day),
      lastDate: DateTime(lastDate.year, lastDate.month, lastDate.day),
    );
    if (picked != null) {
      setState(() => onPicked(DateTime.utc(picked.year, picked.month, picked.day)));
    }
  }

  void _applyPreset({
    required String city,
    required String propType,
    required String propName,
    required DateTime req,
    required DateTime ci,
    required DateTime co,
  }) {
    setState(() {
      _city = city;
      _propertyType = propType;
      _propertyCtrl.text = propName;
      _requestDate = req;
      _checkIn = ci;
      _checkOut = co;
      _allowExceptionCheck = false;
    });
  }

  void _submit(StayEvaluation eval) {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final isException =
        !eval.eligible && widget.store.settings.allowException && _allowExceptionCheck;
    if (!eval.eligible && !isException) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تاريخ الحجز لا يستوفي المهلة النظامية المطلوبة.'),
        ),
      );
      return;
    }

    final req = widget.store.addRequest(
      requestDate: _requestDate,
      propertyType: _propertyType,
      propertyName: _propertyCtrl.text,
      city: _city,
      checkIn: _checkIn,
      checkOut: _checkOut,
      rooms: _rooms,
      adults: _adults,
      children: _children,
      roomType: _roomType,
      guestName: _guestNameCtrl.text,
      guestPhone: _guestPhoneCtrl.text.replaceAll(RegExp(r'\s+'), ''),
      guestEmail: _guestEmailCtrl.text,
      notes: _notesCtrl.text,
      eval: eval,
      isException: isException,
    );

    _guestNameCtrl.clear();
    _guestPhoneCtrl.clear();
    _guestEmailCtrl.clear();
    _notesCtrl.clear();
    setState(() => _allowExceptionCheck = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تم إرسال طلب الحجز بنجاح برقم ${req.id}')),
    );
    widget.onSubmitted();
  }

  @override
  Widget build(BuildContext context) {
    final eval = widget.store.evaluate(
      requestDate: _requestDate,
      checkIn: _checkIn,
      checkOut: _checkOut,
      city: _city,
    );
    final suggestions = hotelSuggestionsByCity[_city] ?? const [];
    final canSubmit = !eval.hasDateError &&
        (eval.eligible ||
            (widget.store.settings.allowException && _allowExceptionCheck));

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          _buildPresetsStrip(),
          const SizedBox(height: 12),
          _buildEvaluationCard(eval),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'بيانات المنشأة والتواريخ',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: 'فندق',
                        label: Text('فندق'),
                        icon: Icon(Icons.hotel_outlined),
                      ),
                      ButtonSegment(
                        value: 'منتجع',
                        label: Text('منتجع'),
                        icon: Icon(Icons.pool_outlined),
                      ),
                    ],
                    selected: {_propertyType},
                    onSelectionChanged: (s) =>
                        setState(() => _propertyType = s.first),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _city,
                    decoration: const InputDecoration(
                      labelText: 'المدينة / الوجهة',
                      prefixIcon: Icon(Icons.location_city_outlined),
                    ),
                    items: saudiCities
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(
                              isHaramainCity(c) ? '$c (رمضان = موسم)' : c,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _city = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _propertyCtrl,
                    decoration: const InputDecoration(
                      labelText: 'اسم الفندق أو المنتجع *',
                      hintText: 'مثال: فندق الريتز كارلتون الرياض',
                      prefixIcon: Icon(Icons.apartment_outlined),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'يرجى إدخال اسم الفندق أو المنتجع'
                        : null,
                  ),
                  if (suggestions.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: suggestions
                          .map(
                            (name) => ActionChip(
                              label: Text(
                                name,
                                style: const TextStyle(fontSize: 12),
                              ),
                              onPressed: () =>
                                  setState(() => _propertyCtrl.text = name),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: 16),
                  _DateFieldTile(
                    label: 'تاريخ تقديم الطلب',
                    value: formatArabicDate(_requestDate),
                    icon: Icons.edit_calendar_outlined,
                    onTap: () => _pickDate(
                      current: _requestDate,
                      firstDate: DateTime.utc(2026, 8, 1),
                      lastDate: DateTime.utc(2028, 12, 31),
                      onPicked: (d) => _requestDate = d,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _DateFieldTile(
                          label: 'تاريخ الدخول',
                          value: formatShortArabicDate(_checkIn),
                          icon: Icons.login_outlined,
                          onTap: () => _pickDate(
                            current: _checkIn,
                            firstDate: DateTime.utc(2026, 8, 1),
                            lastDate: DateTime.utc(2028, 12, 31),
                            onPicked: (d) {
                              _checkIn = d;
                              if (!_checkOut.isAfter(_checkIn)) {
                                _checkOut = _checkIn.add(const Duration(days: 2));
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _DateFieldTile(
                          label: 'تاريخ المغادرة',
                          value: formatShortArabicDate(_checkOut),
                          icon: Icons.logout_outlined,
                          onTap: () => _pickDate(
                            current: _checkOut,
                            firstDate: _checkIn.add(const Duration(days: 1)),
                            lastDate: DateTime.utc(2029, 2, 28),
                            onPicked: (d) => _checkOut = d,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: _roomType,
                    decoration: const InputDecoration(
                      labelText: 'نوع الوحدة',
                      prefixIcon: Icon(Icons.bed_outlined),
                    ),
                    items: roomTypes
                        .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _roomType = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _CounterTile(
                          label: 'الغرف',
                          value: _rooms,
                          min: 1,
                          onChanged: (v) => setState(() => _rooms = v),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _CounterTile(
                          label: 'البالغين',
                          value: _adults,
                          min: 1,
                          onChanged: (v) => setState(() => _adults = v),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _CounterTile(
                          label: 'الأطفال',
                          value: _children,
                          min: 0,
                          onChanged: (v) => setState(() => _children = v),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'بيانات مقدم الطلب',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _guestNameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'الاسم الكامل *',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'يرجى إدخال الاسم الكامل'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _guestPhoneCtrl,
                    keyboardType: TextInputType.phone,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(
                      labelText: 'رقم الجوال السعودي *',
                      hintText: '05xxxxxxxx',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: (v) {
                      final cleaned = (v ?? '').replaceAll(RegExp(r'\s+'), '');
                      final valid = RegExp(r'^05\d{8}$').hasMatch(cleaned) ||
                          RegExp(r'^\+?9665\d{8}$').hasMatch(cleaned);
                      return valid
                          ? null
                          : 'أدخل رقم جوال سعودي صحيح (05xxxxxxxx)';
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _guestEmailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(
                      labelText: 'البريد الإلكتروني (اختياري)',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _notesCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'ملاحظات أو طلبات خاصة (اختياري)',
                      prefixIcon: Icon(Icons.notes_outlined),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (!eval.hasDateError &&
              !eval.eligible &&
              widget.store.settings.allowException) ...[
            const SizedBox(height: 12),
            Card(
              child: CheckboxListTile(
                value: _allowExceptionCheck,
                onChanged: (v) =>
                    setState(() => _allowExceptionCheck = v ?? false),
                title: const Text(
                  'تسجيل كطلب استثنائي للمراجعة الإدارية',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                subtitle: const Text(
                  'يُستخدم عند عدم استيفاء المهلة الزمنية النظامية.',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: canSubmit ? () => _submit(eval) : null,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: const Icon(Icons.send_rounded),
            label: const Text(
              'إرسال طلب الحجز',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPresetsStrip() {
    final presets = [
      (
        label: 'يوم دراسي',
        color: AppTheme.schoolColor,
        onTap: () => _applyPreset(
              city: 'الرياض',
              propType: 'فندق',
              propName: 'فندق الريتز كارلتون الرياض',
              req: DateTime.utc(2027, 1, 16),
              ci: DateTime.utc(2027, 1, 19),
              co: DateTime.utc(2027, 1, 21),
            ),
      ),
      (
        label: 'ويك اند',
        color: AppTheme.weekendColor,
        onTap: () => _applyPreset(
              city: 'جدة',
              propType: 'منتجع',
              propName: 'منتجع موفنبيك النورس',
              req: DateTime.utc(2027, 1, 15),
              ci: DateTime.utc(2027, 1, 22),
              co: DateTime.utc(2027, 1, 24),
            ),
      ),
      (
        label: 'إجازة مطولة',
        color: AppTheme.weekendColor,
        onTap: () => _applyPreset(
              city: 'أبها',
              propType: 'منتجع',
              propName: 'منتجع قصر أبها',
              req: DateTime.utc(2027, 4, 4),
              ci: DateTime.utc(2027, 4, 11),
              co: DateTime.utc(2027, 4, 12),
            ),
      ),
      (
        label: 'رمضان مكة',
        color: AppTheme.seasonColor,
        onTap: () => _applyPreset(
              city: 'مكة المكرمة',
              propType: 'فندق',
              propName: 'فندق ساعة مكة فيرمونت',
              req: DateTime.utc(2027, 2, 1),
              ci: DateTime.utc(2027, 2, 12),
              co: DateTime.utc(2027, 2, 15),
            ),
      ),
      (
        label: 'رمضان جدة',
        color: AppTheme.schoolColor,
        onTap: () => _applyPreset(
              city: 'جدة',
              propType: 'فندق',
              propName: 'فندق روزوود جدة',
              req: DateTime.utc(2027, 2, 8),
              ci: DateTime.utc(2027, 2, 14),
              co: DateTime.utc(2027, 2, 16),
            ),
      ),
      (
        label: 'يوم التأسيس',
        color: AppTheme.seasonColor,
        onTap: () => _applyPreset(
              city: 'العلا',
              propType: 'منتجع',
              propName: 'منتجع هابيتاس العلا',
              req: DateTime.utc(2027, 2, 5),
              ci: DateTime.utc(2027, 2, 20),
              co: DateTime.utc(2027, 2, 23),
            ),
      ),
      (
        label: 'عيد الفطر',
        color: AppTheme.seasonColor,
        onTap: () => _applyPreset(
              city: 'المدينة المنورة',
              propType: 'فندق',
              propName: 'فندق أنوار المدينة موفنبيك',
              req: DateTime.utc(2027, 2, 20),
              ci: DateTime.utc(2027, 3, 8),
              co: DateTime.utc(2027, 3, 11),
            ),
      ),
      (
        label: 'عيد الأضحى',
        color: AppTheme.seasonColor,
        onTap: () => _applyPreset(
              city: 'الخبر',
              propType: 'منتجع',
              propName: 'منتجع شاطئ الغروب',
              req: DateTime.utc(2027, 4, 30),
              ci: DateTime.utc(2027, 5, 15),
              co: DateTime.utc(2027, 5, 18),
            ),
      ),
      (
        label: 'اليوم الوطني',
        color: AppTheme.seasonColor,
        onTap: () => _applyPreset(
              city: 'الطائف',
              propType: 'منتجع',
              propName: 'منتجع لمار الهدا',
              req: DateTime.utc(2027, 9, 8),
              ci: DateTime.utc(2027, 9, 23),
              co: DateTime.utc(2027, 9, 25),
            ),
      ),
    ];

    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: presets.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (_, i) {
          final p = presets[i];
          return ActionChip(
            label: Text(
              p.label,
              style: TextStyle(
                fontSize: 12,
                color: p.color,
                fontWeight: FontWeight.w600,
              ),
            ),
            side: BorderSide(color: p.color.withValues(alpha: 0.35)),
            backgroundColor: p.color.withValues(alpha: 0.08),
            onPressed: p.onTap,
          );
        },
      ),
    );
  }

  Widget _buildEvaluationCard(StayEvaluation eval) {
    final tierColor = AppTheme.tierColor(eval.tier);
    final verdictColor = eval.hasDateError
        ? AppTheme.weekendColor
        : (eval.eligible ? AppTheme.successColor : AppTheme.seasonColor);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'فحص أهلية موعد الحجز',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: tierColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: tierColor.withValues(alpha: 0.38)),
                  ),
                  child: Text(
                    eval.hasDateError ? 'تحقق من التواريخ' : eval.tier.shortLabel,
                    style: TextStyle(
                      fontSize: 12,
                      color: tierColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: verdictColor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: verdictColor.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        eval.hasDateError
                            ? Icons.warning_amber_rounded
                            : (eval.eligible
                                ? Icons.check_circle_outline
                                : Icons.cancel_outlined),
                        size: 18,
                        color: verdictColor,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          eval.hasDateError
                              ? 'تواريخ غير صالحة'
                              : (eval.eligible
                                  ? 'مطابق للشرط الزمني'
                                  : 'غير مطابق — المهلة غير كافية'),
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: verdictColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    eval.hasDateError
                        ? eval.errorMessage!
                        : (eval.eligible
                            ? 'المهلة المتوفرة (${eval.actualDays} يوم) تستوفي شرط «${eval.tier.label}» (${eval.requiredDays} أيام).'
                            : 'المتوفر ${eval.actualDays} يوم بينما يتطلب «${eval.tier.label}» التقديم قبل ${eval.requiredDays} أيام على الأقل (ينقص ${eval.shortfall} يوم).'),
                    style: const TextStyle(fontSize: 12, height: 1.4),
                  ),
                  if (!eval.hasDateError &&
                      !eval.eligible &&
                      eval.earliestCheckIn != null) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () {
                        setState(() {
                          final n = eval.nightsCount > 0 ? eval.nightsCount : 2;
                          _checkIn = eval.earliestCheckIn!;
                          _checkOut = _checkIn.add(Duration(days: n));
                        });
                      },
                      icon: const Icon(Icons.auto_fix_high, size: 16),
                      label: Text(
                        'تعديل لأقرب دخول متاح (${formatShortArabicDate(eval.earliestCheckIn!)})',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (!eval.hasDateError) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  _MetricChip(label: 'المطلوبة', value: '${eval.requiredDays}ي'),
                  const SizedBox(width: 8),
                  _MetricChip(label: 'المتوفرة', value: '${eval.actualDays}ي'),
                  const SizedBox(width: 8),
                  _MetricChip(label: 'الليالي', value: '${eval.nightsCount}'),
                ],
              ),
              if (eval.anyRamadanOutsideHaramain && !isHaramainCity(_city)) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryEmerald.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppTheme.primaryEmerald.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Text(
                    'ملاحظة: تقع بعض الليالي في رمضان، لكن بما أن المدينة ($_city) خارج مكة والمدينة فلا يُطبَّق شرط الموسم عليها.',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
              const SizedBox(height: 6),
              InkWell(
                onTap: () =>
                    setState(() => _showNightBreakdown = !_showNightBreakdown),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      const Text(
                        'تحليل الليالي التفصيلي',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        _showNightBreakdown
                            ? Icons.expand_less
                            : Icons.expand_more,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
              if (_showNightBreakdown)
                ...eval.nights.take(8).map((n) {
                  final c = AppTheme.tierColor(n.tier);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: c,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${formatArabicDate(n.date)} — ${n.reason}',
                            style: const TextStyle(fontSize: 12),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '${n.requiredDays}ي',
                          style: TextStyle(
                            fontSize: 12,
                            color: c,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ],
        ),
      ),
    );
  }
}

class _DateFieldTile extends StatelessWidget {
  const _DateFieldTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 19),
        ),
        child: Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

class _CounterTile extends StatelessWidget {
  const _CounterTile({
    required this.label,
    required this.value,
    required this.min,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 12)),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              InkWell(
                onTap: value > min ? () => onChanged(value - 1) : null,
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.remove_circle_outline, size: 18),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  '$value',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              InkWell(
                onTap: () => onChanged(value + 1),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.add_circle_outline, size: 18),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(label, style: const TextStyle(fontSize: 11.5)),
            Text(
              value,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
