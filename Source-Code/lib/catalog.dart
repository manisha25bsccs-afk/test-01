import 'package:flutter/material.dart';
import 'models.dart';

class GroomCatalog {
  static const List<GroomingService> services = [
    GroomingService(
      id: 'bath',
      name: 'Pet Bath',
      description: 'Gentle shampoo, conditioning rinse, blow-dry and paw care.',
      price: 699,
      durationMinutes: 45,
      icon: Icons.bathtub_outlined,
      accent: Color(0xFF63C7A6),
      suitableFor: 'Dogs & Cats',
    ),
    GroomingService(
      id: 'haircut',
      name: 'Haircut & Styling',
      description: 'Breed-aware clipping, scissor finishing and tidy trims.',
      price: 999,
      durationMinutes: 75,
      icon: Icons.content_cut,
      accent: Color(0xFFB39DDB),
      suitableFor: 'Dogs & Cats',
    ),
    GroomingService(
      id: 'nails',
      name: 'Nail Trimming',
      description: 'Safe nail clip, file and paw-pad balm for easy walking.',
      price: 299,
      durationMinutes: 20,
      icon: Icons.cut_outlined,
      accent: Color(0xFFFFB38A),
      suitableFor: 'Dogs & Cats',
    ),
    GroomingService(
      id: 'ticks',
      name: 'Tick & Flea Treatment',
      description: 'Vet-safe topical protection and a thorough coat check.',
      price: 549,
      durationMinutes: 35,
      icon: Icons.shield_outlined,
      accent: Color(0xFF7EA8E8),
      suitableFor: 'Dogs & Cats',
    ),
    GroomingService(
      id: 'ears',
      name: 'Ear Cleaning',
      description: 'Soft ear wipe, hair removal and odour check.',
      price: 349,
      durationMinutes: 20,
      icon: Icons.hearing_outlined,
      accent: Color(0xFFF2A6C2),
      suitableFor: 'Dogs & Cats',
    ),
    GroomingService(
      id: 'full',
      name: 'Full Grooming Package',
      description: 'Bath, haircut, nails, ears and tick check in one visit.',
      price: 1899,
      durationMinutes: 120,
      icon: Icons.spa_outlined,
      accent: Color(0xFF59B8B0),
      suitableFor: 'Dogs & Cats',
    ),
  ];

  /// Legacy package IDs from earlier demo data map to the current catalogue.
  static const Map<String, String> packageAliases = {
    'fresh-bath': 'basic-bath',
    'complete-care': 'full-grooming',
    'tick-shield': 'tick-treatment',
    'pamper-day': 'premium-spa',
  };

  static const List<GroomingPackage> packages = [
    GroomingPackage(
      id: 'basic-bath',
      name: 'Basic Bath',
      tagline: 'A soothing bath and nail tidy at your doorstep',
      serviceIds: ['bath', 'nails'],
      price: 849,
      durationMinutes: 65,
      badge: 'Popular',
    ),
    GroomingPackage(
      id: 'full-grooming',
      name: 'Full Grooming',
      tagline: 'Bath, breed-aware styling, nails and ear care',
      serviceIds: ['bath', 'haircut', 'nails', 'ears'],
      price: 1999,
      durationMinutes: 135,
      badge: 'Best Value',
    ),
    GroomingPackage(
      id: 'nail-care',
      name: 'Nail Care',
      tagline: 'Quick, gentle nail trim, filing and paw-pad balm',
      serviceIds: ['nails'],
      price: 299,
      durationMinutes: 20,
    ),
    GroomingPackage(
      id: 'tick-treatment',
      name: 'Tick Treatment',
      tagline: 'Bath plus vet-safe tick & flea protection',
      serviceIds: ['bath', 'ticks'],
      price: 1099,
      durationMinutes: 75,
    ),
    GroomingPackage(
      id: 'premium-spa',
      name: 'Premium Spa',
      tagline: 'Every service for a full spa day at home',
      serviceIds: ['bath', 'haircut', 'nails', 'ticks', 'ears'],
      price: 2499,
      durationMinutes: 165,
      badge: 'Spa',
    ),
  ];

  static const List<Groomer> groomers = [
    Groomer(
      id: 'g1',
      name: 'Ananya Rao',
      role: 'Senior Dog Stylist',
      experienceYears: 8,
      rating: 4.9,
      reviews: 142,
      specializations: ['Haircut & Styling', 'Full Grooming', 'Double-coated breeds'],
      availableToday: true,
      avatarColor: 0xFF63C7A6,
      bio: 'Certified canine groomer who specialises in gentle handling and breed-standard trims.',
      photoAsset: 'assets/images/groomer_ananya.png',
      phone: '+91 90000 10001 (sample)',
      email: 'ananya.rao@groomgo.example',
    ),
    Groomer(
      id: 'g2',
      name: 'Rohan Mehta',
      role: 'Cat & Small Pet Specialist',
      experienceYears: 5,
      rating: 4.8,
      reviews: 96,
      specializations: ['Pet Bath', 'Tick & Flea Treatment', 'Cats'],
      availableToday: true,
      avatarColor: 0xFFB39DDB,
      bio: 'Fear-free certified groomer with a calm approach for cats and shy pets.',
      photoAsset: 'assets/images/groomer_rohan.png',
      phone: '+91 90000 10002 (sample)',
      email: 'rohan.mehta@groomgo.example',
    ),
    Groomer(
      id: 'g3',
      name: 'Meera Nair',
      role: 'Mobile Grooming Lead',
      experienceYears: 11,
      rating: 5.0,
      reviews: 208,
      specializations: ['Full Grooming', 'Nail Trimming', 'Ear Cleaning'],
      availableToday: false,
      avatarColor: 0xFFFFB38A,
      bio: 'Eleven years of home-visit grooming with a fully portable spa kit.',
      photoAsset: 'assets/images/groomer_meera.png',
      phone: '+91 90000 10003 (sample)',
      email: 'meera.nair@groomgo.example',
    ),
  ];

