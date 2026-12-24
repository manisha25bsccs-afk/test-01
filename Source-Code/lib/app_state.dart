import 'package:flutter/foundation.dart';
import 'catalog.dart';
import 'local_db.dart';
import 'models.dart';
import 'notification_service.dart';

/// Offline-first state store backed by [LocalDatabase].
/// All pets, bookings, photos, schedules, prices and settings survive restarts.
class AppState extends ChangeNotifier {
  final LocalDatabase _db;

  AppState({LocalDatabase? database}) : _db = database ?? LocalDatabase();

  LocalDatabase get database => _db;

  String? _userName;
  String? _userEmail;
  String? _userPhone;
  bool _darkMode = false;
  bool _notificationsEnabled = true;
  bool _remindersEnabled = true;
  bool _pushNotificationsEnabled = true;
  bool _hasSeenOnboarding = false;

  List<Pet> _pets = [];
  List<SavedAddress> _addresses = [];
  List<Booking> _bookings = [];
  List<RecurringSchedule> _schedules = [];
  List<AppNotification> _notifications = [];
  List<GroomPhoto> _photos = [];
  Map<String, int> _reviews = {};
  Map<String, double> _packagePrices = {};

  String? get userName => _userName;
  String? get userEmail => _userEmail;
  String? get userPhone => _userPhone;
  bool get isSignedIn => _userName != null;
  bool get darkMode => _darkMode;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get remindersEnabled => _remindersEnabled;
  bool get pushNotificationsEnabled => _pushNotificationsEnabled;
  bool get hasSeenOnboarding => _hasSeenOnboarding;
  List<Pet> get pets => List.unmodifiable(_pets);
  List<SavedAddress> get addresses => List.unmodifiable(_addresses);
  List<Booking> get bookings => List.unmodifiable(_bookings);
  List<RecurringSchedule> get schedules => List.unmodifiable(_schedules);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  List<GroomPhoto> get photos => List.unmodifiable(_photos);
  Map<String, int> get reviews => Map.unmodifiable(_reviews);
  Map<String, double> get packagePrices => Map.unmodifiable(_packagePrices);

  int get unreadNotifications =>
      _notifications.where((n) => !n.read).length;

  double priceForPackage(String packageId) =>
      GroomCatalog.priceFor(packageId, _packagePrices);

  List<Booking> get upcomingBookings {
    final list = _bookings
        .where((b) =>
            b.status != BookingStatus.completed &&
            b.status != BookingStatus.cancelled)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return list;
  }

