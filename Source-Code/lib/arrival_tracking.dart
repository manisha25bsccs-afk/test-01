import 'package:flutter/material.dart';
import 'app_state.dart';
import 'catalog.dart';
import 'models.dart';
import 'theme.dart';
import 'widgets.dart';

/// Clearly labelled simulated arrival tracking screen with status timeline,
/// estimated arrival and a schematic (non-GPS) map interface.
class ArrivalTrackingScreen extends StatelessWidget {
  final AppState state;
  final Booking booking;
  const ArrivalTrackingScreen({
    super.key,
    required this.state,
    required this.booking,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final groomer = booking.groomerId == 'auto'
        ? null
        : GroomCatalog.groomerById(booking.groomerId);
    final canAdvance = booking.status != BookingStatus.completed &&
        booking.status != BookingStatus.cancelled;
    final progress = switch (booking.status) {
      BookingStatus.confirmed => 0.08,
      BookingStatus.groomerAssigned => 0.28,
      BookingStatus.onTheWay => 0.62,
      BookingStatus.inProgress => 0.88,
      BookingStatus.completed => 1.0,
      BookingStatus.cancelled => 0.0,
    };
    final eta = switch (booking.status) {
      BookingStatus.onTheWay => 'About 10 minutes away (demo ETA)',
      BookingStatus.inProgress => 'Groomer is at your home',
      BookingStatus.completed => 'Visit completed',
      BookingStatus.cancelled => 'Appointment cancelled',
      _ => '${formatDate(booking.date)} · ${booking.timeSlot}',
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Arrival tracking')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: GroomColors.peachSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.science_outlined,
                    size: 18, color: Color(0xFF9A4B26)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Simulation mode — schematic map and ETA only. No live GPS or map service is connected.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: StatusPill(status: booking.status)),
              Text('${state.petName(booking.petId)}’s booking',
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 220,
              child: DemoArrivalMap(progress: progress),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Demo route: groomer van → your address (not a real map)',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 20),
          GroomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Estimated arrival',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(eta,
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: cs.primary)),
                const SizedBox(height: 12),
                InfoRow(
                  icon: Icons.person_pin_circle_outlined,
                  label: 'Groomer (sample profile)',
                  value: groomer?.name ?? 'Automatic assignment pending',
                ),
                if (groomer != null) ...[
                  const SizedBox(height: 8),
                  InfoRow(
                    icon: Icons.phone_outlined,
                    label: 'Sample contact',
                    value: groomer.phone,
                  ),
                ],
                const SizedBox(height: 8),
                InfoRow(
                  icon: Icons.location_on_outlined,
                  label: 'Service address',
                  value: booking.address,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('Status timeline',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          _Timeline(status: booking.status),
          if (canAdvance) ...[
            const SizedBox(height: 20),
            GroomPrimaryButton(
              label: 'Advance demo status',
              icon: Icons.arrow_forward,
              onPressed: () async {
                await state.advanceTracking(booking.id);
                if (context.mounted) Navigator.of(context).pop();
              },
            ),
            const SizedBox(height: 8),
            Text(
              'Use this button to preview each stage: Assigned → On the way → In progress → Completed.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

/// Schematic route illustration drawn with a CustomPainter (no map API/GPS).
class DemoArrivalMap extends StatelessWidget {
  final double progress;
  const DemoArrivalMap({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DemoMapPainter(progress: progress),
      child: const SizedBox(width: double.infinity, height: 220),
    );
  }
}

class _DemoMapPainter extends CustomPainter {
  final double progress;
  const _DemoMapPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFFE9F3EE);
    canvas.drawRect(Offset.zero & size, bg);

    // Subtle park blocks and roads.
    final block = Paint()..color = const Color(0xFFD4E9DA);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(14, 16, 80, 62), const Radius.circular(12)),
      block,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(size.width - 110, size.height - 82, 92, 62),
          const Radius.circular(12)),
      block,
    );
    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(0, size.height * 0.5),
        Offset(size.width, size.height * 0.5), road);
    canvas.drawLine(Offset(size.width * 0.35, 0),
        Offset(size.width * 0.35, size.height), road);
    canvas.drawLine(Offset(size.width * 0.74, 0),
        Offset(size.width * 0.74, size.height), road);

    final start = Offset(size.width * 0.15, size.height * 0.5);
    final mid = Offset(size.width * 0.35, size.height * 0.5);
    final turn = Offset(size.width * 0.35, size.height * 0.22);
    final end = Offset(size.width * 0.74, size.height * 0.22);
    final home = Offset(size.width * 0.74, size.height * 0.5);

    final route = Paint()
      ..color = const Color(0xFF2E9E7E)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(mid.dx, mid.dy)
      ..lineTo(turn.dx, turn.dy)
      ..lineTo(end.dx, end.dy)
      ..lineTo(home.dx, home.dy);
    canvas.drawPath(path, route);

    // Moving groomer pin along the schematic route.
    final t = progress.clamp(0.0, 1.0);
    final Offset pin;
    if (t < 0.3) {
      pin = Offset.lerp(start, mid, t / 0.3)!;
    } else if (t < 0.55) {
      pin = Offset.lerp(mid, turn, (t - 0.3) / 0.25)!;
    } else if (t < 0.82) {
      pin = Offset.lerp(turn, end, (t - 0.55) / 0.27)!;
    } else {
      pin = Offset.lerp(end, home, (t - 0.82) / 0.18)!;
    }

    final pinBg = Paint()..color = const Color(0xFF0E6E5A);
    canvas.drawCircle(pin, 15, pinBg);
    final icon = Icons.directions_car;
    final tp = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontSize: 17,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, pin - Offset(tp.width / 2, tp.height / 2));

    // Destination pin.
    final homeBg = Paint()..color = const Color(0xFFE88B5A);
    canvas.drawCircle(home, 14, homeBg);
    final homeIcon = Icons.home;
    final homeTp = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(homeIcon.codePoint),
        style: TextStyle(
          fontFamily: homeIcon.fontFamily,
          package: homeIcon.fontPackage,
          fontSize: 15,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    homeTp.paint(canvas, home - Offset(homeTp.width / 2, homeTp.height / 2));

    final label = TextPainter(
      text: const TextSpan(
        text: 'DEMO MAP · NOT LIVE GPS',
        style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: Color(0xFF4D7066)),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(canvas, Offset(12, size.height - 24));
  }

  @override
  bool shouldRepaint(covariant _DemoMapPainter old) =>
      old.progress != progress;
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
    return GroomCard(
      child: Column(
        children: List.generate(steps.length, (i) {
          final done = i <= current;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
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
            ),
          );
        }),
      ),
    );
  }
}
