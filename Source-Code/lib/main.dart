import 'package:flutter/material.dart';
import 'app_state.dart';
import 'bookings_screen.dart';
import 'home_screen.dart';
import 'onboarding_screen.dart';
import 'pets_screen.dart';
import 'profile_screen.dart';
import 'services_screen.dart';
import 'theme.dart';
import 'widgets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState();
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
    widget.state.load();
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

  void _goToTab(int index) => setState(() => _index = index);

  void _startBooking(String packageId) {
    _initialBookingPackage = packageId;
    setState(() => _index = 2);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pages = [
      HomeScreen(
        state: widget.state,
        goToTab: _goToTab,
        startBooking: _startBooking,
      ),
      ServicesScreen(
        state: widget.state,
        startBooking: _startBooking,
      ),
      BookingsScreen(
        state: widget.state,
        initialPackageId: _initialBookingPackage,
        onConsumedInitialPackage: () => _initialBookingPackage = null,
      ),
      PetsScreen(state: widget.state),
      ProfileScreen(state: widget.state),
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
              icon: Icon(Icons.spa_outlined),
              selectedIcon: Icon(Icons.spa),
              label: 'Services'),
          NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month),
              label: 'Bookings'),
          NavigationDestination(
              icon: Icon(Icons.pets_outlined),
              selectedIcon: Icon(Icons.pets),
              label: 'My Pets'),
          NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile'),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _startBooking('fresh-bath'),
        backgroundColor: cs.primary,
        foregroundColor: cs.onPrimary,
        icon: const Icon(Icons.calendar_month),
        label: const Text('Book now'),
      ),
    );
  }
}
