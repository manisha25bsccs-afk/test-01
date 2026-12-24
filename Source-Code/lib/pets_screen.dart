import 'package:flutter/material.dart';
import 'app_state.dart';
import 'catalog.dart';
import 'models.dart';
import 'photo_picker.dart';
import 'widgets.dart';

class PetsScreen extends StatelessWidget {
  final AppState state;
  final void Function(String packageId) startBooking;
  const PetsScreen({
    super.key,
    required this.state,
    required this.startBooking,
  });

  Future<void> _editPet(BuildContext context, {Pet? existing}) async {
    final name = TextEditingController(text: existing?.name ?? '');
    final breed = TextEditingController(text: existing?.breed ?? '');
    final age = TextEditingController(
        text: existing != null ? '${existing.ageYears}' : '2');
    final weight = TextEditingController(
        text: existing != null ? '${existing.weightKg}' : '5');
    final notes = TextEditingController(text: existing?.notes ?? '');
    final preferences =
        TextEditingController(text: existing?.groomingPreferences ?? '');
    final allergies = TextEditingController(text: existing?.allergies ?? '');
    final instructions =
        TextEditingController(text: existing?.specialInstructions ?? '');
    AnimalType animal = existing?.animal ?? AnimalType.dog;
    PetGender gender = existing?.gender ?? PetGender.unknown;
    int color = existing?.avatarColor ?? 0xFF63C7A6;
    String? photoData = existing?.photoData;
    String? error;

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 8, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: ListView(
            shrinkWrap: true,
            children: [
              Text(existing == null ? 'Add a pet' : 'Edit ${existing.name}',
                  style: Theme.of(ctx).textTheme.headlineSmall),
              const SizedBox(height: 14),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(error!,
                      style: const TextStyle(
                          color: Color(0xFFC2394B),
                          fontWeight: FontWeight.w700)),
                ),
              Row(
                children: [
                  GestureDetector(
                    onTap: () async {
                      final picked = await pickPhotoData();
                      if (picked != null && ctx.mounted) {
                        setLocal(() => photoData = picked);
                      }
                    },
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: Color(color).withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: photoData == null
                          ? Icon(Icons.add_a_photo_outlined,
                              color: Color(color), size: 28)
                          : ClipOval(
                              child: GroomPhotoImage(
                                imageData: photoData!,
                                width: 72,
                                height: 72,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Profile photo (optional)',
                            style: Theme.of(ctx).textTheme.titleSmall),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          children: [
                            TextButton.icon(
                              onPressed: () async {
                                final picked = await pickPhotoData();
                                if (picked != null && ctx.mounted) {
                                  setLocal(() => photoData = picked);
                                }
                              },
                              icon: const Icon(Icons.photo_library_outlined, size: 16),
                              label: const Text('Upload'),
                            ),
                            if (photoData != null)
                              TextButton(
                                  onPressed: () =>
                                      setLocal(() => photoData = null),
                                  child: const Text('Remove')),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: name,
                decoration: const InputDecoration(
                    labelText: 'Pet name',
                    prefixIcon: Icon(Icons.pets)),
              ),
              const SizedBox(height: 10),
              ToggleButtons(
                isSelected: [
                  animal == AnimalType.dog,
                  animal == AnimalType.cat,
                  animal == AnimalType.other,
                ],
                borderRadius: BorderRadius.circular(12),
                onPressed: (i) => setLocal(
                    () => animal = AnimalType.values[i]),
                children: const [
                  Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text('Dog')),
                  Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text('Cat')),
                  Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text('Other')),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: breed,
                decoration: const InputDecoration(
                    labelText: 'Breed',
                    hintText: 'e.g. Shih Tzu, Persian, Indie',
                    prefixIcon: Icon(Icons.category_outlined)),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: age,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Age (years)'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: weight,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration:
                          const InputDecoration(labelText: 'Weight (kg)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<PetGender>(
                initialValue: gender,
                decoration: const InputDecoration(labelText: 'Gender'),
                items: PetGender.values
                    .map((g) => DropdownMenuItem(
                          value: g, child: Text(g.label)))
                    .toList(),
                onChanged: (v) => setLocal(() => gender = v ?? gender),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: preferences,
                decoration: const InputDecoration(
                    labelText: 'Grooming preferences (optional)',
                    hintText: 'Cut style, shampoo, drying preference'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: allergies,
                decoration: const InputDecoration(
                    labelText: 'Allergies & sensitivities (optional)',
                    hintText: 'Products or procedures to avoid'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: instructions,
                decoration: const InputDecoration(
                    labelText: 'Special instructions (optional)',
                    hintText: 'Handling notes for the groomer'),
                minLines: 2,
                maxLines: 3,
              ),
              const SizedBox(height: 10),
              TextField(
                controller: notes,
                decoration: const InputDecoration(
                  labelText: 'General notes (optional)',
                  hintText: 'Temperament, behaviour, coat history',
                ),
                minLines: 2,
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              const Text('Avatar colour'),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final c in [
                    0xFF63C7A6,
                    0xFFFFB38A,
                    0xFFB39DDB,
                    0xFF7EA8E8,
                    0xFFF2A6C2
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: GestureDetector(
                        onTap: () => setLocal(() => color = c),
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor: Color(c),
                          child: color == c
                              ? const Icon(Icons.check,
                                  color: Colors.white, size: 18)
                              : null,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () async {
                  if (name.text.trim().isEmpty ||
                      breed.text.trim().isEmpty) {
                    setLocal(() =>
                        error = 'Pet name and breed are required.');
                    return;
                  }
                  final pet = Pet(
                    id: existing?.id ?? state.generateId('p'),
                    name: name.text.trim(),
                    animal: animal,
                    breed: breed.text.trim(),
                    ageYears: (int.tryParse(age.text) ?? 1).clamp(0, 30),
                    weightKg: (double.tryParse(weight.text) ?? 5).clamp(0.2, 120),
                    avatarColor: color,
                    notes: notes.text.trim().isEmpty ? null : notes.text.trim(),
                    gender: gender,
                    photoData: photoData,
                    groomingPreferences: preferences.text.trim().isEmpty
                        ? null
                        : preferences.text.trim(),
                    allergies: allergies.text.trim().isEmpty
                        ? null
                        : allergies.text.trim(),
                    specialInstructions: instructions.text.trim().isEmpty
                        ? null
                        : instructions.text.trim(),
                  );
                  if (existing == null) {
                    await state.addPet(pet);
                  } else {
                    await state.updatePet(pet);
                  }
                  if (ctx.mounted) Navigator.of(ctx).pop(true);
                },
                child: Text(existing == null ? 'Add pet' : 'Save changes'),
              ),
            ],
          ),
        ),
      ),
    );
    if (ok == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pet profile saved')));
    }
  }

  Future<void> _deletePet(BuildContext context, Pet pet) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${pet.name}?'),
        content: const Text('This removes the pet profile, history and photos from this device.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Keep')),
          FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (ok == true) await state.deletePet(pet.id);
  }

  void _openDetails(BuildContext context, Pet pet) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PetDetailsScreen(
          state: state,
          pet: pet,
          startBooking: startBooking,
          onEdit: () => _editPet(context, existing: pet),
          onDelete: () => _deletePet(context, pet),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        SectionHeader(
          title: 'My Pets',
          subtitle: '${state.pets.length} furry friend(s) on this device',
          action: FilledButton.icon(
            onPressed: () => _editPet(context),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add pet'),
            style: FilledButton.styleFrom(
                minimumSize: const Size(0, 40),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14))),
          ),
        ),
        const SizedBox(height: 16),
        if (state.pets.isEmpty)
          const EmptyState(
            icon: Icons.pets,
            title: 'No pets yet',
            message: 'Add your first pet to get breed-specific grooming advice.',
          ),
        ...state.pets.map((p) {
          final advice = GroomCatalog.adviceFor(p.breed);
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: GroomCard(
              onTap: () => _openDetails(context, p),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      p.photoData == null
                          ? PetAvatar(name: p.name, color: p.avatarColor)
                          : ClipOval(
                              child: GroomPhotoImage(
                                  imageData: p.photoData!,
                                  width: 56,
                                  height: 56),
                            ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name,
                                style: Theme.of(context).textTheme.titleMedium),
                            Text(
                                '${p.animal.label} · ${p.breed} · ${p.ageYears} yr(s) · ${p.weightKg} kg · ${p.gender.label}',
                                style: Theme.of(context).textTheme.bodyMedium),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => _editPet(context, existing: p),
                        icon: const Icon(Icons.edit_outlined),
                        tooltip: 'Edit pet',
                      ),
                      IconButton(
                        onPressed: () => _deletePet(context, p),
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Delete pet',
                      ),
                    ],
                  ),
                  if (p.allergies != null) ...[
                    const SizedBox(height: 8),
                    GroomPill(
                      label: 'Allergies: ${p.allergies}',
                      icon: Icons.warning_amber_outlined,
                      color: const Color(0xFFC2543B),
                    ),
                  ],
                  if (p.notes != null) ...[
                    const SizedBox(height: 10),
                    Text('Notes: ${p.notes}',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                  const Divider(height: 20),
                  Row(
                    children: [
                      Expanded(
                          child: InfoRow(
                              icon: Icons.bathtub_outlined,
                              label: 'Recommended bath',
                              value: advice.bathFrequency)),
                      Expanded(
                          child: InfoRow(
                              icon: Icons.auto_awesome,
                              label: 'Coat care',
                              value: advice.coatCare)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text('Grooming tips: ${advice.suggestions}',
                            style: Theme.of(context).textTheme.bodySmall),
                      ),
                      TextButton(
                          onPressed: () => _openDetails(context, p),
                          child: const Text('Details')),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

/// Detailed pet profile: care preferences, allergies, special instructions,
/// grooming history and before-and-after photos.
class PetDetailsScreen extends StatelessWidget {
  final AppState state;
  final Pet pet;
  final void Function(String packageId) startBooking;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const PetDetailsScreen({
    super.key,
    required this.state,
    required this.pet,
    required this.startBooking,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final advice = GroomCatalog.adviceFor(pet.breed);
    final history = state.bookings
        .where((b) => b.petId == pet.id)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final photos = state.photosForPet(pet.id);

    return Scaffold(
      appBar: AppBar(
        title: Text('${pet.name}’s profile'),
        actions: [
          IconButton(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit pet'),
          IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete pet'),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Row(
            children: [
              pet.photoData == null
                  ? PetAvatar(name: pet.name, color: pet.avatarColor, radius: 38)
                  : ClipOval(
                      child: GroomPhotoImage(
                          imageData: pet.photoData!, width: 76, height: 76),
                    ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(pet.name,
                        style: Theme.of(context).textTheme.displaySmall),
                    Text(
                        '${pet.animal.label} · ${pet.breed} · ${pet.gender.label}',
                        style: Theme.of(context).textTheme.bodyMedium),
                    Text('${pet.ageYears} year(s) · ${pet.weightKg} kg',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GroomPrimaryButton(
            label: 'Book grooming for ${pet.name}',
            icon: Icons.calendar_month,
            onPressed: () => startBooking('basic-bath'),
          ),
          const SizedBox(height: 20),
          SectionHeader(title: 'Care profile'),
          const SizedBox(height: 10),
          GroomCard(
            child: Column(
              children: [
                InfoRow(
                  icon: Icons.spa_outlined,
                  label: 'Grooming preferences',
                  value: pet.groomingPreferences ?? 'Not specified',
                ),
                const Divider(height: 20),
                InfoRow(
                  icon: Icons.warning_amber_outlined,
                  label: 'Allergies & sensitivities',
                  value: pet.allergies ?? 'None reported',
                ),
                const Divider(height: 20),
                InfoRow(
                  icon: Icons.notes_outlined,
                  label: 'Special instructions',
                  value: pet.specialInstructions ?? 'None recorded',
                ),
                if (pet.notes != null) ...[
                  const Divider(height: 20),
                  InfoRow(
                    icon: Icons.info_outline,
                    label: 'General notes',
                    value: pet.notes!,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          SectionHeader(title: 'Breed-specific advice'),
          const SizedBox(height: 10),
          GroomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GroomPill(
                  label: 'Bath: ${advice.bathFrequency}',
                  icon: Icons.bathtub_outlined,
                ),
                const SizedBox(height: 10),
                Text(advice.coatCare,
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 6),
                Text(advice.suggestions,
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SectionHeader(title: 'Before & after photos'),
          const SizedBox(height: 10),
          if (photos.isEmpty)
            const GroomCard(
              child: Text(
                  'No photos yet. Upload before-and-after photos from a completed booking.'),
            )
          else
            SizedBox(
              height: 132,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: photos.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, i) {
                  final photo = photos[i];
                  return SizedBox(
                    width: 140,
                    child: GroomCard(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: GroomPhotoImage(
                                imageData: photo.imageData,
                                width: 124,
                                height: 78),
                          ),
                          const SizedBox(height: 6),
                          Text(
                              '${photo.stage.label}${photo.isSample ? ' (sample)' : ''}',
                              style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 20),
          SectionHeader(title: 'Grooming history'),
          const SizedBox(height: 10),
          if (history.isEmpty)
            const GroomCard(
                child: Text('No grooming sessions recorded for this pet yet.'))
          else
            ...history.map((b) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GroomCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                  '${GroomCatalog.packageById(b.packageId).name} · ${formatDate(b.date)}',
                                  style: Theme.of(context).textTheme.titleSmall),
                            ),
                            StatusPill(status: b.status),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text('${b.timeSlot} · ${rupees(b.total)} · ${b.paymentMethod}',
                            style: Theme.of(context).textTheme.bodySmall),
                        if (b.beforeNote != null) ...[
                          const SizedBox(height: 6),
                          Text('Before: ${b.beforeNote}',
                              style: Theme.of(context).textTheme.bodySmall),
                        ],
                        if (b.afterNote != null) ...[
                          const SizedBox(height: 4),
                          Text('After: ${b.afterNote}',
                              style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ],
                    ),
                  ),
                )),
        ],
      ),
    );
  }
}
