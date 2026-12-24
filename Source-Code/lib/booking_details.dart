import 'package:flutter/material.dart';
import 'app_state.dart';
import 'arrival_tracking.dart';
import 'catalog.dart';
import 'models.dart';
import 'photos_screen.dart';
import 'widgets.dart';

/// Full booking details, status, care notes, review, reschedule and cancellation.
class BookingDetailsScreen extends StatelessWidget {
  final AppState state;
  final Booking booking;
  const BookingDetailsScreen({
    super.key,
    required this.state,
    required this.booking,
  });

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
      if (context.mounted) Navigator.of(context).pop();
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
              decoration:
                  const InputDecoration(hintText: 'Share your feedback (optional)'),
              minLines: 2,
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () async {
                await state.addReview(
                    booking.id, booking.groomerId, stars, controller.text.trim());
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Submit review'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pkg = GroomCatalog.packageById(booking.packageId);
    final groomer = booking.groomerId == 'auto'
        ? null
        : GroomCatalog.groomerById(booking.groomerId);
    final active = booking.status != BookingStatus.completed &&
        booking.status != BookingStatus.cancelled;
    final photos = state.photosForBooking(booking.id);

    return Scaffold(
      appBar: AppBar(title: const Text('Booking details')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Row(
            children: [
              PetAvatar(name: state.petName(booking.petId)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${state.petName(booking.petId)} · ${pkg.name}',
                        style: Theme.of(context).textTheme.titleMedium),
                    Text('${formatDate(booking.date)} · ${booking.timeSlot}',
                        style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
              StatusPill(status: booking.status),
            ],
          ),
          const SizedBox(height: 16),
          GroomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InfoRow(
                  icon: Icons.spa_outlined,
                  label: 'Services included',
                  value: booking.serviceIds
                      .map((id) => GroomCatalog.serviceById(id).name)
                      .join(', '),
                ),
                const Divider(height: 20),
                InfoRow(
                  icon: Icons.person_outline,
                  label: 'Groomer (sample profile)',
                  value: groomer?.name ?? 'Automatically assigned',
                ),
                const Divider(height: 20),
                InfoRow(
                  icon: Icons.location_on_outlined,
                  label: 'Service address',
                  value: booking.address,
                ),
                const Divider(height: 20),
                InfoRow(
                  icon: Icons.payments_outlined,
                  label: 'Payment · ${booking.paymentMethod}',
                  value: rupees(booking.total),
                ),
                if (booking.specialInstructions != null) ...[
                  const Divider(height: 20),
                  InfoRow(
                    icon: Icons.notes_outlined,
                    label: 'Special instructions',
                    value: booking.specialInstructions!,
                  ),
                ],
                if (booking.beforeNote != null) ...[
                  const Divider(height: 20),
                  InfoRow(
                    icon: Icons.photo_outlined,
                    label: 'Before note',
                    value: booking.beforeNote!,
                  ),
                ],
                if (booking.afterNote != null) ...[
                  const Divider(height: 20),
                  InfoRow(
                    icon: Icons.auto_awesome,
                    label: 'After note',
                    value: booking.afterNote!,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ArrivalTrackingScreen(
                          state: state, booking: booking),
                    ),
                  ),
                  icon: const Icon(Icons.my_location, size: 16),
                  label: const Text('Track arrival'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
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
                  label: Text('Photos (${photos.length})'),
                ),
              ),
            ],
          ),
          if (booking.status == BookingStatus.completed) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => _showReview(context),
              icon: const Icon(Icons.star_outline, size: 16),
              label: Text(booking.rating != null ? 'Edit review' : 'Rate groomer'),
            ),
          ],
          if (active) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                      onPressed: () => _cancelOrReschedule(context, false),
                      child: const Text('Reschedule')),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextButton(
                      onPressed: () => _cancelOrReschedule(context, true),
                      child: const Text('Cancel booking')),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
