import 'package:flutter/material.dart';
import 'app_state.dart';
import 'arrival_tracking.dart';
import 'booking_details.dart';
import 'booking_flow.dart';
import 'catalog.dart';
import 'models.dart';
import 'photos_screen.dart';
import 'widgets.dart';

class BookingsScreen extends StatefulWidget {
  final AppState state;
  final String? initialPackageId;
  final String? initialGroomerId;
  final void Function() onConsumedInitialPackage;
  final VoidCallback openServices;
  const BookingsScreen({
    super.key,
    required this.state,
    this.initialPackageId,
    this.initialGroomerId,
    required this.onConsumedInitialPackage,
    required this.openServices,
  });

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  String? _pendingPackage;
  String? _pendingGroomer;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _pendingPackage = widget.initialPackageId;
    _pendingGroomer = widget.initialGroomerId;
    if (_pendingPackage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onConsumedInitialPackage();
        _openBooking(
            packageId: _pendingPackage, groomerId: _pendingGroomer);
      });
    }
  }

  @override
  void didUpdateWidget(covariant BookingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The screen stays mounted inside GroomShell's IndexedStack, so a new
    // package/groomer request arrives through widget updates rather than initState.
    if (widget.initialPackageId != null &&
        widget.initialPackageId != oldWidget.initialPackageId) {
      _pendingPackage = widget.initialPackageId;
      _pendingGroomer = widget.initialGroomerId;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onConsumedInitialPackage();
        _openBooking(
            packageId: _pendingPackage, groomerId: _pendingGroomer);
      });
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _openBooking({String? packageId, String? groomerId}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BookingFlowScreen(
          state: widget.state,
          initialPackageId: packageId ?? 'basic-bath',
          initialGroomerId: groomerId,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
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
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              _BookingList(
                bookings: widget.state.upcomingBookings,
                state: widget.state,
                onRefresh: () => setState(() {}),
                onNew: () => _openBooking(),
                history: false,
              ),
              _BookingList(
                bookings: widget.state.historyBookings,
                state: widget.state,
                onRefresh: () => setState(() {}),
                onNew: () => _openBooking(),
                history: true,
              ),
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
  final bool history;
  const _BookingList({
    required this.bookings,
    required this.state,
    required this.onRefresh,
    required this.onNew,
    required this.history,
  });

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return EmptyState(
        icon: Icons.event_available,
        title: history ? 'No grooming history yet' : 'No upcoming appointments',
        message: history
            ? 'Completed and cancelled appointments, notes and before-and-after photos will appear here.'
            : 'Book a home grooming session and it will appear in this tab.',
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

  @override
  Widget build(BuildContext context) {
    final pet = state.pets.firstWhere(
      (p) => p.id == booking.petId,
      orElse: () => const Pet(
          id: '', name: 'Pet', animal: AnimalType.dog,
          breed: '', ageYears: 0, weightKg: 0),
    );
    final pkg = GroomCatalog.packageById(booking.packageId);
    final groomer = booking.groomerId == 'auto'
        ? 'Auto-assign'
        : GroomCatalog.groomerById(booking.groomerId).name;
    final photos = state.photosForBooking(booking.id);
    final active = booking.status != BookingStatus.completed &&
        booking.status != BookingStatus.cancelled;

    return GroomCard(
      onTap: () async {
        await Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => BookingDetailsScreen(state: state, booking: booking),
        ));
        onChanged();
      },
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
                    Text('${pet.name} · ${pkg.name}',
                        style: Theme.of(context).textTheme.titleMedium),
                    Text('${pet.breed} · ${formatDate(booking.date)} · ${booking.timeSlot}',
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
                      label: 'Groomer (sample)',
                      value: groomer)),
              Expanded(
                  child: InfoRow(
                      icon: Icons.payments_outlined,
                      label: 'Total · ${booking.paymentMethod}',
                      value: rupees(booking.total))),
            ],
          ),
          if (booking.afterNote != null || booking.beforeNote != null) ...[
            const SizedBox(height: 10),
            if (booking.beforeNote != null)
              Text('Before: ${booking.beforeNote}',
                  style: Theme.of(context).textTheme.bodySmall),
            if (booking.afterNote != null)
              Text('After: ${booking.afterNote}',
                  style: Theme.of(context).textTheme.bodySmall),
          ],
          if (photos.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 64,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: photos.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) => ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: GroomPhotoImage(
                      imageData: photos[i].imageData,
                      width: 76,
                      height: 64),
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () async {
                  await Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => ArrivalTrackingScreen(
                        state: state, booking: booking),
                  ));
                  onChanged();
                },
                icon: const Icon(Icons.my_location, size: 16),
                label: const Text('Track arrival'),
              ),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => GroomingPhotosScreen(
                      state: state,
                      initialPetId: booking.petId,
                      initialBookingId: booking.id,
                    ),
                  ),
                ),
                icon: const Icon(Icons.photo_library_outlined, size: 16),
                label: Text('Photos${photos.isEmpty ? '' : ' (${photos.length})'}'),
              ),
              if (active)
                TextButton(
                    onPressed: () async {
                      await Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => BookingDetailsScreen(
                            state: state, booking: booking),
                      ));
                      onChanged();
                    },
                    child: const Text('Details / cancel')),
            ],
          ),
        ],
      ),
    );
  }
}
