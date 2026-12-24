import 'package:flutter/material.dart';
import 'app_state.dart';
import 'arrival_tracking.dart';
import 'booking_details.dart';
import 'catalog.dart';
import 'models.dart';
import 'theme.dart';
import 'widgets.dart';

/// Complete appointment booking flow with validation and a confirmation screen.
class BookingFlowScreen extends StatefulWidget {
  final AppState state;
  final String initialPackageId;
  final String? initialGroomerId;
  const BookingFlowScreen({
    super.key,
    required this.state,
    required this.initialPackageId,
    this.initialGroomerId,
  });

  @override
  State<BookingFlowScreen> createState() => _BookingFlowScreenState();
}

class _BookingFlowScreenState extends State<BookingFlowScreen> {
  late String _petId;
  late String _packageId;
  final Set<String> _services = {};
  late DateTime _date;
  String _slot = GroomCatalog.timeSlots.first;
  late String _address;
  late String _groomerId;
  String _payment = 'UPI';
  final _instructions = TextEditingController();
  String? _error;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _petId = widget.state.pets.isNotEmpty ? widget.state.pets.first.id : '';
    _packageId = widget.initialPackageId;
    _services.addAll(GroomCatalog.packageById(_packageId).serviceIds);
    _date = DateTime.now().add(const Duration(days: 1));
    _address = widget.state.addresses.isNotEmpty
        ? widget.state.addresses.first.full
        : '';
    _groomerId = widget.initialGroomerId ?? 'auto';
  }

  @override
  void dispose() {
    _instructions.dispose();
    super.dispose();
  }

  void _choosePackage(String id) {
    setState(() {
      _packageId = id;
      _services.clear();
      if (id != 'custom') {
        _services.addAll(GroomCatalog.packageById(id).serviceIds);
      }
    });
  }

  Future<void> _submit() async {
    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    if (_petId.isEmpty) {
      setState(() => _error = 'Please add a pet profile before booking.');
      return;
    }
    if (_date.isBefore(today)) {
      setState(() => _error = 'Please choose today or a future date.');
      return;
    }
    if (_address.trim().length < 8) {
      setState(() => _error = 'Please enter a complete service address.');
      return;
    }
    if (_packageId == 'custom' && _services.isEmpty) {
      setState(() => _error = 'Please choose at least one service.');
      return;
    }
    setState(() {
      _error = null;
      _submitting = true;
    });
    final booking = await widget.state.createBooking(
      petId: _petId,
      packageId: _packageId,
      serviceIds: _services.toList(),
      date: _date,
      timeSlot: _slot,
      address: _address.trim(),
      groomerId: _groomerId,
      paymentMethod: _payment,
      specialInstructions: _instructions.text,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => BookingConfirmationScreen(
          state: widget.state,
          booking: booking,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.state._totalFor(_services.toList(), _packageId);
    final duration = GroomCatalog.durationFor(_services.toList(), _packageId);

    return Scaffold(
      appBar: AppBar(title: const Text('Book grooming')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFC2394B).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(_error!,
                    style: const TextStyle(
                        color: Color(0xFFC2394B), fontWeight: FontWeight.w700)),
              ),
            ),
          const Text('1. Choose your pet',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 8),
          if (widget.state.pets.isEmpty)
            const GroomCard(
              child: Text('No pet profiles yet. Add one in My Pets first.'),
            )
          else
            Wrap(
              spacing: 8,
              children: widget.state.pets.map((p) => ChoiceChip(
                    avatar: PetAvatar(name: p.name, color: p.avatarColor, radius: 12),
                    label: Text(p.name),
                    selected: _petId == p.id,
                    onSelected: (_) => setState(() => _petId = p.id),
                  )).toList(),
            ),
          const SizedBox(height: 22),
          const Text('2. Choose a package or custom services',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...GroomCatalog.packages.map((p) => ChoiceChip(
                    label: Text(
                        '${p.name} · ${rupees(widget.state.priceForPackage(p.id))}'),
                    selected: _packageId == p.id,
                    onSelected: (_) => _choosePackage(p.id),
                  )),
              ChoiceChip(
                label: const Text('Custom services'),
                selected: _packageId == 'custom',
                onSelected: (_) => _choosePackage('custom'),
              ),
            ],
          ),
          if (_packageId != 'custom') ...[
            const SizedBox(height: 8),
            Text(GroomCatalog.packageById(_packageId).tagline,
                style: Theme.of(context).textTheme.bodySmall),
            Wrap(
              spacing: 6,
              children: GroomCatalog.packageById(_packageId)
                  .serviceIds
                  .map((id) => Chip(
                        label: Text(GroomCatalog.serviceById(id).name,
                            style: const TextStyle(fontSize: 11)),
                        backgroundColor: GroomColors.mintSoft,
                      ))
                  .toList(),
            ),
          ],
          if (_packageId == 'custom') ...[
            const SizedBox(height: 10),
            ...GroomCatalog.services.map((s) => CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _services.contains(s.id),
                  onChanged: (v) => setState(() {
                    if (v == true) {
                      _services.add(s.id);
                    } else {
                      _services.remove(s.id);
                    }
                  }),
                  title: Text('${s.name} · ${rupees(s.price)}'),
                  subtitle: Text('${s.durationMinutes} min'),
                )),
          ],
          const SizedBox(height: 22),
          const Text('3. Date and time',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 90)),
              );
              if (d != null) setState(() => _date = d);
            },
            icon: const Icon(Icons.calendar_today),
            label: Text(formatDate(_date)),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: GroomCatalog.timeSlots.map((s) => ChoiceChip(
                  label: Text(s),
                  selected: _slot == s,
                  onSelected: (_) => setState(() => _slot = s),
                )).toList(),
          ),
          const SizedBox(height: 22),
          const Text('4. Service address',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 8),
          if (widget.state.addresses.isNotEmpty)
            Wrap(
              spacing: 8,
              children: widget.state.addresses
                  .map((a) => ChoiceChip(
                        label: Text(a.label),
                        selected: _address == a.full,
                        onSelected: (_) => setState(() => _address = a.full),
                      ))
                  .toList(),
            ),
          if (widget.state.addresses.isNotEmpty)
            const SizedBox(height: 8),
          GroomTextField(
            controller: TextEditingController(text: _address),
            label: 'Full service address',
            prefixIcon: Icons.home_outlined,
            onChanged: (v) => _address = v,
          ),
          const SizedBox(height: 22),
          const Text('5. Preferred groomer (sample profiles)',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Automatic assignment'),
                selected: _groomerId == 'auto',
                onSelected: (_) => setState(() => _groomerId = 'auto'),
              ),
              ...GroomCatalog.groomers
                  .where((g) => g.availableToday)
                  .map((g) => ChoiceChip(
                        label: Text(g.name),
                        selected: _groomerId == g.id,
                        onSelected: (_) => setState(() => _groomerId = g.id),
                      )),
            ],
          ),
          const SizedBox(height: 22),
          const Text('6. Special instructions (optional)',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 8),
          GroomTextField(
            controller: _instructions,
            label: 'Handling notes, allergies or access instructions',
            prefixIcon: Icons.notes_outlined,
            maxLines: 3,
          ),
          const SizedBox(height: 22),
          const Text('7. Payment method',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ['UPI', 'Card (secure checkout)', 'Cash on Service']
                .map((m) => ChoiceChip(
                      label: Text(m),
                      selected: _payment == m,
                      onSelected: (_) => setState(() => _payment = m),
                    ))
                .toList(),
          ),
          const SizedBox(height: 14),
          Text(
            'Demo checkout: no raw card details are collected or stored by GroomGo.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          GroomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Booking summary',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text('${rupees(total)} · approx. $duration min',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Theme.of(context).colorScheme.primary)),
                const SizedBox(height: 4),
                Text('${formatDate(_date)} at $_slot · $_payment'),
              ],
            ),
          ),
          const SizedBox(height: 18),
          GroomPrimaryButton(
            label: 'Confirm booking',
            icon: Icons.check_circle_outline,
            loading: _submitting,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}

