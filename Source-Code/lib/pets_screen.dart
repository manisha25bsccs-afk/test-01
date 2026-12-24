import 'package:flutter/material.dart';
import 'app_state.dart';
import 'catalog.dart';
import 'models.dart';
import 'widgets.dart';

class PetsScreen extends StatelessWidget {
  final AppState state;
  const PetsScreen({super.key, required this.state});

  Future<void> _editPet(BuildContext context, {Pet? existing}) async {
    final name = TextEditingController(text: existing?.name ?? '');
    final breed = TextEditingController(text: existing?.breed ?? '');
    final age = TextEditingController(
        text: existing != null ? '${existing.ageYears}' : '2');
    final weight = TextEditingController(
        text: existing != null ? '${existing.weightKg}' : '5');
    final notes = TextEditingController(text: existing?.notes ?? '');
    AnimalType animal = existing?.animal ?? AnimalType.dog;
    int color = existing?.avatarColor ?? 0xFF63C7A6;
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
              TextField(
                controller: notes,
                decoration: const InputDecoration(
                  labelText: 'Grooming notes (optional)',
                  hintText: 'Temperament, sensitivities, coat preferences',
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
                    ageYears: int.tryParse(age.text) ?? 1,
                    weightKg: double.tryParse(weight.text) ?? 5,
                    avatarColor: color,
                    notes: notes.text.trim().isEmpty
                        ? null
                        : notes.text.trim(),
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
        content: const Text('This removes the pet profile from this device.'),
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
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        PetAvatar(name: p.name, color: p.avatarColor),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.name,
                                  style: Theme.of(context).textTheme.titleMedium),
                              Text(
                                  '${p.animal.label} · ${p.breed} · ${p.ageYears} yr(s) · ${p.weightKg} kg',
                                  style:
                                      Theme.of(context).textTheme.bodyMedium),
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
                    Text('Grooming tips: ${advice.suggestions}',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
