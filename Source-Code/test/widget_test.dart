import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:groom_go/app_state.dart';
import 'package:groom_go/catalog.dart';
import 'package:groom_go/main.dart';
import 'package:groom_go/models.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('GroomGo renders dashboard with navigation and branding',
      (WidgetTester tester) async {
    final state = AppState();
    await tester.pumpWidget(GroomGoApp(state: state));
    await tester.pumpAndSettle();

    expect(find.text('GroomGo'), findsWidgets);
    expect(find.text('Grooming services'), findsOneWidget);
    expect(find.text('Book a grooming'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w is Image && w.image is AssetImage &&
            (w.image as AssetImage).assetName == 'assets/images/groomgo_logo.png',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Bottom navigation switches to all five sections',
      (WidgetTester tester) async {
    final state = AppState();
    await tester.pumpWidget(GroomGoApp(state: state));
    await tester.pumpAndSettle();

    final destinations = find.byType(NavigationDestination);
    expect(destinations, findsNWidgets(5));

    for (var i = 1; i < 5; i++) {
      await tester.tap(destinations.at(i));
      await tester.pumpAndSettle();
    }
    expect(find.text('My Pets'), findsWidgets);

    await tester.tap(destinations.at(0));
    await tester.pumpAndSettle();
    expect(find.text('Grooming services'), findsOneWidget);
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
}