  List<Booking> get historyBookings {
    final list = _bookings
        .where((b) =>
            b.status == BookingStatus.completed ||
            b.status == BookingStatus.cancelled)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  List<GroomPhoto> photosForPet(String petId) =>
      _photos.where((p) => p.petId == petId).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  List<GroomPhoto> photosForBooking(String bookingId) =>
      _photos.where((p) => p.bookingId == bookingId).toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

  Future<void> load() async {
    await _db.open();
    final settings = _db.readCollection('settings');
    if (settings.isEmpty && _db.readCollection('pets').isEmpty) {
      _seed();
      await _persist();
      return;
    }
    _userName = settings['userName'] as String?;
    _userEmail = settings['userEmail'] as String?;
    _userPhone = settings['userPhone'] as String?;
    _darkMode = (settings['darkMode'] as bool?) ?? false;
    _notificationsEnabled = (settings['notificationsEnabled'] as bool?) ?? true;
    _remindersEnabled = (settings['remindersEnabled'] as bool?) ?? true;
    _pushNotificationsEnabled =
        (settings['pushNotificationsEnabled'] as bool?) ?? true;
    _hasSeenOnboarding = (settings['hasSeenOnboarding'] as bool?) ?? false;

    _pets = _decodeCollection(_db.readCollection('pets'),
        (e) => Pet.fromJson(Map<String, dynamic>.from(e as Map)));
    _addresses = _decodeCollection(_db.readCollection('addresses'),
        (e) => SavedAddress.fromJson(Map<String, dynamic>.from(e as Map)));
    _bookings = _decodeCollection(_db.readCollection('bookings'),
        (e) => Booking.fromJson(Map<String, dynamic>.from(e as Map)));
    _schedules = _decodeCollection(_db.readCollection('schedules'),
        (e) => RecurringSchedule.fromJson(Map<String, dynamic>.from(e as Map)));
    _notifications = _decodeCollection(_db.readCollection('notifications'),
        (e) => AppNotification.fromJson(Map<String, dynamic>.from(e as Map)));
    _photos = _decodeCollection(_db.readCollection('photos'),
        (e) => GroomPhoto.fromJson(Map<String, dynamic>.from(e as Map)))
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _reviews = _db.readCollection('reviews').map(
          (k, v) => MapEntry(k, (v as num).toInt()),
        );
    _packagePrices = _db.readCollection('packagePrices').map(
          (k, v) => MapEntry(k, (v as num).toDouble()),
        );
    notifyListeners();
  }

  static List<T> _decodeCollection<T>(
    Map<String, dynamic> collection,
    T Function(Object?) decoder,
  ) {
    final values = collection.values.where((v) => v != null).toList();
    // Preserve insertion order when keys are numeric legacy indices.
    final numeric = values.isNotEmpty &&
        collection.keys.every((k) => int.tryParse(k) != null);
    if (numeric) {
      final sortedKeys = collection.keys.toList()
        ..sort((a, b) => int.parse(a).compareTo(int.parse(b)));
      return sortedKeys.map((k) => decoder(collection[k])).toList();
    }
    return values.map(decoder).toList();
  }

  static Map<String, dynamic> _encodeList<T>(
    List<T> items,
    Map<String, dynamic> Function(T) toJson,
  ) =>
      {
        for (var i = 0; i < items.length; i++) 'item_$i': toJson(items[i]),
      };

  void _seed() {
    _userName = 'Aarav Sharma';
    _userEmail = 'aarav@example.com';
    _userPhone = '+91 98765 43210';
    _darkMode = false;
    _notificationsEnabled = true;
    _remindersEnabled = true;
    _pushNotificationsEnabled = true;
    _hasSeenOnboarding = false;
    _packagePrices = {};
    _reviews = {'g2': 5};
    _pets = [
      const Pet(
        id: 'p1',
        name: 'Bella',
        animal: AnimalType.dog,
        breed: 'Shih Tzu',
        ageYears: 3,
        weightKg: 6.2,
        gender: PetGender.female,
        avatarColor: 0xFFFFB38A,
        notes: 'Gentle with ears; prefers morning appointments.',
        groomingPreferences: 'Puppy cut, low-heat dry, lavender shampoo',
        allergies: 'Sensitive skin — fragrance-free products only',
        specialInstructions: 'Hold paws gently; nervous around loud clippers.',
      ),
      const Pet(
        id: 'p2',
        name: 'Milo',
        animal: AnimalType.cat,
        breed: 'British Shorthair',
        ageYears: 2,
        weightKg: 4.5,
        gender: PetGender.male,
        avatarColor: 0xFFB39DDB,
        notes: 'Nervous around dryers — use low heat.',
        groomingPreferences: 'Light comb, nail trim only, no full bath',
        allergies: 'None reported',
        specialInstructions: 'Keep carrier nearby and allow short breaks.',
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
        packageId: 'basic-bath',
        serviceIds: const ['bath', 'nails'],
        date: now.add(const Duration(days: 2)),
        timeSlot: '10:30 AM',
        address: _addresses.first.full,
        groomerId: 'g1',
        total: 849,
        paymentMethod: 'UPI',
        status: BookingStatus.groomerAssigned,
        specialInstructions: 'Please use fragrance-free shampoo for Bella.',
      ),
      Booking(
        id: 'b2',
        petId: 'p2',
        packageId: 'tick-treatment',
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
        specialInstructions: 'Low-heat dryer, short breaks.',
      ),
    ];
    _schedules = [
      RecurringSchedule(
        id: 'r1',
        petId: 'p1',
        packageId: 'full-grooming',
        frequency: 'Monthly',
        intervalDays: 28,
        nextDate: now.add(const Duration(days: 26)),
        preferredTimeSlot: '10:30 AM',
        remindDaysBefore: 2,
      ),
    ];
    _notifications = [
      AppNotification(
        id: 'n1',
        title: 'Groomer assigned',
        body: 'Ananya Rao is scheduled for Bella’s Basic Bath.',
        time: now.subtract(const Duration(hours: 3)),
      ),
      AppNotification(
        id: 'n2',
        title: 'Grooming completed',
        body: 'Milo’s Tick Treatment is complete. View before-and-after photos.',
        time: now.subtract(const Duration(days: 9)),
      ),
    ];
    _photos = [
      GroomPhoto(
        id: 'ph1',
        petId: 'p2',
        bookingId: 'b2',
        stage: PhotoStage.before,
        imageData: 'asset:assets/images/sample_pet_before.png',
        caption: 'Sample illustration: before grooming',
        createdAt: now.subtract(const Duration(days: 9, hours: 2)),
        isSample: true,
      ),
      GroomPhoto(
        id: 'ph2',
        petId: 'p2',
        bookingId: 'b2',
        stage: PhotoStage.after,
        imageData: 'asset:assets/images/sample_pet_after.png',
        caption: 'Sample illustration: after grooming',
        createdAt: now.subtract(const Duration(days: 9)),
        isSample: true,
      ),
    ];
  }

  Future<void> _persist() async {
    await _db.writeDocument({
      'schemaVersion': LocalDatabase.schemaVersion,
      'collections': {
        'settings': {
          'userName': _userName,
          'userEmail': _userEmail,
          'userPhone': _userPhone,
          'darkMode': _darkMode,
          'notificationsEnabled': _notificationsEnabled,
          'remindersEnabled': _remindersEnabled,
          'pushNotificationsEnabled': _pushNotificationsEnabled,
          'hasSeenOnboarding': _hasSeenOnboarding,
        },
        'pets': _encodeList(_pets, (p) => p.toJson()),
        'addresses': _encodeList(_addresses, (a) => a.toJson()),
        'bookings': _encodeList(_bookings, (b) => b.toJson()),
        'schedules': _encodeList(_schedules, (s) => s.toJson()),
        'notifications': _encodeList(_notifications, (n) => n.toJson()),
        'photos': _encodeList(_photos, (p) => p.toJson()),
        'packagePrices': _packagePrices,
        'reviews': _reviews,
      },
    });
    // Schedule OS/local notifications only when enabled.
    if (_pushNotificationsEnabled && _notificationsEnabled) {
      // ignore: discarded_futures
      _syncLocalNotifications();
    }
    notifyListeners();
  }

  void _notify(String title, String body) {
    if (!_notificationsEnabled) return;
    _notifications.insert(
      0,
      AppNotification(
        id: generateId('n'),
        title: title,
        body: body,
        time: DateTime.now(),
      ),
    );
  }

  Future<void> _syncLocalNotifications() async {
    try {
      await NotificationService.instance.sync(
        upcomingBookings: upcomingBookings,
        schedules: _schedules,
        pets: _pets,
        enabled: _notificationsEnabled && _pushNotificationsEnabled,
      );
    } catch (_) {
      // Local notification plugin unavailable — in-app notifications remain.
    }
  }

  // ── Auth & settings ───────────────────────────────────────────────────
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

  Future<void> setPushNotificationsEnabled(bool value) async {
    _pushNotificationsEnabled = value;
    await _persist();
  }

  // ── Configurable package prices ───────────────────────────────────────
  Future<void> setPackagePrice(String packageId, double price) async {
    final id = GroomCatalog.resolvePackageId(packageId);
    if (price <= 0) return;
    _packagePrices[id] = price;
    await _persist();
  }

  Future<void> resetPackagePrices() async {
    _packagePrices.clear();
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
    _photos.removeWhere((p) => p.petId == id);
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
    String? specialInstructions,
  }) async {
    final booking = Booking(
      id: generateId('b'),
      petId: petId,
      packageId: GroomCatalog.resolvePackageId(packageId),
      serviceIds: serviceIds,
      date: date,
      timeSlot: timeSlot,
      address: address,
      groomerId: groomerId,
      total: GroomCatalog.totalFor(
        serviceIds,
        packageId,
        priceOverrides: _packagePrices,
      ),
      paymentMethod: paymentMethod,
      specialInstructions: specialInstructions?.trim().isEmpty == true
          ? null
          : specialInstructions?.trim(),
    );
    _bookings.insert(0, booking);
    final petName = petNameFor(petId);
    _notify('Booking confirmed',
        '$petName’s appointment on ${_fmtDate(date)} at $timeSlot.');
    if (groomerId != 'auto') {
      _notify('Groomer assigned',
          '${GroomCatalog.groomerById(groomerId).name} will groom $petName.');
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
          ? 'Pre-service check completed for ${petNameFor(_bookings[i].petId)}.'
          : _bookings[i].beforeNote,
      afterNote: next == BookingStatus.completed
          ? 'Grooming finished safely. Coat brushed, nails trimmed and ready for cuddles.'
          : _bookings[i].afterNote,
    );
    _notify('Arrival update',
        'Status: ${next.label} for ${petNameFor(_bookings[i].petId)}.');
    await _persist();
  }

