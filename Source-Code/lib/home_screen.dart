import 'package:flutter/material.dart';
import 'app_state.dart';
import 'catalog.dart';
import 'models.dart';
import 'theme.dart';
import 'widgets.dart';

class HomeScreen extends StatelessWidget {
  final AppState state;
  final void Function(int tab) goToTab;
  final void Function(String packageId) startBooking;
  final VoidCallback openServices;

  const HomeScreen({
    super.key,
    required this.state,
    required this.goToTab,
    required this.startBooking,
    required this.openServices,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final name = state.userName?.split(' ').first ?? 'there';
    final upcoming = state.upcomingBookings;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        // Welcome banner
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                GroomColors.mint.withValues(
                    alpha: cs.brightness == Brightness.dark ? 0.35 : 0.95),
                const Color(0xFF8ED8C4),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.all(22),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hi $name! 👋',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0E4B3E),
                        )),
                    const SizedBox(height: 6),
                    const Text(
                      'Spa day at home,\nzero travel stress.',
                      style: TextStyle(
                        fontSize: 24,
                        height: 1.18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF093A30),
                      ),
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      onPressed: () => startBooking('basic-bath'),
                      icon: const Icon(Icons.calendar_month, size: 18),
                      label: const Text('Book a grooming'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF0E4B3E),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 42),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.35),
                  shape: BoxShape.circle,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.asset(
                    'assets/images/groomgo_logo.png',
                    width: 66,
                    height: 66,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Quick actions
        SectionHeader(title: 'Quick actions'),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _QuickAction(
                icon: Icons.calendar_month_outlined,
                label: 'Book now',
                onTap: () => startBooking('basic-bath'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _QuickAction(
                icon: Icons.my_location,
                label: 'Track groomer',
                onTap: () => goToTab(1),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _QuickAction(
                icon: Icons.pets_outlined,
                label: 'My pets',
                onTap: () => goToTab(2),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _QuickAction(
                icon: Icons.repeat_outlined,
                label: 'Schedule',
                onTap: () => goToTab(3),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Pet cards
        SectionHeader(
          title: 'Your pets',
          subtitle: 'Tap a pet to view care details and photos',
          action: TextButton(
              onPressed: () => goToTab(2), child: const Text('Manage')),
        ),
        const SizedBox(height: 10),
        if (state.pets.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Add your first pet in My Pets to personalise grooming.'),
            ),
          )
        else
          SizedBox(
            height: 124,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: state.pets.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final p = state.pets[i];
                return SizedBox(
                  width: 176,
                  child: GroomCard(
                    onTap: () => goToTab(2),
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        PetAvatar(name: p.name, color: p.avatarColor, radius: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(p.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleSmall),
                              const SizedBox(height: 2),
                              Text(p.breed,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall),
                              Text('${p.weightKg} kg · ${p.gender.label}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        const SizedBox(height: 24),

        // Upcoming appointment strip
        if (upcoming.isNotEmpty) ...[
          SectionHeader(
            title: 'Upcoming appointment',
            action: TextButton(
              onPressed: () => goToTab(1),
              child: const Text('View all'),
            ),
          ),
          const SizedBox(height: 10),
          GroomCard(
            onTap: () => goToTab(1),
            child: Row(
              children: [
                PetAvatar(
                  name: state.petName(upcoming.first.petId),
                  color: state.pets
                      .firstWhere((p) => p.id == upcoming.first.petId,
                          orElse: () => state.pets.first)
                      .avatarColor,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${state.petName(upcoming.first.petId)} · ${GroomCatalog.packageById(upcoming.first.packageId).name}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${formatDate(upcoming.first.date)} at ${upcoming.first.timeSlot}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                StatusPill(status: upcoming.first.status),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],

        // Promotions
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: GroomColors.peachSoft,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Icon(Icons.local_offer_outlined,
                  size: 30, color: Color(0xFFB25A2B)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Save up to ₹500 on bundles',
                        style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 3),
                    Text('Premium Spa includes all five grooming services.',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              TextButton(
                  onPressed: () => startBooking('premium-spa'),
                  child: const Text('Book')),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Grooming categories
        SectionHeader(
          title: 'Grooming services',
          subtitle: 'Professional care for dogs and cats',
          action: TextButton(
            onPressed: openServices,
            child: const Text('All services'),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 136,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: GroomCatalog.services.length,
            separatorBuilder: (_, index) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final s = GroomCatalog.services[i];
              return SizedBox(
                width: 148,
                child: Card(
                  color: s.accent.withValues(
                      alpha: cs.brightness == Brightness.dark ? 0.18 : 0.13),
                  child: InkWell(
                    onTap: openServices,
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(s.icon, color: s.accent, size: 26),
                          const Spacer(),
                          Text(s.name,
                              maxLines: 2,
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Text('${rupees(s.price)} · ${s.durationMinutes} min',
                              style: const TextStyle(
                                  fontSize: 11, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 24),

        SectionHeader(
          title: 'Featured packages',
          subtitle: 'Bundle care and save',
        ),
        const SizedBox(height: 12),
        ...GroomCatalog.packages.take(3).map((p) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(p.name,
                                style: Theme.of(context).textTheme.titleMedium),
                          ),
                          if (p.badge.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 9, vertical: 4),
                              decoration: BoxDecoration(
                                color: GroomColors.peachSoft,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(p.badge,
                                  style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF9A4B26))),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(p.tagline,
                          style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(rupees(state.priceForPackage(p.id)),
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: cs.primary)),
                          const SizedBox(width: 8),
                          Text('· ${p.durationMinutes} min',
                              style: Theme.of(context).textTheme.bodyMedium),
                          const Spacer(),
                          OutlinedButton(
                            onPressed: () => startBooking(p.id),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 36),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text('Select'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            )),
        const SizedBox(height: 8),

        SectionHeader(
          title: 'Meet your groomers',
          subtitle: 'Sample profiles — not real staff or live contacts',
          action: TextButton(
              onPressed: openServices, child: const Text('View all')),
        ),
        const SizedBox(height: 10),
        Row(
          children: GroomCatalog.groomers.take(3).map((g) => Expanded(
                child: Column(
                  children: [
                    ClipOval(
                      child: Image.asset(
                        g.photoAsset,
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(g.name.split(' ').first,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall),
                    Text('★ ${g.rating}',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              )).toList(),
        ),
        const SizedBox(height: 24),

        SectionHeader(title: 'Why groom at home?'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: const [
            _BenefitChip(Icons.home_outlined, 'No travel stress'),
            _BenefitChip(Icons.verified_user_outlined, 'Verified groomers'),
            _BenefitChip(Icons.photo_library_outlined, 'Before & after photos'),
            _BenefitChip(Icons.calendar_today_outlined, 'Recurring schedules'),
          ],
        ),
        const SizedBox(height: 24),

        SectionHeader(title: 'Loved by pet parents'),
        const SizedBox(height: 12),
        ...GroomCatalog.testimonials.map(
          (t) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.format_quote,
                        color: GroomColors.lavender, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(t,
                            style: Theme.of(context).textTheme.bodyMedium)),
                  ],
                ),
              ),
            ),
          ),
        ),
        const Divider(height: 32),
        Text(
          'GroomGo · On-demand home pet grooming\nOffline-first demo · ${state.pets.length} pets · ${state.bookings.length} bookings stored locally',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GroomCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      showShadow: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: cs.primary, size: 20),
          const SizedBox(height: 4),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _BenefitChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _BenefitChip(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: GroomColors.mintSoft,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF1E8A6E)),
          const SizedBox(width: 6),
          Text(label,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E6B56))),
        ],
      ),
    );
  }
}
