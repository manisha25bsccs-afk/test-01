import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'catalog.dart';
import 'models.dart';

/// Offline-first local store. All data is persisted on-device via
/// SharedPreferences so the app works without a network connection.
class AppState extends ChangeNotifier {
  static const _key = 'groomgo_state_v1';

  String? _userName;
  String? _userEmail;
  String? _userPhone;
  bool _darkMode = false;
  bool _notificationsEnabled = true;
  bool _remindersEnabled = true;
  bool _hasSeenOnboarding = false;

  List<Pet> _pets = [];
  List<SavedAddress> _addresses = [];
  List<Booking> _bookings = [];
  List<RecurringSchedule> _schedules = [];
  List<AppNotification> _notifications = [];
  Map<String, int> _reviews = {};

  String? get userName => _userName;
  String? get userEmail => _userEmail;
  String? get userPhone => _userPhone;
  bool get isSignedIn => _userName != null;
  bool get darkMode => _darkMode;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get remindersEnabled => _remindersEnabled;
  bool get hasSeenOnboarding => _hasSeenOnboarding;
  List<Pet> get pets => List.unmodifiable(_pets);
  List<SavedAddress> get addresses => List.unmodifiable(_addresses);
  List<Booking> get bookings => List.unmodifiable(_bookings);
  List<RecurringSchedule> get schedules => List.unmodifiable(_schedules);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  Map<String, int> get reviews => Map.unmodifiable(_reviews);

