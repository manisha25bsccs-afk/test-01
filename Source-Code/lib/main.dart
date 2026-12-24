import 'package:flutter/material.dart';
import 'app_state.dart';
import 'bookings_screen.dart';
import 'home_screen.dart';
import 'notification_service.dart';
import 'onboarding_screen.dart';
import 'pets_screen.dart';
import 'profile_screen.dart';
import 'schedule_screen.dart';
import 'services_screen.dart';
import 'theme.dart';
import 'widgets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
  // ignore: discarded_futures
  NotificationService.instance.init().whenComplete(() => state.checkReminders());
  runApp(GroomGoApp(state: state));
}

class GroomGoApp extends StatefulWidget {
  final AppState state;

  /// When true (default), launches splash -> onboarding/welcome/auth flow.
  /// Set to false to enter the main navigation shell directly.
  final bool showIntro;
  const GroomGoApp({
    super.key,
    required this.state,
    this.showIntro = true,
  });

  @override
  State<GroomGoApp> createState() => _GroomGoAppState();
}

class _GroomGoAppState extends State<GroomGoApp> {
  @override
  void initState() {
    super.initState();
    // ignore: discarded_futures
    widget.state.load().then((_) => widget.state.checkReminders());
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) => AppStateProvider(
        state: widget.state,
        child: MaterialApp(
          title: 'GroomGo',
          debugShowCheckedModeBanner: false,
          theme: GroomTheme.light(),
          darkTheme: GroomTheme.dark(),
          themeMode: widget.state.darkMode ? ThemeMode.dark : ThemeMode.light,
          home: widget.showIntro
              ? SplashScreen(state: widget.state)
              : GroomShell(state: widget.state),
        ),
      ),
    );
  }
}

class GroomShell extends StatefulWidget {
  final AppState state;
  const GroomShell({super.key, required this.state});

  @override
  State<GroomShell> createState() => _GroomShellState();
}

class _GroomShellState extends State<GroomShell> {
  int _index = 0;
  String? _initialBookingPackage;
  String? _initialGroomerId;

  void _goToTab(int index) => setState(() => _index = index);

  void _startBooking(String packageId, {String? groomerId}) {
    _initialBookingPackage = packageId;
    _initialGroomerId = groomerId;
    setState(() => _index = 1);
  }

  void _openServices() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ServicesScreen(
          state: widget.state,
          startBooking: _startBooking,
          onSelectGroomer: (groomerId) {
            Navigator.of(context).pop();
            _startBooking('basic-bath', groomerId: groomerId);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pages = [
      HomeScreen(
        state: widget.state,
        goToTab: _goToTab,
        startBooking: _startBooking,
        openServices: _openServices,
      ),
      BookingsScreen(
        state: widget.state,
        initialPackageId: _initialBookingPackage,
        initialGroomerId: _initialGroomerId,
        onConsumedInitialPackage: () {
          _initialBookingPackage = null;
          _initialGroomerId = null;
        },
        openServices: _openServices,
      ),
      PetsScreen(
        state: widget.state,
        startBooking: _startBooking,
      ),
      ScheduleScreen(
        state: widget.state,
        startBooking: _startBooking,
      ),
      ProfileScreen(
        state: widget.state,
        openServices: _openServices,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const GroomLogo(size: 36),
            const SizedBox(width: 10),
            const Text('GroomGo',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 21)),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => widget.state.setDarkMode(!widget.state.darkMode),
            icon: Icon(widget.state.darkMode
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined),
            tooltip: 'Toggle light / dark theme',
          ),
          IconButton(
            onPressed: () => _goToTab(4),
            icon: const Icon(Icons.account_circle_outlined),
            tooltip: 'Profile',
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: IndexedStack(index: _index, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goToTab,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month),
              label: 'Bookings'),
          NavigationDestination(
              icon: Icon(Icons.pets_outlined),
              selectedIcon: Icon(Icons.pets),
              label: 'My Pets'),
          NavigationDestination(
              icon: Icon(Icons.repeat_outlined),
              selectedIcon: Icon(Icons.repeat),
              label: 'Schedule'),
          NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile'),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _startBooking('basic-bath'),
        backgroundColor: cs.primary,
        foregroundColor: cs.onPrimary,
        icon: const Icon(Icons.calendar_month),
        label: const Text('Book now'),
      ),
    );
  }
}