  Future<void> addReview(
      String bookingId, String groomerId, int rating, String feedback) async {
    final i = _bookings.indexWhere((b) => b.id == bookingId);
    if (i != -1) {
      _bookings[i] = _bookings[i].copyWith(rating: rating, review: feedback);
    }
    _reviews[groomerId] = rating;
    _notify('Thanks for your review!', 'Your feedback helps other pet owners.');
    await _persist();
  }

  // ── Photos ────────────────────────────────────────────────────────────
  Future<void> addPhoto(GroomPhoto photo) async {
    _photos.insert(0, photo);
    await _persist();
  }

  Future<void> deletePhoto(String id) async {
    _photos.removeWhere((p) => p.id == id);
    await _persist();
  }

  // ── Recurring schedules ───────────────────────────────────────────────
  Future<void> addSchedule(RecurringSchedule schedule) async {
    _schedules.add(schedule);
    if (_remindersEnabled) {
      _notify('Recurring schedule saved',
          'Next grooming on ${_fmtDate(schedule.nextDate)}.');
    }
    await _persist();
  }

  Future<void> updateSchedule(RecurringSchedule schedule) async {
    final i = _schedules.indexWhere((s) => s.id == schedule.id);
    if (i != -1) _schedules[i] = schedule;
    await _persist();
  }