  int get unreadNotifications =>
      _notifications.where((n) => !n.read).length;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) {
      _seed();
      await _persist();
      return;
    }
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      _userName = j['userName'] as String?;
      _userEmail = j['userEmail'] as String?;
      _userPhone = j['userPhone'] as String?;
      _darkMode = (j['darkMode'] as bool?) ?? false;
      _notificationsEnabled = (j['notificationsEnabled'] as bool?) ?? true;
      _remindersEnabled = (j['remindersEnabled'] as bool?) ?? true;
      _hasSeenOnboarding = (j['hasSeenOnboarding'] as bool?) ?? false;
      _pets = ((j['pets'] as List?) ?? [])
          .map((e) => Pet.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      _addresses = ((j['addresses'] as List?) ?? [])
          .map((e) => SavedAddress.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      _bookings = ((j['bookings'] as List?) ?? [])
          .map((e) => Booking.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      _schedules = ((j['schedules'] as List?) ?? [])
          .map(
              (e) => RecurringSchedule.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      _notifications = ((j['notifications'] as List?) ?? [])
          .map((e) => AppNotification.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      _reviews = ((j['reviews'] as Map?) ?? {}).map(
        (k, v) => MapEntry(k as String, (v as num).toInt()),
      );
      notifyListeners();
    } catch (_) {
      _seed();
      await _persist();
    }
  }

  void _seed() {
    _userName = 'Aarav Sharma';
    _userEmail = 'aarav@example.com';
    _userPhone = '+91 98765 43210';
    _pets = [
      const Pet(
        id: 'p1',
        name: 'Bella',
        animal: AnimalType.dog,
        breed: 'Shih Tzu',
        ageYears: 3,
        weightKg: 6.2,
        avatarColor: 0xFFFFB38A,
        notes: 'Gentle with ears; prefers morning appointments.',
      ),
      const Pet(
        id: 'p2',
        name: 'Milo',
        animal: AnimalType.cat,
        breed: 'British Shorthair',
        ageYears: 2,
        weightKg: 4.5,
        avatarColor: 0xFFB39DDB,
        notes: 'Nervous around dryers — use low heat.',
      ),
    ];
    _addresses = [
      const SavedAddress(
        id: 'a1',
        label: 'Home',
        house: '42, Sunrise Apartments',
        street: 'Green Park Main Road',
        city: 'Bengaluru',
        state: 'Karnataka',
        postalCode: '560016',
      ),
    ];
    final now = DateTime.now();
    _bookings = [
      Booking(
        id: 'b1',
        petId: 'p1',
        packageId: 'fresh-bath',
        serviceIds: const ['bath', 'nails'],
        date: now.add(const Duration(days: 2)),
        timeSlot: '10:30 AM',
        address: _addresses.first.full,
        groomerId: 'g1',
        total: 849,
        paymentMethod: 'UPI',
        status: BookingStatus.groomerAssigned,
      ),
      Booking(
        id: 'b2',
        petId: 'p2',
        packageId: 'tick-shield',
        serviceIds: const ['bath', 'ticks'],
        date: now.subtract(const Duration(days: 9)),
        timeSlot: '02:00 PM',
        address: _addresses.first.full,
        groomerId: 'g2',
        total: 1099,
        paymentMethod: 'Cash on Service',
        status: BookingStatus.completed,
        beforeNote: 'Light coat, slight matting behind ears.',
        afterNote: 'Fresh, fluffed and tick-protected; nails filed.',
      ),
    ];
    _schedules = [
      RecurringSchedule(
        id: 'r1',
        petId: 'p1',
        packageId: 'complete-care',
        frequency: 'Monthly',
        intervalDays: 28,
        nextDate: now.add(const Duration(days: 26)),
      ),
    ];
    _notifications = [
      AppNotification(
        id: 'n1',
        title: 'Groomer assigned',
        body: 'Ananya Rao is scheduled for Bella’s Fresh Bath.',
        time: now.subtract(const Duration(hours: 3)),
      ),
      AppNotification(
        id: 'n2',
        title: 'Grooming completed',
        body: 'Milo’s Tick Shield is complete. View before-and-after notes.',
        time: now.subtract(const Duration(days: 9)),
      ),
    ];
    _reviews = {'g2': 5};
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({
        'userName': _userName,
        'userEmail': _userEmail,
        'userPhone': _userPhone,
        'darkMode': _darkMode,
        'notificationsEnabled': _notificationsEnabled,
        'remindersEnabled': _remindersEnabled,
        'hasSeenOnboarding': _hasSeenOnboarding,
        'pets': _pets.map((p) => p.toJson()).toList(),
        'addresses': _addresses.map((a) => a.toJson()).toList(),
        'bookings': _bookings.map((b) => b.toJson()).toList(),
        'schedules': _schedules.map((s) => s.toJson()).toList(),
        'notifications': _notifications.map((n) => n.toJson()).toList(),
        'reviews': _reviews,
      }),
    );
    notifyListeners();
  }

  void _notify(String title, String body) {
    if (!_notificationsEnabled) return;
    _notifications.insert(
      0,
      AppNotification(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
        body: body,
        time: DateTime.now(),
      ),
    );
  }

  // ── Auth ──────────────────────────────────────────────────────────────
  Future<void> signIn(String name, String email, String phone) async {
    _userName = name.trim();
    _userEmail = email.trim();
    _userPhone = phone.trim();
    _notify('Welcome to GroomGo', 'Hello $_userName! Ready for a stress-free spa day?');
    await _persist();
  }

  Future<void> signOut() async {
    _userName = null;
    _userEmail = null;
    _userPhone = null;
    await _persist();
  }

  Future<void> updateProfile(String name, String email, String phone) async {
    _userName = name.trim();
    _userEmail = email.trim();
    _userPhone = phone.trim();
    await _persist();
  }

  Future<void> completeOnboarding() async {
    _hasSeenOnboarding = true;
    await _persist();
  }

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    await _persist();
  }

  Future<void> setNotificationsEnabled(bool value) async {
    _notificationsEnabled = value;
    await _persist();
  }

  Future<void> setRemindersEnabled(bool value) async {
    _remindersEnabled = value;
    await _persist();
  }

  // ── Pets ──────────────────────────────────────────────────────────────
  Future<void> addPet(Pet pet) async {
    _pets.add(pet);
    await _persist();
  }

  Future<void> updatePet(Pet pet) async {
    final i = _pets.indexWhere((p) => p.id == pet.id);
    if (i != -1) _pets[i] = pet;
    await _persist();
  }

  Future<void> deletePet(String id) async {
    _pets.removeWhere((p) => p.id == id);
    await _persist();
  }

  // ── Addresses ─────────────────────────────────────────────────────────
  Future<void> addAddress(SavedAddress address) async {
    _addresses.add(address);
    await _persist();
  }

  Future<void> updateAddress(SavedAddress address) async {
    final i = _addresses.indexWhere((a) => a.id == address.id);
    if (i != -1) _addresses[i] = address;
    await _persist();
  }

  Future<void> deleteAddress(String id) async {
    _addresses.removeWhere((a) => a.id == id);
    await _persist();
  }

  // ── Bookings ──────────────────────────────────────────────────────────
  String generateId(String prefix) =>
      '$prefix${DateTime.now().microsecondsSinceEpoch}';

  Future<Booking> createBooking({
    required String petId,
    required String packageId,
    required List<String> serviceIds,
    required DateTime date,
    required String timeSlot,
    required String address,
    required String groomerId,
    required String paymentMethod,
  }) async {
    final booking = Booking(
      id: generateId('b'),
      petId: petId,
      packageId: packageId,
      serviceIds: serviceIds,
      date: date,
      timeSlot: timeSlot,
      address: address,
      groomerId: groomerId,
      total: GroomCatalog.totalFor(serviceIds, packageId),
      paymentMethod: paymentMethod,
    );
    _bookings.insert(0, booking);
    final petName = _pets
        .firstWhere((p) => p.id == petId,
            orElse: () => const Pet(
                id: '', name: 'your pet', animal: AnimalType.dog, breed: '', ageYears: 0, weightKg: 0))
        .name;
    _notify('Booking confirmed', '$petName’s appointment on ${_fmtDate(date)} at $timeSlot.');
    if (groomerId != 'auto') {
      _notify('Groomer assigned', '${GroomCatalog.groomerById(groomerId).name} will groom $petName.');
    } else {
      _notify('Groomer assigned', 'A verified groomer will be matched automatically.');
    }
    await _persist();
    return booking;
  }

  Future<void> updateBooking(Booking booking) async {
    final i = _bookings.indexWhere((b) => b.id == booking.id);
    if (i != -1) _bookings[i] = booking;
    await _persist();
  }

  Future<void> advanceTracking(String bookingId) async {
    final i = _bookings.indexWhere((b) => b.id == bookingId);
    if (i == -1) return;
    const order = [
      BookingStatus.confirmed,
      BookingStatus.groomerAssigned,
      BookingStatus.onTheWay,
      BookingStatus.inProgress,
      BookingStatus.completed,
    ];
    final current = order.indexOf(_bookings[i].status);
    if (current == -1 || current >= order.length - 1) return;
    final next = order[current + 1];
    _bookings[i] = _bookings[i].copyWith(
      status: next,
      groomerId: _bookings[i].groomerId == 'auto' ? 'g1' : _bookings[i].groomerId,
      beforeNote: next == BookingStatus.inProgress
          ? (petName(_bookings[i].petId))
          : _bookings[i].beforeNote,
      afterNote: next == BookingStatus.completed
          ? 'Grooming finished safely. Coat brushed, nails trimmed and ready for cuddles.'
          : _bookings[i].afterNote,
    );
    _notify('Arrival update', 'Status: ${next.label} for ${petName(_bookings[i].petId)}.');
    await _persist();
  }

  Future<void> addReview(String bookingId, String groomerId, int rating, String feedback) async {
    final i = _bookings.indexWhere((b) => b.id == bookingId);
    if (i != -1) {
      _bookings[i] = _bookings[i].copyWith(rating: rating, review: feedback);
    }
    _reviews[groomerId] = rating;
    _notify('Thanks for your review!', 'Your feedback helps other pet owners.');
    await _persist();
  }

  // ── Recurring schedules ───────────────────────────────────────────────
  Future<void> addSchedule(RecurringSchedule schedule) async {
    _schedules.add(schedule);
    if (_remindersEnabled) {
      _notify('Recurring schedule saved', 'Next grooming on ${_fmtDate(schedule.nextDate)}.');
    }
    await _persist();
  }

  Future<void> toggleSchedulePause(String id) async {
    final i = _schedules.indexWhere((s) => s.id == id);
    if (i != -1) {
      _schedules[i] = RecurringSchedule(
        id: _schedules[i].id,
        petId: _schedules[i].petId,
        packageId: _schedules[i].packageId,
        frequency: _schedules[i].frequency,
        intervalDays: _schedules[i].intervalDays,
        nextDate: _schedules[i].nextDate,
        paused: !_schedules[i].paused,
      );
    }
    await _persist();
  }

  Future<void> deleteSchedule(String id) async {
    _schedules.removeWhere((s) => s.id == id);
    await _persist();
  }

  Future<void> markNotificationsRead() async {
    _notifications = _notifications
        .map((n) => AppNotification(
              id: n.id,
              title: n.title,
              body: n.body,
              time: n.time,
              read: true,
            ))
        .toList();
    await _persist();
  }

  String petName(String petId) => _pets
      .firstWhere((p) => p.id == petId,
          orElse: () => const Pet(
              id: '', name: 'Pet', animal: AnimalType.dog, breed: '', ageYears: 0, weightKg: 0))
      .name;

  static String _fmtDate(DateTime d) =>
      '${d.day}/${d.month}/${d.year}';
}
