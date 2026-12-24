import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:groom_go/app_state.dart';
import 'package:groom_go/catalog.dart';
import 'package:groom_go/main.dart';
import 'package:groom_go/onboarding_screen.dart';
import 'package:groom_go/models.dart';
import 'package:groom_go/theme.dart';
import 'package:groom_go/validation.dart';
import 'package:groom_go/widgets.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('GroomGo renders dashboard with navigation and branding',
      (WidgetTester tester) async {
    final state = AppState();
    await tester.pumpWidget(GroomGoApp(state: state, showIntro: false));
    await tester.pumpAndSettle();

    expect(find.text('GroomGo'), findsWidgets);
    expect(find.text('Book a grooming'), findsOneWidget);
    expect(find.text('Quick actions'), findsOneWidget);
    expect(find.text('Your pets'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w is Image && w.image is AssetImage &&
            (w.image as AssetImage).assetName == 'assets/images/groomgo_logo.png',
      ),
      findsWidgets,
    );
    await tester.scrollUntilVisible(
      find.text('Grooming services'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Grooming services'), findsOneWidget);
  });

  testWidgets('Bottom navigation switches to all five sections',
      (WidgetTester tester) async {
    final state = AppState();
    await tester.pumpWidget(GroomGoApp(state: state, showIntro: false));
    await tester.pumpAndSettle();

    final destinations = find.byType(NavigationDestination);
    expect(destinations, findsNWidgets(5));
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Home'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Bookings'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('My Pets'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Schedule'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Profile'),
      ),
      findsOneWidget,
    );

    await tester.tap(destinations.at(1));
    await tester.pumpAndSettle();
    expect(find.text('Bookings'), findsWidgets);
    await tester.tap(destinations.at(2));
    await tester.pumpAndSettle();
    expect(find.text('My Pets'), findsWidgets);
    await tester.tap(destinations.at(3));
    await tester.pumpAndSettle();
    expect(find.text('Breed recommendations'), findsOneWidget);
    await tester.tap(destinations.at(4));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);

    await tester.tap(destinations.at(0));
    await tester.pumpAndSettle();
    expect(find.text('Quick actions'), findsOneWidget);
  });

  test('Catalog has all required services and packages', () {
    expect(GroomCatalog.services.map((s) => s.id), containsAll([
      'bath', 'haircut', 'nails', 'ticks', 'ears', 'full',
    ]));
    expect(GroomCatalog.packages.length, greaterThanOrEqualTo(3));
    expect(GroomCatalog.groomers.length, greaterThanOrEqualTo(2));
  });

  test('Package savings and totals are calculated correctly', () {
    const pkg = GroomingPackage(
      id: 'test',
      name: 'Test',
      tagline: 'Test',
      serviceIds: ['bath', 'nails'],
      price: 849,
      durationMinutes: 65,
    );
    expect(pkg.savingsFor(GroomCatalog.services), 149.0);
    expect(GroomCatalog.totalFor(['bath', 'nails'], 'test'), 998.0);
    expect(GroomCatalog.durationFor(['bath', 'nails'], 'test'), 65);
    expect(GroomCatalog.totalFor(['bath', 'nails'], 'fresh-bath'), 849.0);
  });

  test('Breed advice returns recommendations for dog and cat breeds', () {
    expect(GroomCatalog.adviceFor('Shih Tzu').bathFrequency, isNotEmpty);
    expect(GroomCatalog.adviceFor('Persian').coatCare, isNotEmpty);
    expect(GroomCatalog.adviceFor('Unknown Breed').suggestions, isNotEmpty);
  });

  test('Pet model JSON round-trip', () {
    const pet = Pet(
      id: 'p9',
      name: 'Luna',
      animal: AnimalType.cat,
      breed: 'Persian',
      ageYears: 4,
      weightKg: 3.8,
    );
    final restored = Pet.fromJson(pet.toJson());
    expect(restored.name, 'Luna');
    expect(restored.animal, AnimalType.cat);
    expect(restored.breed, 'Persian');
  });

  test('Light and dark Material 3 themes expose brand tokens', () {
    final light = GroomTheme.light();
    final dark = GroomTheme.dark();

    expect(light.useMaterial3, isTrue);
    expect(dark.useMaterial3, isTrue);
    expect(light.brightness, Brightness.light);
    expect(dark.brightness, Brightness.dark);
    expect(light.colorScheme.primary, GroomColors.mintDeep);
    expect(light.extension<GroomBrandTheme>(), GroomBrandTheme.light);
    expect(dark.extension<GroomBrandTheme>(), GroomBrandTheme.dark);
    expect(
      GroomBrandTheme.light.lerp(GroomBrandTheme.dark, 0.5).bannerInk,
      isA<Color>(),
    );
  });

  testWidgets('Reusable design-system components render and respond to taps',
      (WidgetTester tester) async {
    var taps = 0;
    await tester.pumpWidget(MaterialApp(
      theme: GroomTheme.light(),
      home: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              GroomCard(
                onTap: () => taps++,
                child: const Text('Card content'),
              ),
              GroomPrimaryButton(
                label: 'Book now',
                icon: Icons.pets,
                onPressed: () => taps++,
              ),
              GroomSecondaryButton(
                label: 'View details',
                onPressed: () => taps++,
              ),
              GroomTextField(hintText: 'Pet name', prefixIcon: Icons.pets),
              GroomPill(label: 'Mint', icon: Icons.spa),
              GroomNavTile(
                icon: Icons.settings,
                title: 'Settings',
                onTap: () => taps++,
              ),
            ],
          ),
        ),
      ),
    ));

    expect(find.text('Card content'), findsOneWidget);
    expect(find.text('Book now'), findsOneWidget);
    expect(find.text('View details'), findsOneWidget);
    expect(find.text('Pet name'), findsOneWidget);
    expect(find.text('Mint'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    await tester.tap(find.text('Card content'));
    await tester.tap(find.text('Book now'));
    await tester.tap(find.text('View details'));
    await tester.tap(find.text('Settings'));
    expect(taps, 4);
  });

  test('Onboarding form validators enforce required rules', () {
    expect(validateName(''), isNotNull);
    expect(validateName('A'), isNotNull);
    expect(validateName('Aarav Sharma'), isNull);
    expect(validateEmail('not-an-email'), isNotNull);
    expect(validateEmail('aarav@example.com'), isNull);
    expect(validatePhone('123'), isNotNull);
    expect(validatePhone('+91 98765 43210'), isNull);
    expect(validatePassword('short'), isNotNull);
    expect(validatePassword('strongpass'), isNull);
    expect(validateConfirmPassword('strongpass', 'otherpass'), isNotNull);
    expect(validateConfirmPassword('strongpass', 'strongpass'), isNull);
    expect(displayNameFromEmail('aarav_sharma@example.com'), 'Aarav Sharma');
  });

  testWidgets('Splash leads through onboarding into welcome and saves progress',
      (WidgetTester tester) async {
    final state = AppState();
    await tester.pumpWidget(GroomGoApp(state: state));
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    expect(find.text('Grooming comes to you'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(state.hasSeenOnboarding, isFalse);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Follow every step'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Care made for their breed'), findsOneWidget);

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to GroomGo'), findsOneWidget);
    expect(find.textContaining('Continue as'), findsWidgets);
    expect(find.text('Create an account'), findsOneWidget);
    expect(find.text('Continue as guest'), findsOneWidget);
    expect(state.hasSeenOnboarding, isTrue);
  });

  testWidgets('Registration validates inputs and signs in a new user',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    final state = AppState();
    await state.signOut();
    await tester.pumpWidget(AppStateProvider(
      state: state,
      child: MaterialApp(
        theme: GroomTheme.light(),
        home: const AuthScreen(mode: AuthMode.register),
      ),
    ));

    final submit = find.byType(GroomPrimaryButton);
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Please enter your full name.'), findsOneWidget);
    expect(find.text('Please enter your email address.'), findsOneWidget);
    expect(state.isSignedIn, isFalse);

    await tester.enterText(find.byType(TextFormField).at(0), 'Priya Nair');
    await tester.enterText(find.byType(TextFormField).at(1), 'priya@example.com');
    await tester.enterText(find.byType(TextFormField).at(2), '+91 98765 11111');
    await tester.enterText(find.byType(TextFormField).at(3), 'petlover123');
    await tester.enterText(find.byType(TextFormField).at(4), 'mismatch123');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(4), 'petlover123');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Please accept the terms to create an account.'), findsOneWidget);

    await tester.tap(find.byType(Checkbox));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(state.userName, 'Priya Nair');
    expect(state.userEmail, 'priya@example.com');
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('Login rejects bad email and accepts valid credentials',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    final state = AppState();
    await tester.pumpWidget(AppStateProvider(
      state: state,
      child: MaterialApp(
        theme: GroomTheme.light(),
        home: const AuthScreen(mode: AuthMode.login),
      ),
    ));

    await tester.enterText(find.byType(TextFormField).at(0), 'invalid-email');
    await tester.enterText(find.byType(TextFormField).at(1), '123');
    final submit = find.byType(GroomPrimaryButton);
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'neha.verma@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(state.userEmail, 'neha.verma@example.com');
    expect(state.userName, 'Neha Verma');
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('Intro and auth screens render responsively on wide displays',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final state = AppState();
    await tester.pumpWidget(AppStateProvider(
      state: state,
      child: MaterialApp(
        theme: GroomTheme.light(),
        home: const WelcomeScreen(),
      ),
    ));
    expect(find.text('Welcome to GroomGo'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(AppStateProvider(
      state: state,
      child: MaterialApp(
        theme: GroomTheme.light(),
        home: const AuthScreen(mode: AuthMode.register),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Join the GroomGo family'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