  static const List<BreedAdvice> breedAdvice = [
    BreedAdvice(
      breed: 'Golden Retriever',
      coatCare: 'Dense double coat; brush 3–4 times a week.',
      bathFrequency: 'Every 3–4 weeks',
      suggestions: 'De-shedding bath, sanitary trim, nail check and ear drying.',
    ),
    BreedAdvice(
      breed: 'Poodle',
      coatCare: 'Curly, low-shedding coat; daily brushing prevents matting.',
      bathFrequency: 'Every 2–3 weeks',
      suggestions: 'Regular scissor styling, face trim and ear hair cleaning.',
    ),
    BreedAdvice(
      breed: 'Shih Tzu',
      coatCare: 'Long silky coat; gentle daily combing.',
      bathFrequency: 'Every 2 weeks',
      suggestions: 'Puppy cut or face-framing trim, eye-area care and ear cleaning.',
    ),
    BreedAdvice(
      breed: 'Labrador Retriever',
      coatCare: 'Short double coat; weekly de-shedding brush.',
      bathFrequency: 'Every 4 weeks',
      suggestions: 'De-shedding bath, nail trimming and tick prevention.',
    ),
    BreedAdvice(
      breed: 'Persian',
      coatCare: 'Long plush coat; comb daily to avoid tangles.',
      bathFrequency: 'Every 3–4 weeks',
      suggestions: 'Gentle bath, blow-dry, eye-area wipe and nail trim.',
    ),
    BreedAdvice(
      breed: 'British Shorthair',
      coatCare: 'Plush short coat; brush twice weekly.',
      bathFrequency: 'Every 6–8 weeks',
      suggestions: 'Light bath if needed, nail trimming and ear check.',
    ),
    BreedAdvice(
      breed: 'Indie / Mixed Breed',
      coatCare: 'Varies by coat; brush weekly and check skin after walks.',
      bathFrequency: 'Every 3–5 weeks',
      suggestions: 'Bath, nail trim, ear cleaning and tick treatment as needed.',
    ),
  ];

  static const List<String> timeSlots = [
    '09:00 AM', '10:30 AM', '12:00 PM', '02:00 PM', '04:00 PM', '05:30 PM',
  ];

  static const List<String> testimonials = [
    '"Bella came home smelling amazing and stress-free. No car ride at all!" — Priya S.',
    '"The groomer arrived on time and sent before-and-after photos. Highly recommend." — Arjun M.',
    '"Breed-specific advice for our Shih Tzu made all the difference." — Neha K.',
  ];

  static const List<String> faqs = [
    'Do groomers bring their own equipment? Yes — every groomer arrives with a sanitised portable grooming kit.',
    'How do I track my groomer? Open Bookings and tap Track Arrival for status and ETA updates.',
    'Can I cancel or reschedule? Yes, up to 4 hours before your appointment from My Bookings.',
    'What payment methods are supported? UPI, card via secure checkout, or cash on service. Raw card details are never stored.',
  ];

  static GroomingService serviceById(String id) => services.firstWhere(
        (s) => s.id == id,
        orElse: () => services.first,
      );

  static String resolvePackageId(String id) => packageAliases[id] ?? id;

  static GroomingPackage packageById(String id) {
    final resolved = resolvePackageId(id);
    return packages.firstWhere(
      (p) => p.id == resolved,
      orElse: () => packages.first,
    );
  }

  static double priceFor(String id, Map<String, double> overrides) =>
      overrides[resolvePackageId(id)] ?? packageById(id).price;

  static Groomer groomerById(String id) => groomers.firstWhere(
        (g) => g.id == id,
        orElse: () => groomers.first,
      );

  static BreedAdvice adviceFor(String breed) {
    final key = breed.toLowerCase();
    for (final a in breedAdvice) {
      if (key.contains(a.breed.toLowerCase())) return a;
    }
    return breedAdvice.last;
  }

  static double totalFor(
    List<String> serviceIds,
    String packageId, {
    Map<String, double> priceOverrides = const {},
  }) {
    final resolved = resolvePackageId(packageId);
    if (resolved != 'custom' && packages.any((p) => p.id == resolved)) {
      return priceFor(resolved, priceOverrides);
    }
    return serviceIds.fold<double>(
        0,
        (sum, id) =>
            sum + (services.where((s) => s.id == id).firstOrNull?.price ?? 0));
  }

  static int durationFor(List<String> serviceIds, String packageId) {
    if (packageId != 'custom' && packages.any((p) => p.id == packageId)) {
      return packageById(packageId).durationMinutes;
    }
    return serviceIds.fold<int>(
        0,
        (sum, id) => sum +
            (services.where((s) => s.id == id).firstOrNull?.durationMinutes ??
                0));
  }
}
