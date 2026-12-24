import 'package:flutter/material.dart';
import 'app_state.dart';
import 'catalog.dart';
import 'models.dart';
import 'theme.dart';
import 'widgets.dart';

class BookingsScreen extends StatefulWidget {
  final AppState state;
  final String? initialPackageId;
  final void Function() onConsumedInitialPackage;
  const BookingsScreen({
    super.key,
    required this.state,
    this.initialPackageId,
    required this.onConsumedInitialPackage,
  });

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  String? _pendingPackage;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _pendingPackage = widget.initialPackageId;
    if (_pendingPackage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onConsumedInitialPackage();
        _openBooking(packageId: _pendingPackage);
      });
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _openBooking({String? packageId}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BookingFlowScreen(
          state: widget.state,
          initialPackageId: packageId ?? 'fresh-bath',
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final upcoming = widget.state.bookings
        .where((b) =>
            b.status != BookingStatus.completed && b.status != BookingStatus.cancelled)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final history = widget.state.bookings
        .where((b) =>
            b.status == BookingStatus.completed ||
            b.status == BookingStatus.cancelled)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Text('Bookings',
                    style: Theme.of(context).textTheme.displaySmall),
              ),
              FilledButton.icon(
                onPressed: () => _openBooking(),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('New'),
                style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 42),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14))),
              ),
            ],
          ),
        ),
        TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Upcoming'),
            Tab(text: 'History'),
            Tab(text: 'Recurring'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              _BookingList(
                bookings: upcoming,
                state: widget.state,
                onRefresh: () => setState(() {}),
                onNew: () => _openBooking(),
              ),
              _BookingList(
                bookings: history,
                state: widget.state,
                onRefresh: () => setState(() {}),
                onNew: () => _openBooking(),
              ),
              _RecurringTab(state: widget.state, onNew: () => _openBooking()),
            ],
          ),
        ),
      ],
    );
  }
}

