import 'package:flutter/material.dart';
import 'app_state.dart';
import 'catalog.dart';
import 'models.dart';
import 'theme.dart';
import 'widgets.dart';

/// Recurring grooming schedules with breed-based recommendations,
/// preferred dates/times, frequency and next-appointment reminders.
class ScheduleScreen extends StatelessWidget {
  final AppState state;
  final void Function(String packageId) startBooking;
  const ScheduleScreen({
    super.key,
    required this.state,
    required this.startBooking,
  });

  Future<void> _editSchedule(BuildContext context, {RecurringSchedule? existing}) async {
    if (state.pets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a pet before creating a schedule.')),
      );
      return;
    }
    String petId = existing?.petId ?? state.pets.first.id;
    String pkgId = existing?.packageId ?? _recommendedPackage(state.pets.first);
    String freq = existing?.frequency ?? 'Monthly';
    int days = existing?.intervalDays ?? 28;
    String slot = existing?.preferredTimeSlot ?? '10:30 AM';
    int remind = existing?.remindDaysBefore ?? 2;
    DateTime nextDate = existing?.nextDate ??
        DateTime.now().add(const Duration(days: 28));
    String? error;

    final saved = await showModalBottomSheet<bool>(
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
              Text(existing == null ? 'New recurring schedule' : 'Edit schedule',
                  style: Theme.of(ctx).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                'Automatically plans care based on your pet’s breed and coat.',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(error!,
                      style: const TextStyle(
                          color: Color(0xFFC2394B),
                          fontWeight: FontWeight.w700)),
                ),
              DropdownButtonFormField<String>(
                initialValue: petId,
                decoration: const InputDecoration(labelText: 'Pet'),
                items: state.pets
                    .map((p) => DropdownMenuItem(
                          value: p.id,
                          child: Text('${p.name} · ${p.breed}'),
                        ))
                    .toList(),
                onChanged: (v) => setLocal(() {
                  petId = v ?? petId;
                  pkgId = _recommendedPackage(
                      state.pets.firstWhere((p) => p.id == petId));
                }),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: pkgId,
                decoration: const InputDecoration(labelText: 'Package'),
                items: GroomCatalog.packages
                    .map((p) => DropdownMenuItem(
                          value: p.id,
                          child: Text(
                              '${p.name} · ${rupees(state.priceForPackage(p.id))}'),
                        ))
                    .toList(),
                onChanged: (v) => setLocal(() => pkgId = v ?? pkgId),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: freq,
                decoration: const InputDecoration(labelText: 'Frequency'),
                items: ['Weekly', 'Every 2 weeks', 'Monthly', 'Custom']
                    .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                    .toList(),
                onChanged: (v) => setLocal(() {
                  freq = v ?? 'Monthly';
                  days = switch (freq) {
                    'Weekly' => 7,
                    'Every 2 weeks' => 14,
                    'Monthly' => 28,
                    _ => days,
                  };
                  nextDate = DateTime.now().add(Duration(days: days));
                }),
              ),
              if (freq == 'Custom') ...[
                const SizedBox(height: 10),
                TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'Repeat every (days)',
                      hintText: 'e.g. 21'),
                  controller: TextEditingController(text: '$days'),
                  onChanged: (v) => setLocal(
                      () => days = (int.tryParse(v) ?? days).clamp(3, 180)),
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      final d = await showDatePicker(
                        context: ctx,
                        initialDate: nextDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (d != null) setLocal(() => nextDate = d);
                    },
                    icon: const Icon(Icons.event, size: 18),
                    label: Text('Preferred date: ${formatDate(nextDate)}'),
                  ),
                  DropdownButton<String>(
                    value: slot,
                    items: GroomCatalog.timeSlots
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) => setLocal(() => slot = v ?? slot),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: remind,
                decoration: const InputDecoration(
                    labelText: 'Remind me before appointment'),
                items: const [
                  DropdownMenuItem(value: 1, child: Text('1 day before')),
                  DropdownMenuItem(value: 2, child: Text('2 days before')),
                  DropdownMenuItem(value: 3, child: Text('3 days before')),
                  DropdownMenuItem(value: 7, child: Text('1 week before')),
                ],
                onChanged: (v) => setLocal(() => remind = v ?? 2),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: GroomColors.mintSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Breed advice · ${GroomCatalog.adviceFor(state.pets.firstWhere((p) => p.id == petId).breed).bathFrequency}',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  if (days < 3) {
                    setLocal(() => error = 'Choose at least 3 days between sessions.');
                    return;
                  }
                  final schedule = RecurringSchedule(
                    id: existing?.id ?? state.generateId('r'),
                    petId: petId,
                    packageId: pkgId,
                    frequency: freq,
                    intervalDays: days,
                    nextDate: nextDate,
                    paused: existing?.paused ?? false,
                    preferredTimeSlot: slot,
                    remindDaysBefore: remind,
                  );
                  if (existing == null) {
                    await state.addSchedule(schedule);
                  } else {
                    await state.updateSchedule(schedule);
                  }
                  if (ctx.mounted) Navigator.of(ctx).pop(true);
                },
                child: Text(existing == null ? 'Save schedule' : 'Update schedule'),
              ),
            ],
          ),
        ),
      ),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Schedule saved')));
    }
  }

  static String _recommendedPackage(Pet pet) {
    final advice = GroomCatalog.adviceFor(pet.breed);
    if (pet.animal == AnimalType.cat) return 'basic-bath';
    if (advice.bathFrequency.contains('2')) return 'full-grooming';
    return 'tick-treatment';
  }

  @override
  Widget build(BuildContext context) {
    final advicePets = state.pets;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        SectionHeader(
          title: 'Schedule',
          subtitle: 'Breed-based recurring grooming and reminders',
          action: FilledButton.icon(
            onPressed: () => _editSchedule(context),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('New plan'),
            style: FilledButton.styleFrom(
                minimumSize: const Size(0, 40),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14))),
          ),
        ),
        const SizedBox(height: 16),
        SectionHeader(title: 'Breed recommendations'),
        const SizedBox(height: 10),
        if (advicePets.isEmpty)
          const EmptyState(
            icon: Icons.pets,
            title: 'Add a pet for tailored advice',
            message: 'Breed care recommendations appear once you add a pet.',
          )
        else
          ...advicePets.map((p) {
            final advice = GroomCatalog.adviceFor(p.breed);
            final recommended = _recommendedPackage(p);
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        PetAvatar(name: p.name, color: p.avatarColor, radius: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${p.name} · ${p.breed}',
                                  style: Theme.of(context).textTheme.titleSmall),
                              Text('Suggested: ${GroomCatalog.packageById(recommended).name} · ${advice.bathFrequency}',
                                  style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(advice.coatCare,
                        style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 4),
                    Text(advice.suggestions,
                        style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => startBooking(recommended),
                        icon: const Icon(Icons.event_available, size: 16),
                        label: const Text('Book recommended'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        const SizedBox(height: 20),
        SectionHeader(title: 'Active recurring plans'),
        const SizedBox(height: 10),
        if (state.schedules.isEmpty)
          EmptyState(
            icon: Icons.repeat,
            title: 'No recurring schedules',
            message: 'Create a plan and we’ll remind you before each session.',
            action: FilledButton(
                onPressed: () => _editSchedule(context),
                child: const Text('Create schedule')),
          )
        else
          ...state.schedules.map((s) {
            final pet = state.pets.firstWhere(
                (p) => p.id == s.petId,
                orElse: () => state.pets.first);
            final daysUntil =
                s.nextDate.difference(DateTime.now()).inDays;
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        PetAvatar(name: pet.name, color: pet.avatarColor),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                  '${pet.name} · ${GroomCatalog.packageById(s.packageId).name}',
                                  style: Theme.of(context).textTheme.titleMedium),
                              Text(
                                  '${s.frequency} · ${s.preferredTimeSlot}',
                                  style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                        if (s.paused)
                          const GroomPill(label: 'Paused')
                        else if (daysUntil <= s.remindDaysBefore)
                          const GroomPill(label: 'Reminder due')
                        else
                          const GroomPill(label: 'Active'),
                      ],
                    ),
                    const SizedBox(height: 12),
                    InfoRow(
                      icon: Icons.calendar_today_outlined,
                      label: 'Next appointment',
                      value:
                          '${formatDate(s.nextDate)} at ${s.preferredTimeSlot} ($daysUntil day(s) away)',
                    ),
                    const SizedBox(height: 8),
                    InfoRow(
                      icon: Icons.notifications_active_outlined,
                      label: 'Reminder',
                      value: '${s.remindDaysBefore} day(s) before · local notifications',
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _editSchedule(context, existing: s),
                          icon: const Icon(Icons.edit_outlined, size: 16),
                          label: const Text('Edit'),
                        ),
                        OutlinedButton(
                          onPressed: () => state.toggleSchedulePause(s.id),
                          child: Text(s.paused ? 'Resume' : 'Pause'),
                        ),
                        TextButton(
                          onPressed: () => state.deleteSchedule(s.id),
                          child: const Text('Cancel plan'),
                        ),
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
