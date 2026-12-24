import 'package:flutter/material.dart';
import 'app_state.dart';
import 'catalog.dart';
import 'models.dart';
import 'theme.dart';
import 'widgets.dart';

class ServicesScreen extends StatefulWidget {
  final AppState state;
  final void Function(String packageId) startBooking;
  final void Function(String groomerId)? onSelectGroomer;
  const ServicesScreen({
    super.key,
    required this.state,
    required this.startBooking,
    this.onSelectGroomer,
  });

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
              _PackagesTab(
                  state: widget.state, startBooking: widget.startBooking),
              _BreedGuideTab(state: widget.state),
              _GroomersTab(
                  state: widget.state,
                  onSelectGroomer: widget.onSelectGroomer),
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
  final AppState state;
  final void Function(String packageId) startBooking;
  const _PackagesTab({
    required this.state,
    required this.startBooking,
  });

  Future<void> _showDetails(BuildContext context, GroomingPackage p) async {
    final price = state.priceForPackage(p.id);
    final priceController = TextEditingController(text: '$price');
    final full = p.serviceIds.fold<double>(
        0,
        (sum, id) =>
            sum + GroomCatalog.serviceById(id).price);
    final saving = (full - price).clamp(0.0, double.infinity).toDouble();
    final edited = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 8, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: ListView(
          shrinkWrap: true,
          children: [
            Text(p.name, style: Theme.of(ctx).textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text(p.tagline, style: Theme.of(ctx).textTheme.bodyMedium),
            const SizedBox(height: 12),
            GroomPill(label: 'Approx. ${p.durationMinutes} min',
                icon: Icons.schedule),
            const SizedBox(height: 14),
            Text('Included services',
                style: Theme.of(ctx).textTheme.titleSmall),
            ...p.serviceIds.map((id) {
              final s = GroomCatalog.serviceById(id);
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(s.icon, color: s.accent),
                title: Text(s.name),
                subtitle: Text(s.description, maxLines: 2),
                trailing: Text(rupees(s.price)),
              );
            }),
            const Divider(),
            Text('Package price: ${rupees(price)}'
                '${saving > 0 ? ' · Save ${rupees(saving)}' : ''}',
                style: Theme.of(ctx).textTheme.titleSmall),
            const SizedBox(height: 14),
            Text('Demo price configuration (saved locally)',
                style: Theme.of(ctx).textTheme.bodySmall),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                        labelText: 'Price (₹)', prefixIcon: Icon(Icons.edit)),
                    controller: priceController,
                    onSubmitted: (v) async {
                      final value = double.tryParse(v);
                      if (value != null && value > 0 && ctx.mounted) {
                        await state.setPackagePrice(p.id, value);
                        if (ctx.mounted) Navigator.of(ctx).pop(true);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  onPressed: () async {
                    final value = double.tryParse(priceController.text);
                    if (value != null && value > 0) {
                      await state.setPackagePrice(p.id, value);
                      if (ctx.mounted) Navigator.of(ctx).pop(true);
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextButton(
                onPressed: () async {
                  await state.resetPackagePrices();
                  if (ctx.mounted) Navigator.of(ctx).pop(true);
                },
                child: const Text('Reset all prices to defaults')),
          ],
        ),
      ),
    );
    if (edited == true && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Package price saved')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionHeader(
          title: 'Grooming packages',
          subtitle: 'Basic Bath, Full Grooming, Nail Care, Tick Treatment, Premium Spa',
        ),
        const SizedBox(height: 14),
        ...GroomCatalog.packages.map((p) {
          final price = state.priceForPackage(p.id);
          final full = p.serviceIds.fold<double>(
              0,
              (sum, id) => sum + GroomCatalog.serviceById(id).price);
          final saving = (full - price).clamp(0.0, double.infinity).toDouble();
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
                        Text(rupees(price),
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
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                              onPressed: () => _showDetails(context, p),
                              child: const Text('Details & price')),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton(
                            onPressed: () => startBooking(p.id),
                            child: const Text('Select package'),
                          ),
                        ),
                      ],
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
  final AppState state;
  final void Function(String groomerId)? onSelectGroomer;
  const _GroomersTab({required this.state, this.onSelectGroomer});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionHeader(
          title: 'Meet our groomers',
          subtitle: 'Sample profiles only — illustrative photos and contact details',
        ),
        const SizedBox(height: 8),
        const GroomPill(
          label: 'Sample data · no real groomers or live phone numbers',
          icon: Icons.info_outline,
        ),
        const SizedBox(height: 14),
        ...GroomCatalog.groomers.map((g) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GroomCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ClipOval(
                          child: Image.asset(
                            g.photoAsset,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                          ),
                        ),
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
                            label: Text('${g.experienceYears} yrs exp'),
                            backgroundColor: GroomColors.mintSoft),
                        ...g.specializations.map((s) => Chip(
                              label: Text(s,
                                  style: const TextStyle(fontSize: 11)),
                            )),
                      ],
                    ),
                    const SizedBox(height: 8),
                    InfoRow(
                      icon: Icons.phone_outlined,
                      label: 'Contact (sample only)',
                      value: g.phone,
                    ),
                    const SizedBox(height: 6),
                    InfoRow(
                      icon: Icons.mail_outline,
                      label: 'Email (sample only)',
                      value: g.email,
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
                              ? 'Available today (demo)'
                              : 'Available on request (demo)',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const Spacer(),
                        Text('${g.reviews} sample reviews',
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: OutlinedButton.icon(
                        onPressed: onSelectGroomer == null
                            ? null
                            : () => onSelectGroomer!(g.id),
                        icon: const Icon(Icons.calendar_month, size: 16),
                        label: const Text('Request this groomer'),
                      ),
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }
}
