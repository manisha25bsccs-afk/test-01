import 'package:flutter/material.dart';
import 'app_state.dart';
import 'catalog.dart';
import 'theme.dart';
import 'widgets.dart';

class ServicesScreen extends StatefulWidget {
  final AppState state;
  final void Function(String packageId) startBooking;
  const ServicesScreen({super.key, required this.state, required this.startBooking});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
          controller: _tabs,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelPadding: const EdgeInsets.symmetric(horizontal: 12),
          tabs: const [
            Tab(text: 'Services'),
            Tab(text: 'Packages'),
            Tab(text: 'Breed Guide'),
            Tab(text: 'Groomers'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              _CatalogTab(startBooking: widget.startBooking),
              _PackagesTab(startBooking: widget.startBooking),
              _BreedGuideTab(state: widget.state),
              const _GroomersTab(),
            ],
          ),
        ),
      ],
    );
  }
}

class _CatalogTab extends StatelessWidget {
  final void Function(String packageId) startBooking;
  const _CatalogTab({required this.startBooking});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionHeader(
          title: 'Grooming services',
          subtitle: 'Pick à la carte or choose a combined package',
        ),
        const SizedBox(height: 14),
        ...GroomCatalog.services.map((s) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: s.accent.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(s.icon, color: s.accent),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(s.name,
                                    style: Theme.of(context).textTheme.titleMedium),
                                Text(s.suitableFor,
                                    style: Theme.of(context).textTheme.bodySmall),
                              ],
                            ),
                          ),
                          Text(rupees(s.price),
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Theme.of(context).colorScheme.primary)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(s.description,
                          style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(Icons.schedule,
                              size: 15,
                              color: Theme.of(context).colorScheme.primary),
                          const SizedBox(width: 6),
                          Text('${s.durationMinutes} min',
                              style: Theme.of(context).textTheme.bodySmall),
                          const Spacer(),
                          TextButton(
                            onPressed: () => startBooking('custom'),
                            child: const Text('Book this'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            )),
      ],
    );
  }
}

class _PackagesTab extends StatelessWidget {
  final void Function(String packageId) startBooking;
  const _PackagesTab({required this.startBooking});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionHeader(
          title: 'Grooming packages',
          subtitle: 'Combined care tuned to your pet’s needs',
        ),
        const SizedBox(height: 14),
        ...GroomCatalog.packages.map((p) {
          final saving = p.savingsFor(GroomCatalog.services);
          return Padding(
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
                          Chip(
                            label: Text(p.badge,
                                style: const TextStyle(
                                    fontSize: 11, fontWeight: FontWeight.w700)),
                            backgroundColor: GroomColors.peachSoft,
                            labelStyle: const TextStyle(color: Color(0xFF9A4B26)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(p.tagline, style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: p.serviceIds
                          .map((id) => Chip(
                                label: Text(
                                  GroomCatalog.serviceById(id).name,
                                  style: const TextStyle(fontSize: 11),
                                ),
                                backgroundColor: GroomColors.mintSoft,
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(rupees(p.price),
                            style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: cs.primary)),
                        if (saving > 0) ...[
                          const SizedBox(width: 8),
                          Text('Save ${rupees(saving)}',
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF2E9E5B))),
                        ],
                        const Spacer(),
                        Text('${p.durationMinutes} min',
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => startBooking(p.id),
                      child: const Text('Select package'),
                    ),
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

class _BreedGuideTab extends StatelessWidget {
  final AppState state;
  const _BreedGuideTab({required this.state});

  @override
  Widget build(BuildContext context) {
    final selectedPet = state.pets.isNotEmpty ? state.pets.first : null;
    final recommended = selectedPet != null
        ? GroomCatalog.adviceFor(selectedPet.breed)
        : null;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionHeader(
          title: 'Breed-based grooming',
          subtitle: 'Tailored coat-care and schedule recommendations',
        ),
        const SizedBox(height: 12),
        if (recommended != null && selectedPet != null) ...[
          Card(
            color: GroomColors.lavenderSoft,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('For ${selectedPet.name} (${selectedPet.breed})',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 10),
                  _AdviceLine(Icons.auto_awesome, 'Coat care', recommended.coatCare),
                  const SizedBox(height: 8),
                  _AdviceLine(Icons.bathtub_outlined, 'Bath frequency',
                      recommended.bathFrequency),
                  const SizedBox(height: 8),
                  _AdviceLine(Icons.spa_outlined, 'Suggestions',
                      recommended.suggestions),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
        ],
        Text('Breed library', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        ...GroomCatalog.breedAdvice.map((a) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ExpansionTile(
                title: Text(a.breed,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('Bath: ${a.bathFrequency}'),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  _AdviceLine(Icons.auto_awesome, 'Coat care', a.coatCare),
                  const SizedBox(height: 8),
                  _AdviceLine(Icons.spa_outlined, 'Suggestions', a.suggestions),
                ],
              ),
            )),
      ],
    );
  }
}

class _AdviceLine extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _AdviceLine(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
              Text(value, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}

class _GroomersTab extends StatelessWidget {
  const _GroomersTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionHeader(
          title: 'Meet our groomers',
          subtitle: 'Verified, insured and pet-first professionals',
        ),
        const SizedBox(height: 14),
        ...GroomCatalog.groomers.map((g) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          PetAvatar(
                              name: g.name, color: g.avatarColor, radius: 26),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(g.name,
                                    style: Theme.of(context).textTheme.titleMedium),
                                Text(g.role,
                                    style: Theme.of(context).textTheme.bodySmall),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              const Icon(Icons.star,
                                  size: 16, color: Color(0xFFE8A317)),
                              const SizedBox(width: 4),
                              Text('${g.rating}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(g.bio, style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        children: [
                          Chip(
                              label: Text('${g.experienceYears} yrs exp',
                                  style: const TextStyle(fontSize: 11)),
                              backgroundColor: GroomColors.mintSoft),
                          ...g.specializations.map((s) => Chip(
                                label: Text(s,
                                    style: const TextStyle(fontSize: 11)),
                              )),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            g.availableToday
                                ? Icons.check_circle
                                : Icons.schedule,
                            size: 16,
                            color: g.availableToday
                                ? const Color(0xFF2E9E5B)
                                : GroomColors.mutedInk,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            g.availableToday
                                ? 'Available today'
                                : 'Available on request',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const Spacer(),
                          Text('${g.reviews} reviews',
                              style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            )),
      ],
    );
  }
}