class _BookingList extends StatelessWidget {
  final List<Booking> bookings;
  final AppState state;
  final VoidCallback onRefresh;
  final VoidCallback onNew;
  const _BookingList({
    required this.bookings,
    required this.state,
    required this.onRefresh,
    required this.onNew,
  });

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return EmptyState(
        icon: Icons.event_available,
        title: 'No appointments here yet',
        message: 'Book a home grooming session and it will appear in this tab.',
        action: FilledButton(onPressed: onNew, child: const Text('Book grooming')),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: bookings.length,
      itemBuilder: (context, i) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _BookingCard(
          booking: bookings[i],
          state: state,
          onChanged: onRefresh,
        ),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final Booking booking;
  final AppState state;
  final VoidCallback onChanged;
  const _BookingCard({
    required this.booking,
    required this.state,
    required this.onChanged,
  });

  void _showTracking(BuildContext context) {
    final petName = state.petName(booking.petId);
    final groomer = booking.groomerId == 'auto'
        ? null
        : GroomCatalog.groomerById(booking.groomerId);
    final canAdvance = booking.status != BookingStatus.completed &&
        booking.status != BookingStatus.cancelled;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Groomer arrival tracking',
                style: Theme.of(ctx).textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text('Demo tracking mode · no live GPS or map API configured',
                style: Theme.of(ctx).textTheme.bodySmall),
            const SizedBox(height: 18),
            StatusPill(status: booking.status),
            const SizedBox(height: 14),
            _Timeline(status: booking.status),
            const SizedBox(height: 16),
            InfoRow(
              icon: Icons.pets,
              label: 'Pet',
              value: petName,
            ),
            const SizedBox(height: 12),
            InfoRow(
              icon: Icons.person_pin_circle_outlined,
              label: 'Groomer',
              value: groomer?.name ?? 'Automatic assignment (pending)',
            ),
            const SizedBox(height: 12),
            InfoRow(
              icon: Icons.schedule,
              label: 'Estimated arrival',
              value: booking.status == BookingStatus.onTheWay
                  ? 'About 10 minutes away (demo ETA)'
                  : '${formatDate(booking.date)} · ${booking.timeSlot}',
            ),
            const SizedBox(height: 12),
            InfoRow(
              icon: Icons.location_on_outlined,
              label: 'Service address',
              value: booking.address,
            ),
            const SizedBox(height: 18),
            if (canAdvance)
              FilledButton.icon(
                onPressed: () async {
                  await state.advanceTracking(booking.id);
                  if (ctx.mounted) Navigator.of(ctx).pop();
                  onChanged();
                },
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Advance demo status'),
              ),
          ],
        ),
      ),
    );
  }

  void _showGallery(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Before & after gallery',
                style: Theme.of(ctx).textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text('${state.petName(booking.petId)} · ${formatDate(booking.date)}',
                style: Theme.of(ctx).textTheme.bodyMedium),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _PhotoPanel(
                    title: 'Before',
                    note: booking.beforeNote ?? 'No pre-service note recorded.',
                    icon: Icons.photo_outlined,
                    bg: GroomColors.peachSoft,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PhotoPanel(
                    title: 'After',
                    note: booking.afterNote ?? 'Service still in progress.',
                    icon: Icons.auto_awesome,
                    bg: GroomColors.mintSoft,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Illustrative care notes only — upload real pet photos once a photo backend is connected.',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }

  void _showReview(BuildContext context) {
    int stars = booking.rating ?? 5;
    final controller = TextEditingController(text: booking.review ?? '');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 8, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Rate your groomer',
                style: Theme.of(ctx).textTheme.headlineSmall),
            const SizedBox(height: 12),
            StatefulBuilder(
              builder: (ctx, setLocal) => Row(
                children: List.generate(5, (i) => IconButton(
                      icon: Icon(
                        i < stars ? Icons.star : Icons.star_border,
                        color: const Color(0xFFE8A317),
                      ),
                      onPressed: () => setLocal(() => stars = i + 1),
                    )),
              ),
            ),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                  hintText: 'Share your feedback (optional)'),
              minLines: 2,
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () async {
                await state.addReview(
                    booking.id, booking.groomerId, stars, controller.text.trim());
                if (ctx.mounted) Navigator.of(ctx).pop();
                onChanged();
              },
              child: const Text('Submit review'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _cancelOrReschedule(BuildContext context, bool cancel) async {
    if (cancel) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Cancel appointment?'),
          content: const Text(
              'Cancellations are allowed up to 4 hours before your slot.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Keep')),
            FilledButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Cancel booking')),
          ],
        ),
      );
      if (confirm != true) return;
      await state.updateBooking(
          booking.copyWith(status: BookingStatus.cancelled));
    } else {
      final newDate = await showDatePicker(
        context: context,
        initialDate: booking.date.add(const Duration(days: 1)),
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 90)),
      );
      if (newDate == null) return;
      await state.updateBooking(booking.copyWith(date: newDate));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Rescheduled to ${formatDate(newDate)}')),
        );
      }
    }
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final petName = state.petName(booking.petId);
    final pkg = booking.packageId == 'custom'
        ? 'Custom (${booking.serviceIds.length} services)'
        : GroomCatalog.packageById(booking.packageId).name;
    final groomer = booking.groomerId == 'auto'
        ? 'Auto-assign'
        : GroomCatalog.groomerById(booking.groomerId).name;
    final active = booking.status != BookingStatus.completed &&
        booking.status != BookingStatus.cancelled;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                PetAvatar(name: petName),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$petName · $pkg',
                          style: Theme.of(context).textTheme.titleMedium),
                      Text('${formatDate(booking.date)} · ${booking.timeSlot}',
                          style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ),
                StatusPill(status: booking.status),
              ],
            ),
            const Divider(height: 20),
            Row(
              children: [
                Expanded(
                    child: InfoRow(
                        icon: Icons.person_outline,
                        label: 'Groomer',
                        value: groomer)),
                Expanded(
                    child: InfoRow(
                        icon: Icons.payments_outlined,
                        label: 'Total · ${booking.paymentMethod}',
                        value: rupees(booking.total))),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _showTracking(context),
                  icon: const Icon(Icons.my_location, size: 16),
                  label: const Text('Track arrival'),
                  style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12))),
                ),
                if (booking.status == BookingStatus.completed)
                  OutlinedButton.icon(
                    onPressed: () => _showGallery(context),
                    icon: const Icon(Icons.photo_library_outlined, size: 16),
                    label: const Text('Before / after'),
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12))),
                  ),
                if (booking.status == BookingStatus.completed)
                  OutlinedButton.icon(
                    onPressed: () => _showReview(context),
                    icon: const Icon(Icons.star_outline, size: 16),
                    label: Text(booking.rating != null ? 'Edit review' : 'Review'),
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12))),
                  ),
                if (active)
                  OutlinedButton(
                    onPressed: () => _cancelOrReschedule(context, false),
                    child: const Text('Reschedule'),
                  ),
                if (active)
                  TextButton(
                    onPressed: () => _cancelOrReschedule(context, true),
                    child: const Text('Cancel'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  final BookingStatus status;
  const _Timeline({required this.status});

  @override
  Widget build(BuildContext context) {
    const steps = [
      BookingStatus.confirmed,
      BookingStatus.groomerAssigned,
      BookingStatus.onTheWay,
      BookingStatus.inProgress,
      BookingStatus.completed,
    ];
    final current = steps.indexOf(status);
    return Column(
      children: List.generate(steps.length, (i) {
        final done = i <= current;
        return Row(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: done
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Icon(
                done ? Icons.check : Icons.circle,
                size: 14,
                color: done ? Colors.white : null,
              ),
            ),
            const SizedBox(width: 12),
            Text(steps[i].label,
                style: TextStyle(
                  fontWeight: done ? FontWeight.w800 : FontWeight.w500,
                  color: done
                      ? Theme.of(context).colorScheme.onSurface
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                )),
          ],
        );
      }),
    );
  }
}

