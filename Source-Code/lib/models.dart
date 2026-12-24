import 'package:flutter/material.dart';

enum AnimalType { dog, cat, other }

extension AnimalTypeX on AnimalType {
  String get label => switch (this) {
        AnimalType.dog => 'Dog',
        AnimalType.cat => 'Cat',
        AnimalType.other => 'Other',
      };
  IconData get icon => switch (this) {
        AnimalType.dog => Icons.pets,
        AnimalType.cat => Icons.pets,
        AnimalType.other => Icons.cruelty_free,
      };
}

class Pet {
  final String id;
  final String name;
  final AnimalType animal;
  final String breed;
  final int ageYears;
  final double weightKg;
  final int avatarColor;
  final String? notes;

  const Pet({
    required this.id,
    required this.name,
    required this.animal,
    required this.breed,
    required this.ageYears,
    required this.weightKg,
    this.avatarColor = 0xFF63C7A6,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'animal': animal.name,
        'breed': breed,
        'ageYears': ageYears,
        'weightKg': weightKg,
        'avatarColor': avatarColor,
        'notes': notes,
      };

  factory Pet.fromJson(Map<String, dynamic> j) => Pet(
        id: j['id'] as String,
        name: j['name'] as String,
        animal: AnimalType.values.firstWhere(
          (a) => a.name == j['animal'],
          orElse: () => AnimalType.dog,
        ),
        breed: j['breed'] as String,
        ageYears: (j['ageYears'] as num?)?.toInt() ?? 1,
        weightKg: (j['weightKg'] as num?)?.toDouble() ?? 5,
        avatarColor: (j['avatarColor'] as num?)?.toInt() ?? 0xFF63C7A6,
        notes: j['notes'] as String?,
      );
}

class GroomingService {
  final String id;
  final String name;
  final String description;
  final double price;
  final int durationMinutes;
  final IconData icon;
  final Color accent;
  final String suitableFor;

  const GroomingService({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.durationMinutes,
    required this.icon,
    required this.accent,
    required this.suitableFor,
  });
}

class GroomingPackage {
  final String id;
  final String name;
  final String tagline;
  final List<String> serviceIds;
  final double price;
  final int durationMinutes;
  final String badge;

  const GroomingPackage({
    required this.id,
    required this.name,
    required this.tagline,
    required this.serviceIds,
    required this.price,
    required this.durationMinutes,
    this.badge = '',
  });

  double savingsFor(List<GroomingService> catalog) {
    final full = serviceIds.fold<double>(
        0,
        (sum, id) =>
            sum + (catalog.where((s) => s.id == id).firstOrNull?.price ?? 0));
    return (full - price).clamp(0, double.infinity);
  }
}

class Groomer {
  final String id;
  final String name;
  final String role;
  final int experienceYears;
  final double rating;
  final int reviews;
  final List<String> specializations;
  final bool availableToday;
  final int avatarColor;
  final String bio;

  const Groomer({
    required this.id,
    required this.name,
    required this.role,
    required this.experienceYears,
    required this.rating,
    required this.reviews,
    required this.specializations,
    required this.availableToday,
    required this.avatarColor,
    required this.bio,
  });
}

class SavedAddress {
  final String id;
  final String label;
  final String house;
  final String street;
  final String city;
  final String state;
  final String postalCode;

  const SavedAddress({
    required this.id,
    required this.label,
    required this.house,
    required this.street,
    required this.city,
    required this.state,
    required this.postalCode,
  });

  String get full => '$house, $street, $city, $state - $postalCode';

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'house': house,
        'street': street,
        'city': city,
        'state': state,
        'postalCode': postalCode,
      };

  factory SavedAddress.fromJson(Map<String, dynamic> j) => SavedAddress(
        id: j['id'] as String,
        label: j['label'] as String,
        house: j['house'] as String,
        street: j['street'] as String,
        city: j['city'] as String,
        state: j['state'] as String,
        postalCode: j['postalCode'] as String,
      );
}

enum BookingStatus {
  confirmed,
  groomerAssigned,
  onTheWay,
  inProgress,
  completed,
  cancelled,
}

extension BookingStatusX on BookingStatus {
  String get label => switch (this) {
        BookingStatus.confirmed => 'Confirmed',
        BookingStatus.groomerAssigned => 'Groomer Assigned',
        BookingStatus.onTheWay => 'Groomer On The Way',
        BookingStatus.inProgress => 'Grooming In Progress',
        BookingStatus.completed => 'Completed',
        BookingStatus.cancelled => 'Cancelled',
      };

