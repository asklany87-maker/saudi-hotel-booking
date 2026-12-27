import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../data/saudi_calendar_data.dart';
import '../models/booking_models.dart';
import 'booking_rule_engine.dart';

class BookingStore extends ChangeNotifier {
  BookingStore({DateTime? nowOverride})
      : _now = normalizeDate(nowOverride ?? DateTime.now()),
        _settings = const BookingRuleSettings(),
        _events = defaultSaudiEvents() {
    _requests = sampleBookingRequests(_now);
  }

  final DateTime _now;
  BookingRuleSettings _settings;
  List<CalendarEvent> _events;
  late List<BookingRequest> _requests;
  File? _storageFile;

  DateTime get today => _now;
  BookingRuleSettings get settings => _settings;
  List<CalendarEvent> get events => List.unmodifiable(_events);
  List<BookingRequest> get requests => List.unmodifiable(_requests);

  Future<void> initLocalPersistence() async {
    try {
      final dir = Directory('${Directory.systemTemp.path}/saudi_hotel_booking');
      if (!dir.existsSync()) dir.createSync(recursive: true);
      _storageFile = File('${dir.path}/store.json');
      if (_storageFile!.existsSync()) {
        final raw = await _storageFile!.readAsString();
        final data = jsonDecode(raw) as Map<String, dynamic>;
        if (data['settings'] is Map<String, dynamic>) {
          _settings = BookingRuleSettings.fromJson(
            data['settings'] as Map<String, dynamic>,
          );
        }
        if (data['events'] is List<dynamic>) {
          _events = (data['events'] as List<dynamic>)
              .map((e) => CalendarEvent.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        if (data['requests'] is List<dynamic>) {
          _requests = (data['requests'] as List<dynamic>)
              .map((e) => BookingRequest.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        notifyListeners();
      }
    } catch (_) {
      // Continue cleanly in memory if local storage is unavailable.
    }
  }

  Future<void> _persist() async {
    final file = _storageFile;
    if (file == null) return;
    try {
      final payload = jsonEncode({
        'settings': _settings.toJson(),
        'events': _events.map((e) => e.toJson()).toList(),
        'requests': _requests.map((r) => r.toJson()).toList(),
      });
      await file.writeAsString(payload);
    } catch (_) {}
  }

  StayEvaluation evaluate({
    required DateTime requestDate,
    required DateTime checkIn,
    required DateTime checkOut,
    required String city,
  }) {
    return BookingRuleEngine.evaluateStay(
      requestDate: requestDate,
      checkIn: checkIn,
      checkOut: checkOut,
      city: city,
      settings: _settings,
      events: _events,
    );
  }

  NightClassification classifyDate(DateTime date, String city) {
    return BookingRuleEngine.classifyDate(
      date: date,
      city: city,
      settings: _settings,
      events: _events,
    );
  }

  void updateSettings(BookingRuleSettings next) {
    _settings = next;
    notifyListeners();
    _persist();
  }

  void addEvent(CalendarEvent event) {
    _events = [..._events, event]..sort((a, b) => a.start.compareTo(b.start));
    notifyListeners();
    _persist();
  }

  void removeEvent(String id) {
    _events = _events.where((e) => e.id != id).toList();
    notifyListeners();
    _persist();
  }

  void resetDefaults() {
    _settings = const BookingRuleSettings();
    _events = defaultSaudiEvents();
    notifyListeners();
    _persist();
  }

  BookingRequest addRequest({
    required DateTime requestDate,
    required String propertyType,
    required String propertyName,
    required String city,
    required DateTime checkIn,
    required DateTime checkOut,
    required int rooms,
    required int adults,
    required int children,
    required String roomType,
    required String guestName,
    required String guestPhone,
    required String guestEmail,
    required String notes,
    required StayEvaluation eval,
    required bool isException,
  }) {
    int maxId = 1000;
    for (final r in _requests) {
      final numPart = int.tryParse(r.id.replaceAll(RegExp(r'[^0-9]'), ''));
      if (numPart != null && numPart > maxId) maxId = numPart;
    }
    final req = BookingRequest(
      id: 'REQ-${maxId + 1}',
      requestDate: normalizeDate(requestDate),
      propertyType: propertyType,
      propertyName: propertyName.trim(),
      city: city,
      checkIn: normalizeDate(checkIn),
      checkOut: normalizeDate(checkOut),
      nights: eval.nightsCount,
      rooms: rooms,
      adults: adults,
      children: children,
      roomType: roomType,
      guestName: guestName.trim(),
      guestPhone: guestPhone.trim(),
      guestEmail: guestEmail.trim(),
      notes: notes.trim(),
      tier: eval.tier,
      requiredDays: eval.requiredDays,
      actualDays: eval.actualDays,
      reasons: eval.reasons,
      status: BookingStatus.pending,
      isException: isException,
    );
    _requests = [req, ..._requests];
    notifyListeners();
    _persist();
    return req;
  }

  void updateStatus(String id, BookingStatus status) {
    final idx = _requests.indexWhere((r) => r.id == id);
    if (idx == -1) return;
    _requests[idx].status = status;
    notifyListeners();
    _persist();
  }

  void deleteRequest(String id) {
    _requests = _requests.where((r) => r.id != id).toList();
    notifyListeners();
    _persist();
  }
}