class _PhotoPanel extends StatelessWidget {
  final String title;
  final String note;
  final IconData icon;
  final Color bg;
  const _PhotoPanel({
    required this.title,
    required this.note,
    required this.icon,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18),
              const SizedBox(width: 6),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 48),
          const Center(child: Text('🐾', style: TextStyle(fontSize: 34))),
          const SizedBox(height: 48),
          Text(note, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

// ── Booking creation flow ──────────────────────────────────────────────

class BookingFlowScreen extends StatefulWidget {
  final AppState state;
  final String initialPackageId;
  const BookingFlowScreen({
    super.key,
    required this.state,
    required this.initialPackageId,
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
  String _groomerId = 'auto';
  String _payment = 'UPI';
  String? _error;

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
  }

  void _choosePackage(String id) {
    setState(() {
      _packageId = id;
      if (id == 'custom') {
        _services.clear();
      } else {
        _services.clear();
        _services.addAll(GroomCatalog.packageById(id).serviceIds);
      }
    });
  }

  Future<void> _submit() async {
    if (_petId.isEmpty) {
      setState(() => _error = 'Please add a pet profile before booking.');
      return;
    }
    if (_address.trim().isEmpty) {
      setState(() => _error = 'Please select or enter a service address.');
      return;
    }
    if (_packageId == 'custom' && _services.isEmpty) {
      setState(() => _error = 'Please choose at least one service.');
      return;
    }
    setState(() => _error = null);
    await widget.state.createBooking(
      petId: _petId,
      packageId: _packageId,
      serviceIds: _services.toList(),
      date: _date,
      timeSlot: _slot,
      address: _address.trim(),
      groomerId: _groomerId,
      paymentMethod: _payment,
    );
    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking confirmed!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = GroomCatalog.totalFor(_services.toList(), _packageId);
    final duration = GroomCatalog.durationFor(_services.toList(), _packageId);

    return Scaffold(
      appBar: AppBar(title: const Text('Book grooming')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(_error!,
                  style: const TextStyle(
                      color: Color(0xFFC2394B), fontWeight: FontWeight.w700)),
            ),
          const Text('1. Choose your pet'),
          const SizedBox(height: 8),
          if (widget.state.pets.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No pet profiles yet. Add one in My Pets first.'),
              ),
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
          const Text('2. Choose a package or custom services'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...GroomCatalog.packages.map((p) => ChoiceChip(
                    label: Text('${p.name} · ${rupees(p.price)}'),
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
          const Text('3. Date and time'),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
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
              ),
            ],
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
          const Text('4. Service address'),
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
          TextField(
            controller: TextEditingController(text: _address),
            onChanged: (v) => setState(() => _address = v),
            decoration: const InputDecoration(
              hintText: 'Or enter a new address',
              prefixIcon: Icon(Icons.home_outlined),
            ),
          ),
          const SizedBox(height: 22),
          const Text('5. Preferred groomer'),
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
          const Text('6. Payment method'),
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
            'No raw card details are collected or stored by GroomGo.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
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
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _submit,
            child: const Text('Confirm booking'),
          ),
        ],
      ),
    );
  }
}

// ── Recurring schedules ────────────────────────────────────────────────

class _RecurringTab extends StatelessWidget {
  final AppState state;
  final VoidCallback onNew;
  const _RecurringTab({required this.state, required this.onNew});

