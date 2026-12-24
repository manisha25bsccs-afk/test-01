import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'catalog.dart';
import 'models.dart';

/// Bridges GroomGo's offline reminders to device-local notifications.
/// When the platform cannot display OS notifications (for example a plain
/// web browser), in-app notifications in [AppState] remain the source of truth.
class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  bool _available = false;

  Future<void> init() async {
    if (_initialized) return;
    try {
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const settings = InitializationSettings(android: android);
      final ok = await _plugin.initialize(settings: settings);
      _initialized = true;
      _available = ok ?? false;
      if (!kIsWeb && _available) {
        await _plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();
      }
    } catch (_) {
      _initialized = true;
      _available = false;
    }
  }

  Future<void> sync({
    required List<Booking> upcomingBookings,
    required List<RecurringSchedule> schedules,
    required List<Pet> pets,
    required bool enabled,
  }) async {
    if (!enabled) {
      if (_available) {
        try {
          await _plugin.cancelAll();
        } catch (_) {}
      }
      return;
    }
    // Browser notifications require a service worker; in-app list covers web.
    if (kIsWeb) return;
    await init();
    if (!_available) return;
    try {
      await _plugin.cancelAll();
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'groomgo_reminders',
          'GroomGo reminders',
          channelDescription: 'Upcoming appointments and recurring grooming',
          importance: Importance.high,
          priority: Priority.high,
        ),
      );
      var id = 1;
      final now = DateTime.now();
      String petName(String petId) => pets
          .firstWhere((p) => p.id == petId,
              orElse: () => const Pet(
                  id: '', name: 'your pet', animal: AnimalType.dog,
                  breed: '', ageYears: 0, weightKg: 0))
          .name;

      tz.TZDateTime scheduled(DateTime when) =>
          tz.TZDateTime.from(when.toUtc(), tz.UTC);

      for (final b in upcomingBookings.take(8)) {
        final when = b.date.subtract(const Duration(hours: 2));
        if (when.isAfter(now)) {
          await _plugin.zonedSchedule(
            id: id++,
            title: 'Grooming upcoming',
            body:
                '${petName(b.petId)}’s ${GroomCatalog.packageById(b.packageId).name} at ${b.timeSlot}',
            scheduledDate: scheduled(when),
            notificationDetails: details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        }
      }
      for (final s in schedules.where((s) => !s.paused).take(8)) {
        final when = s.nextDate
            .subtract(Duration(days: s.remindDaysBefore));
        if (when.isAfter(now)) {
          await _plugin.zonedSchedule(
            id: id++,
            title: 'Recurring grooming reminder',
            body:
                '${petName(s.petId)}’s ${s.frequency.toLowerCase()} session is coming up.',
            scheduledDate: scheduled(when),
            notificationDetails: details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        }
      }
    } catch (_) {
      // Scheduling failures never break offline persistence.
    }
  }
}