  Color get color => switch (this) {
        BookingStatus.confirmed => const Color(0xFF3A8F7B),
        BookingStatus.groomerAssigned => const Color(0xFF5B78C7),
        BookingStatus.onTheWay => const Color(0xFFD9822B),
        BookingStatus.inProgress => const Color(0xFF9B59B6),
        BookingStatus.completed => const Color(0xFF2E9E5B),
        BookingStatus.cancelled => const Color(0xFFC2394B),
      };
}

class Booking {
  final String id;
  final String petId;
  final String packageId;
  final List<String> serviceIds;
  final DateTime date;
  final String timeSlot;
  final String address;
  final String groomerId; // 'auto' for automatic assignment
  final double total;
  final String paymentMethod;
  final BookingStatus status;
  final String? beforeNote;
  final String? afterNote;
  final int? rating;
  final String? review;

  const Booking({
    required this.id,
    required this.petId,
    required this.packageId,
    required this.serviceIds,
    required this.date,
    required this.timeSlot,
    required this.address,
    required this.groomerId,
    required this.total,
    required this.paymentMethod,
    this.status = BookingStatus.confirmed,
    this.beforeNote,
    this.afterNote,
    this.rating,
    this.review,
  });

  Booking copyWith({
    BookingStatus? status,
    String? groomerId,
    DateTime? date,
    String? timeSlot,
    String? address,
    String? beforeNote,
    String? afterNote,
    int? rating,
    String? review,
  }) =>
      Booking(
        id: id,
        petId: petId,
        packageId: packageId,
        serviceIds: serviceIds,
        date: date ?? this.date,
        timeSlot: timeSlot ?? this.timeSlot,
        address: address ?? this.address,
        groomerId: groomerId ?? this.groomerId,
        total: total,
        paymentMethod: paymentMethod,
        status: status ?? this.status,
        beforeNote: beforeNote ?? this.beforeNote,
        afterNote: afterNote ?? this.afterNote,
        rating: rating ?? this.rating,
        review: review ?? this.review,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'petId': petId,
        'packageId': packageId,
        'serviceIds': serviceIds,
        'date': date.toIso8601String(),
        'timeSlot': timeSlot,
        'address': address,
        'groomerId': groomerId,
        'total': total,
        'paymentMethod': paymentMethod,
        'status': status.name,
        'beforeNote': beforeNote,
        'afterNote': afterNote,
        'rating': rating,
        'review': review,
      };

  factory Booking.fromJson(Map<String, dynamic> j) => Booking(
        id: j['id'] as String,
        petId: j['petId'] as String,
        packageId: j['packageId'] as String,
        serviceIds: List<String>.from(j['serviceIds'] as List),
        date: DateTime.parse(j['date'] as String),
        timeSlot: j['timeSlot'] as String,
        address: j['address'] as String,
        groomerId: j['groomerId'] as String,
        total: (j['total'] as num).toDouble(),
        paymentMethod: j['paymentMethod'] as String,
        status: BookingStatus.values.firstWhere(
          (s) => s.name == j['status'],
          orElse: () => BookingStatus.confirmed,
        ),
        beforeNote: j['beforeNote'] as String?,
        afterNote: j['afterNote'] as String?,
        rating: j['rating'] as int?,
        review: j['review'] as String?,
      );
}

class RecurringSchedule {
  final String id;
  final String petId;
  final String packageId;
  final String frequency; // Weekly, Monthly, Custom (every N days)
  final int intervalDays;
  final DateTime nextDate;
  final bool paused;

  const RecurringSchedule({
    required this.id,
    required this.petId,
    required this.packageId,
    required this.frequency,
    required this.intervalDays,
    required this.nextDate,
    this.paused = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'petId': petId,
        'packageId': packageId,
        'frequency': frequency,
        'intervalDays': intervalDays,
        'nextDate': nextDate.toIso8601String(),
        'paused': paused,
      };

  factory RecurringSchedule.fromJson(Map<String, dynamic> j) =>
      RecurringSchedule(
        id: j['id'] as String,
        petId: j['petId'] as String,
        packageId: j['packageId'] as String,
        frequency: j['frequency'] as String,
        intervalDays: (j['intervalDays'] as num?)?.toInt() ?? 28,
        nextDate: DateTime.parse(j['nextDate'] as String),
        paused: (j['paused'] as bool?) ?? false,
      );
}

class AppNotification {
  final String id;
  final String title;
  final String body;
  final DateTime time;
  final bool read;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    this.read = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'time': time.toIso8601String(),
        'read': read,
      };

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
        id: j['id'] as String,
        title: j['title'] as String,
        body: j['body'] as String,
        time: DateTime.parse(j['time'] as String),
        read: (j['read'] as bool?) ?? false,
      );
}

class BreedAdvice {
  final String breed;
  final String coatCare;
  final String bathFrequency;
  final String suggestions;

  const BreedAdvice({
    required this.breed,
    required this.coatCare,
    required this.bathFrequency,
    required this.suggestions,
  });
}