  Future<void> _addSchedule(BuildContext context) async {
    if (state.pets.isEmpty) return;
    String petId = state.pets.first.id;
    String pkg = GroomCatalog.packages.first.id;
    String freq = 'Monthly';
    int days = 28;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 8, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('New recurring schedule',
                  style: Theme.of(ctx).textTheme.headlineSmall),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: petId,
                decoration: const InputDecoration(labelText: 'Pet'),
                items: state.pets
                    .map((p) => DropdownMenuItem(
                        value: p.id, child: Text('${p.name} · ${p.breed}')))
                    .toList(),
                onChanged: (v) => setLocal(() => petId = v ?? petId),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: pkg,
                decoration: const InputDecoration(labelText: 'Package'),
                items: GroomCatalog.packages
                    .map((p) => DropdownMenuItem(
                        value: p.id,
                        child: Text('${p.name} · ${rupees(p.price)}')))
                    .toList(),
                onChanged: (v) => setLocal(() => pkg = v ?? pkg),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: freq,
                decoration: const InputDecoration(labelText: 'Frequency'),
                items: ['Weekly', 'Monthly', 'Custom']
                    .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                    .toList(),
                onChanged: (v) {
                  setLocal(() {
                    freq = v ?? 'Monthly';
                    days = switch (freq) {
                      'Weekly' => 7,
                      'Monthly' => 28,
                      _ => 14,
                    };
                  });
                },
              ),
              const SizedBox(height: 14),
              Text(
                'Breed recommendation: ${GroomCatalog.adviceFor(state.pets.firstWhere((p) => p.id == petId).breed).bathFrequency}',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  await state.addSchedule(RecurringSchedule(
                    id: state.generateId('r'),
                    petId: petId,
                    packageId: pkg,
                    frequency: freq,
                    intervalDays: days,
                    nextDate: DateTime.now().add(Duration(days: days)),
                  ));
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: const Text('Save schedule'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (state.schedules.isEmpty) {
      return EmptyState(
        icon: Icons.repeat,
        title: 'No recurring schedules',
        message: 'Set up automatic grooming based on your pet’s breed.',
        action: FilledButton(
            onPressed: () => _addSchedule(context),
            child: const Text('Create schedule')),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SectionHeader(
          title: 'Recurring grooming',
          subtitle: 'Automatic plans based on breed and coat care',
          action: TextButton(
              onPressed: () => _addSchedule(context),
              child: const Text('Add')),
        ),
        const SizedBox(height: 12),
        ...state.schedules.map((s) {
          final pet = state.pets.firstWhere(
              (p) => p.id == s.petId,
              orElse: () => state.pets.first);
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
                            Text('${pet.name} · ${GroomCatalog.packageById(s.packageId).name}',
                                style: Theme.of(context).textTheme.titleMedium),
                            Text('${s.frequency} · Next: ${formatDate(s.nextDate)}',
                                style: Theme.of(context).textTheme.bodyMedium),
                          ],
                        ),
                      ),
                      if (s.paused)
                        const Chip(
                            label: Text('Paused',
                                style: TextStyle(fontSize: 11))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      OutlinedButton(
                        onPressed: () => state.toggleSchedulePause(s.id),
                        child: Text(s.paused ? 'Resume' : 'Pause'),
                      ),
                      OutlinedButton(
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