extension on AppState {
  double _totalFor(List<String> serviceIds, String packageId) =>
      GroomCatalog.totalFor(serviceIds, packageId,
          priceOverrides: packagePrices);
}

/// Shown immediately after a booking is created, with direct actions to
/// track arrival, inspect details or view before/after photos.
class BookingConfirmationScreen extends StatelessWidget {
  final AppState state;
  final Booking booking;
  const BookingConfirmationScreen({
    super.key,
    required this.state,
    required this.booking,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Booking confirmed')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
        children: [
          const Icon(Icons.check_circle,
              size: 72, color: Color(0xFF2E9E5B)),
          const SizedBox(height: 12),
          Text('You’re all set!',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: 6),
          Text(
            '${state.petName(booking.petId)}’s grooming is booked for ${formatDate(booking.date)} at ${booking.timeSlot}.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          GroomCard(
            child: Column(
              children: [
                InfoRow(
                  icon: Icons.spa_outlined,
                  label: 'Package',
                  value: GroomCatalog.packageById(booking.packageId).name,
                ),
                const Divider(height: 18),
                InfoRow(
                  icon: Icons.payments_outlined,
                  label: 'Total · ${booking.paymentMethod}',
                  value: rupees(booking.total),
                ),
                const Divider(height: 18),
                InfoRow(
                  icon: Icons.location_on_outlined,
                  label: 'Service address',
                  value: booking.address,
                ),
                if (booking.specialInstructions != null) ...[
                  const Divider(height: 18),
                  InfoRow(
                    icon: Icons.notes_outlined,
                    label: 'Special instructions',
                    value: booking.specialInstructions!,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          GroomPrimaryButton(
            label: 'Track groomer arrival (demo)',
            icon: Icons.my_location,
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => ArrivalTrackingScreen(
                  state: state, booking: booking),
            )),
          ),
          const SizedBox(height: 10),
          GroomSecondaryButton(
            label: 'View booking details',
            icon: Icons.receipt_long_outlined,
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => BookingDetailsScreen(
                  state: state, booking: booking),
            )),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Back to bookings'),
          ),
        ],
      ),
    );
  }
}