  Future<void> toggleSchedulePause(String id) async {
    final i = _schedules.indexWhere((s) => s.id == id);
    if (i != -1) _schedules[i] = _schedules[i].copyWith(paused: !_schedules[i].paused);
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

  /// Creates in-app reminder entries for bookings/schedules due soon.
  /// Idempotent: one reminder per entity per scheduled day.
  Future<void> checkReminders({DateTime? now}) async {
    if (!_remindersEnabled || !_notificationsEnabled) return;
    final today = now ?? DateTime.now();
    final dayKey = '${today.year}-${today.month}-${today.day}';
    var changed = false;
    for (final b in upcomingBookings) {
      final days = b.date.difference(DateTime(today.year, today.month, today.day)).inDays;
      if (days <= 1 && days >= 0) {
        final id = 'rem_b_${b.id}_$dayKey';
        if (!_notifications.any((n) => n.id == id)) {
          _notifications.insert(
            0,
            AppNotification(
              id: id,
              title: 'Upcoming grooming reminder',
              body: '${petNameFor(b.petId)}’s ${GroomCatalog.packageById(b.packageId).name} is on ${_fmtDate(b.date)} at ${b.timeSlot}.',
              time: today,
            ),
          );
          changed = true;
        }
      }
    }
    for (final s in _schedules.where((s) => !s.paused)) {
      final days = s.nextDate.difference(DateTime(today.year, today.month, today.day)).inDays;
      if (days <= s.remindDaysBefore && days >= 0) {
        final id = 'rem_s_${s.id}_$dayKey';
        if (!_notifications.any((n) => n.id == id)) {
          _notifications.insert(
            0,
            AppNotification(
              id: id,
              title: 'Recurring schedule reminder',
              body: '${petNameFor(s.petId)}’s ${s.frequency.toLowerCase()} grooming is due ${_fmtDate(s.nextDate)} at ${s.preferredTimeSlot}.',
              time: today,
            ),
          );
          changed = true;
        }
      }
    }
    if (changed) await _persist();
  }

  String petNameFor(String petId) => _pets
      .firstWhere((p) => p.id == petId,
          orElse: () => const Pet(
              id: '', name: 'Pet', animal: AnimalType.dog, breed: '', ageYears: 0, weightKg: 0))
      .name;

  String petName(String petId) => petNameFor(petId);

  static String _fmtDate(DateTime d) => '${d.day}/${d.month}/${d.year}';
}
