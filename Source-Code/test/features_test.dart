import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:groom_go/app_state.dart';
import 'package:groom_go/arrival_tracking.dart';
import 'package:groom_go/catalog.dart';
import 'package:groom_go/local_db.dart';
import 'package:groom_go/main.dart';
import 'package:groom_go/models.dart';
import 'package:groom_go/notification_service.dart';
import 'package:groom_go/photos_screen.dart';
import 'package:groom_go/schedule_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Five named packages and legacy aliases resolve correctly', () {
    expect(
      GroomCatalog.packages.map((p) => p.id).toList(),
      [
        'basic-bath',
        'full-grooming',
        'nail-care',
        'tick-treatment',
        'premium-spa',
      ],
    );
    expect(GroomCatalog.resolvePackageId('fresh-bath'), 'basic-bath');
    expect(GroomCatalog.resolvePackageId('complete-care'), 'full-grooming');
    expect(GroomCatalog.resolvePackageId('tick-shield'), 'tick-treatment');
    expect(GroomCatalog.resolvePackageId('pamper-day'), 'premium-spa');
    expect(
      GroomCatalog.priceFor('fresh-bath', const {'basic-bath': 799}),
      799,
    );
    expect(
      GroomCatalog.totalFor(['bath', 'nails'], 'fresh-bath',
          priceOverrides: const {'basic-bath': 799}),
      799,
    );
  });

  test('Sample groomer profiles are clearly marked with portrait assets', () {
    for (final g in GroomCatalog.groomers) {
      expect(g.isSample, isTrue);
      expect(g.photoAsset, startsWith('assets/images/groomer_'));
      expect(g.email, endsWith('@groomgo.example'));
      expect(g.phone, contains('sample'));
    }
  });

  test('Pet and GroomPhoto models round-trip care fields', () {
    final pet = Pet(
      id: 'p9',
      name: 'Coco',
      animal: AnimalType.cat,
      breed: 'Persian',
      ageYears: 4,
      weightKg: 3.8,
      gender: PetGender.female,
      photoData: 'asset:assets/images/sample_pet_after.png',
      groomingPreferences: 'Wide-tooth comb only',
      allergies: 'Sensitive to strong fragrance',
      specialInstructions: 'Use a towel wrap between bursts',
    );
    final decoded = Pet.fromJson(pet.toJson());
    expect(decoded.gender, PetGender.female);
    expect(decoded.groomingPreferences, 'Wide-tooth comb only');
    expect(decoded.allergies, 'Sensitive to strong fragrance');
    expect(decoded.specialInstructions, 'Use a towel wrap between bursts');
    expect(decoded.photoData, 'asset:assets/images/sample_pet_after.png');
    expect(decoded.copyWith(name: 'Coco II').name, 'Coco II');

    final photo = GroomPhoto(
      id: 'ph9',
      petId: 'p9',
      bookingId: 'b9',
      stage: PhotoStage.after,
      imageData: 'data:image/png;base64,AAAA',
      createdAt: DateTime(2026, 12, 24),
    );
    final decodedPhoto = GroomPhoto.fromJson(photo.toJson());
    expect(decodedPhoto.stage, PhotoStage.after);
    expect(decodedPhoto.bookingId, 'b9');
    expect(decodedPhoto.isSample, isFalse);
  });

  test('LocalDatabase persists state across AppState restarts', () async {
    final first = AppState();
    await first.load();
    await first.setPackagePrice('basic-bath', 799);
    await first.updateProfile('Test User', 'test@example.com', '+91 90000 00000');
    await first.addPet(
      const Pet(
        id: 'p_new',
        name: 'Rex',
        animal: AnimalType.dog,
        breed: 'Beagle',
        ageYears: 5,
        weightKg: 11.4,
        gender: PetGender.male,
        allergies: 'Chicken shampoo',
        specialInstructions: 'Hold tail gently',
      ),
    );
    final booking = await first.createBooking(
      petId: 'p_new',
      packageId: 'full-grooming',
      serviceIds: const ['bath', 'haircut', 'nails', 'ears'],
      date: DateTime.now().add(const Duration(days: 5)),
      timeSlot: '12:00 PM',
      address: '12 Test Street, Bengaluru - 560001',
      groomerId: 'g1',
      paymentMethod: 'UPI',
      specialInstructions: 'Call at the gate',
    );
    await first.addSchedule(
      RecurringSchedule(
        id: 'r_new',
        petId: 'p_new',
        packageId: 'premium-spa',
        frequency: 'Every 2 weeks',
        intervalDays: 14,
        nextDate: DateTime.now().add(const Duration(days: 14)),
        preferredTimeSlot: '04:00 PM',
        remindDaysBefore: 3,
      ),
    );
    await first.addPhoto(
      GroomPhoto(
        id: 'ph_new',
        petId: 'p_new',
        bookingId: booking.id,
        stage: PhotoStage.before,
        imageData: 'data:image/png;base64,AAAA',
        createdAt: DateTime.now(),
      ),
    );

    final second = AppState(database: LocalDatabase());
    await second.load();
    expect(second.userName, 'Test User');
    expect(second.priceForPackage('basic-bath'), 799);
    expect(second.pets.any((p) => p.name == 'Rex' && p.gender == PetGender.male),
        isTrue);
    expect(
      second.bookings.any((b) => b.id == booking.id &&
          b.specialInstructions == 'Call at the gate'),
      isTrue,
    );
    expect(
      second.schedules.any((s) => s.id == 'r_new' &&
          s.preferredTimeSlot == '04:00 PM' &&
          s.remindDaysBefore == 3),
      isTrue,
    );
    expect(second.photosForBooking(booking.id).length, 1);
    expect(second.database.isOpen, isTrue);
  });

  test('Booking tracking advances through demo stages and is idempotent', () async {
    final state = AppState();
    await state.load();
    final booking = state.bookings.firstWhere((b) => b.id == 'b1');
    expect(booking.status, BookingStatus.groomerAssigned);
    await state.advanceTracking(booking.id);
    expect(state.bookings.firstWhere((b) => b.id == 'b1').status,
        BookingStatus.onTheWay);
    await state.advanceTracking(booking.id);
    expect(state.bookings.firstWhere((b) => b.id == 'b1').status,
        BookingStatus.inProgress);
    await state.advanceTracking(booking.id);
    expect(state.bookings.firstWhere((b) => b.id == 'b1').status,
        BookingStatus.completed);
    await state.advanceTracking(booking.id);
    expect(state.bookings.firstWhere((b) => b.id == 'b1').status,
        BookingStatus.completed);
    expect(state.historyBookings.any((b) => b.id == 'b1'), isTrue);
  });

  test('Reminder checks create one notification per entity per day', () async {
    final state = AppState();
    await state.load();
    final today = DateTime.now();
    await state.addSchedule(
      RecurringSchedule(
        id: 'r_soon',
        petId: 'p1',
        packageId: 'basic-bath',
        frequency: 'Weekly',
        intervalDays: 7,
        nextDate: today.add(const Duration(days: 1)),
        remindDaysBefore: 2,
        preferredTimeSlot: '09:00 AM',
      ),
    );
    await state.checkReminders(now: today);
    final firstCount = state.notifications.length;
    await state.checkReminders(now: today);
    expect(state.notifications.length, firstCount);
    expect(
      state.notifications.any((n) => n.title.contains('Recurring schedule reminder')),
      isTrue,
    );
  });

  testWidgets('Booking flow validates and confirms a new appointment',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 4200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final state = AppState();
    await state.load();
    await tester.pumpWidget(GroomGoApp(state: state, showIntro: false));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Book grooming'), findsOneWidget);
    expect(
      find.textContaining('Special instructions (optional)'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byWidgetPredicate((w) =>
          w is TextField && w.decoration?.labelText == 'Full service address'),
      '',
    );
    await tester.tap(find.text('Confirm booking'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a complete service address.'), findsOneWidget);

    await tester.enterText(
      find.byWidgetPredicate((w) =>
          w is TextField && w.decoration?.labelText == 'Full service address'),
      '9 Example Road, Bengaluru - 560001',
    );
    await tester.tap(find.text('Confirm booking'));
    await tester.pumpAndSettle();
    expect(find.text('You’re all set!'), findsOneWidget);
    expect(find.text('Track groomer arrival (demo)'), findsOneWidget);
    expect(state.bookings.length, 3);
  });

  testWidgets('Arrival tracking displays demo map and advances status',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final state = AppState();
    await state.load();
    final booking = state.bookings.firstWhere((b) => b.id == 'b1');
    await tester.pumpWidget(
      MaterialApp(
        home: ArrivalTrackingScreen(state: state, booking: booking),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Simulation mode'), findsNothing);
    expect(find.textContaining('Simulation mode'), findsOneWidget);
    expect(find.text('DEMO MAP · NOT LIVE GPS'), findsNothing);
    expect(find.byType(DemoArrivalMap), findsOneWidget);
    expect(find.text('Advance demo status'), findsOneWidget);
    await tester.tap(find.text('Advance demo status'));
    await tester.pumpAndSettle();
    expect(
      state.bookings.firstWhere((b) => b.id == 'b1').status,
      BookingStatus.onTheWay,
    );
  });

  testWidgets('Photo gallery and comparison render sample before/after',
      (WidgetTester tester) async {
    final state = AppState();
    await state.load();
    await tester.pumpWidget(
      MaterialApp(
        home: GroomingPhotosScreen(state: state, initialPetId: 'p2'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsOneWidget);
    expect(find.textContaining('sample'), findsWidgets);

    await tester.tap(find.text('Compare'));
    await tester.pumpAndSettle();
    expect(find.text('Before'), findsOneWidget);
    expect(find.text('After'), findsOneWidget);

    await tester.tap(find.text('Upload'));
    await tester.pumpAndSettle();
    expect(find.text('Choose photo from gallery'), findsOneWidget);
  });

  testWidgets('Schedule screen shows breed advice and active plans',
      (WidgetTester tester) async {
    final state = AppState();
    await state.load();
    await tester.pumpWidget(
      MaterialApp(
        home: ScheduleScreen(state: state, startBooking: (_) {}),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Breed recommendations'), findsOneWidget);
    expect(find.text('Active recurring plans'), findsOneWidget);
    expect(find.textContaining('Shih Tzu'), findsOneWidget);
  });

  test('LocalDatabase migrates flat v1 SharedPreferences state to v2 collections',
      () async {
    SharedPreferences.setMockInitialValues({
      'groomgo_state_v1': jsonEncode({
        'userName': 'Legacy Owner',
        'darkMode': true,
        'pets': [
          {
            'id': 'p_legacy',
            'name': 'Mochi',
            'animal': 'cat',
            'breed': 'Persian',
            'ageYears': 3,
            'weightKg': 4.2,
          },
        ],
        'bookings': [],
      }),
    });
    final db = LocalDatabase();
    await db.open();
    final settings = db.readCollection('settings');
    final pets = db.readCollection('pets');
    expect(settings['userName'], 'Legacy Owner');
    expect(settings['darkMode'], isTrue);
    expect(settings['hasSeenOnboarding'], isFalse);
    expect(settings['pushNotificationsEnabled'], isTrue);
    expect(pets['0']['name'], 'Mochi');
    expect(db.readCollection('photos'), isEmpty);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('groomgo_local_db_version'), LocalDatabase.schemaVersion);
  });

  test('LocalDatabase upgrades v1 schema document with missing collections',
      () async {
    SharedPreferences.setMockInitialValues({
      'groomgo_local_db_version': 1,
      'groomgo_local_db_v2': jsonEncode({
        'schemaVersion': 1,
        'collections': {
          'pets': {'p1': {'id': 'p1', 'name': 'Bella'}},
        },
      }),
    });
    final db = LocalDatabase();
    await db.open();
    expect(db.readCollection('pets')['p1']['name'], 'Bella');
    for (final name in LocalDatabase.collections) {
      expect(db.readCollection(name), isA<Map<String, dynamic>>(),
          reason: 'Missing collection: $name');
    }
    expect(db.readCollection('settings')['remindersEnabled'], isTrue);
  });

  test('LocalDatabase quarantines corrupted data and stays usable', () async {
    SharedPreferences.setMockInitialValues({
      'groomgo_local_db_version': LocalDatabase.schemaVersion,
      'groomgo_local_db_v2': '{corrupted json',
    });
    final db = LocalDatabase();
    await db.open();
    expect(db.isOpen, isTrue);
    expect(db.readCollection('pets'), isEmpty);
    await db.writeCollection('pets', {'p1': {'id': 'p1', 'name': 'Recovered'}});
    expect(db.readCollection('pets')['p1']['name'], 'Recovered');

    final reloaded = LocalDatabase();
    await reloaded.open();
    expect(reloaded.readCollection('pets')['p1']['name'], 'Recovered');
  });

  test('AppState supports pet/address CRUD, reschedule, cancel and reviews',
      () async {
    final state = AppState();
    await state.load();
    await state.setPackagePrice('basic-bath', 749);
    expect(state.priceForPackage('basic-bath'), 749);
    await state.resetPackagePrices();
    expect(state.priceForPackage('basic-bath'), GroomCatalog.packageById('basic-bath').price);

    const pet = Pet(
      id: 'p_crud',
      name: 'Nori',
      animal: AnimalType.dog,
      breed: 'Beagle',
      ageYears: 2,
      weightKg: 10.5,
      gender: PetGender.female,
      allergies: 'None known',
    );
    await state.addPet(pet);
    expect(state.pets.any((p) => p.id == 'p_crud'), isTrue);
    await state.updatePet(pet.copyWith(name: 'Nori Jr'));
    expect(state.pets.firstWhere((p) => p.id == 'p_crud').name, 'Nori Jr');

    await state.addAddress(const SavedAddress(
      id: 'a_crud',
      label: 'Studio',
      house: '7',
      street: 'Test Lane',
      city: 'Bengaluru',
      state: 'Karnataka',
      postalCode: '560001',
    ));
    expect(state.addresses.any((a) => a.id == 'a_crud'), isTrue);
    await state.deleteAddress('a_crud');
    expect(state.addresses.any((a) => a.id == 'a_crud'), isFalse);

    final booking = state.bookings.firstWhere((b) => b.id == 'b1');
    final rescheduled = booking.copyWith(
      date: booking.date.add(const Duration(days: 1)),
      timeSlot: '04:00 PM',
    );
    await state.updateBooking(rescheduled);
    expect(state.bookings.firstWhere((b) => b.id == 'b1').timeSlot, '04:00 PM');
    await state.updateBooking(
      booking.copyWith(status: BookingStatus.cancelled),
    );
    expect(state.bookings.firstWhere((b) => b.id == 'b1').status,
        BookingStatus.cancelled);

    await state.addReview('b2', 'g1', 5, 'Gentle and punctual');
    expect(state.bookings.firstWhere((b) => b.id == 'b2').rating, 5);
    expect(state.bookings.firstWhere((b) => b.id == 'b2').review,
        'Gentle and punctual');

    final plan = state.schedules.first;
    await state.toggleSchedulePause(plan.id);
    expect(state.schedules.firstWhere((s) => s.id == plan.id).paused, isTrue);
    await state.deleteSchedule(plan.id);
    expect(state.schedules.any((s) => s.id == plan.id), isFalse);
    await state.deletePet('p_crud');
    expect(state.pets.any((p) => p.id == 'p_crud'), isFalse);
  });

  test('NotificationService initializes safely without throwing', () async {
    await NotificationService.instance.init();
    await NotificationService.instance.sync(
      upcomingBookings: const [],
      schedules: const [],
      pets: const [],
      enabled: false,
    );
  });
}
