import 'dart:async';

import 'package:flutter/material.dart';

import 'app_state.dart';
import 'main.dart' show GroomShell;
import 'theme.dart';
import 'validation.dart';
import 'widgets.dart';

/// Branded launch screen that briefly shows the GroomGo mark, then routes to
/// onboarding / welcome / the main app shell depending on saved local state.
class SplashScreen extends StatefulWidget {
  final AppState state;
  const SplashScreen({super.key, required this.state});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const _duration = Duration(milliseconds: 1200);

  @override
  void initState() {
    super.initState();
    Timer(_duration, () {
      if (!mounted) return;
      if (!widget.state.hasSeenOnboarding) {
        _pushReplacement(const OnboardingScreen());
      } else if (!widget.state.isSignedIn) {
        _pushReplacement(const WelcomeScreen());
      } else {
        _pushReplacement(GroomShell(state: widget.state));
      }
    });
  }

  void _pushReplacement(Widget page) {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, _, _) => page,
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: groomBrandOf(context).heroGradient),
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.85, end: 1.0),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutBack,
            builder: (context, scale, child) => Transform.scale(
              scale: scale,
              child: child,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: groomBrandOf(context).cardShadow,
                  ),
                  child: const GroomLogo(size: 84),
                ),
                const SizedBox(height: 24),
                Text(
                  'GroomGo',
                  style: TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1,
                    color: groomBrandOf(context).bannerInk,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Spa day, at your doorstep',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: groomBrandOf(context)
                        .bannerInk
                        .withValues(alpha: 0.88),
                  ),
                ),
                const SizedBox(height: 36),
                SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: cs.onPrimary.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingPage {
  final IconData icon;
  final String title;
  final String description;
  final Color accent;
  final List<String> highlights;

  const _OnboardingPage({
    required this.icon,
    required this.title,
    required this.description,
    required this.accent,
    required this.highlights,
  });
}

const _pages = [
  _OnboardingPage(
    icon: Icons.spa_outlined,
    title: 'Grooming comes to you',
    description:
        'Book trusted, verified groomers who arrive at your door with everything your pet needs — no travel, no waiting rooms.',
    accent: GroomColors.mint,
    highlights: ['Bath & brush', 'Haircut & styling', 'Nail & ear care'],
  ),
  _OnboardingPage(
    icon: Icons.pin_drop_outlined,
    title: 'Follow every step',
    description:
        'Get live demo arrival status, booking confirmations and before-and-after updates so you always know how your pet is doing.',
    accent: GroomColors.peach,
    highlights: ['Arrival tracking', 'In-app updates', 'Care notes'],
  ),
  _OnboardingPage(
    icon: Icons.pets_outlined,
    title: 'Care made for their breed',
    description:
        'Save pet profiles and let breed-aware advice schedule recurring grooming that keeps every coat healthy and happy.',
    accent: GroomColors.lavender,
    highlights: ['Multiple pets', 'Breed advice', 'Recurring plans'],
  ),
];

/// Three-page swipeable introduction with skip / next / get started.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await context.readState()?.completeOnboarding();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
    );
  }

  void _next() {
    if (_index < _pages.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeInOut,
      );
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: _pages.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) => _buildPage(
                context,
                page: _pages[i],
                index: i,
                isWide: isWide,
              ),
            ),
            Positioned(
              top: 6,
              right: 12,
              child: TextButton(
                onPressed: _finish,
                child: const Text('Skip'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(
    BuildContext context, {
    required _OnboardingPage page,
    required int index,
    required bool isWide,
  }) {
    final cs = Theme.of(context).colorScheme;
    final isLast = index == _pages.length - 1;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1080),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 52, 16, 16),
          child: isWide
              ? Row(
                  children: [
                    Expanded(child: _buildVisual(context, page, wide: true)),
                    const SizedBox(width: 32),
                    Expanded(
                      child: _buildContent(
                        context,
                        cs: cs,
                        page: page,
                        index: index,
                        isLast: isLast,
                      ),
                    ),
                  ],
                )
              : Column(
                  children: [
                    _buildVisual(context, page, wide: false),
                    const SizedBox(height: 16),
                    Expanded(
                      child: SingleChildScrollView(
                        child: _buildContent(
                          context,
                          cs: cs,
                          page: page,
                          index: index,
                          isLast: isLast,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildVisual(BuildContext context, _OnboardingPage page,
      {required bool wide}) {
    return Container(
      height: wide ? double.infinity : 200,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            page.accent.withValues(alpha: 0.28),
            page.accent.withValues(alpha: 0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: wide ? 132 : 92,
              height: wide ? 132 : 92,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: groomBrandOf(context).cardShadow,
              ),
              child: Icon(page.icon, size: wide ? 62 : 44, color: page.accent),
            ),
            if (wide) ...[
              const SizedBox(height: 28),
              const GroomLogo(size: 66),
              const SizedBox(height: 12),
              Text('GroomGo', style: Theme.of(context).textTheme.displaySmall),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context, {
    required ColorScheme cs,
    required _OnboardingPage page,
    required int index,
    required bool isLast,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GroomPill(
          label: 'Step  of ',
          icon: Icons.auto_awesome,
          color: cs.primary,
        ),
        const SizedBox(height: 18),
        Text(page.title, style: Theme.of(context).textTheme.displaySmall),
        const SizedBox(height: 12),
        Text(page.description, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 22),
        ...page.highlights.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Icon(Icons.check_circle, size: 18, color: cs.primary),
                const SizedBox(width: 10),
                Text(item, style: Theme.of(context).textTheme.titleSmall),
              ],
            ),
          ),
        ),
        const SizedBox(height: 28),
        Row(
          children: [
            Row(
              children: List.generate(_pages.length, (i) {
                final active = i == index;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.only(right: 7),
                  width: active ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: active
                        ? cs.primary
                        : cs.outlineVariant.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(99),
                  ),
                );
              }),
            ),
            const Spacer(),
            GroomPrimaryButton(
              label: isLast ? 'Get started' : 'Next',
              icon: isLast ? Icons.arrow_forward : Icons.chevron_right,
              expanded: false,
              onPressed: _next,
            ),
          ],
        ),
      ],
    );
  }
}

/// Welcome / entry screen after onboarding with sign in, register and guest routes.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final state = context.readState();
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(GroomSpacing.lg),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(child: _hero(context)),
                        const SizedBox(width: 40),
                        Expanded(child: _actions(context, cs, state)),
                      ],
                    )
                  : Column(
                      children: [
                        _hero(context),
                        const SizedBox(height: 28),
                        _actions(context, cs, state),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _hero(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(GroomSpacing.xl),
      decoration: BoxDecoration(
        gradient: groomBrandOf(context).heroGradient,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const GroomLogo(size: 58),
          ),
          const SizedBox(height: 24),
          Text(
            'Happy pets,\nzero travel stress.',
            style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  color: groomBrandOf(context).bannerInk,
                ),
          ),
          const SizedBox(height: 12),
          Text(
            'Professional groomers come home to you. Pick a package, follow their arrival and keep a breed-specific care routine.',
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              color: groomBrandOf(context).bannerInk.withValues(alpha: 0.92),
            ),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              GroomPill(label: 'At-home service', icon: Icons.home_outlined),
              GroomPill(label: 'Verified groomers', icon: Icons.verified_outlined),
              GroomPill(label: 'Breed-aware care', icon: Icons.pets_outlined),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actions(BuildContext context, ColorScheme cs, AppState? state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Welcome to GroomGo',
            style: Theme.of(context).textTheme.displaySmall),
        const SizedBox(height: 8),
        Text(
          state?.isSignedIn == true
              ? 'You are signed in as ${state!.userName}. Jump straight back in or switch accounts.'
              : 'Sign in to book grooming, save your pets and track every appointment.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 28),
        GroomPrimaryButton(
          label: state?.isSignedIn == true
              ? 'Continue as ${state!.userName}'
              : 'Sign in',
          icon: Icons.login,
          onPressed: () {
            if (state?.isSignedIn == true) {
              _enterShell(context);
            } else {
              _openAuth(context, AuthMode.login);
            }
          },
        ),
        const SizedBox(height: 12),
        GroomSecondaryButton(
          label: 'Create an account',
          icon: Icons.person_add_outlined,
          onPressed: () => _openAuth(context, AuthMode.register),
        ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: () => _enterShell(context),
          icon: const Icon(Icons.skip_next_outlined),
          label: const Text('Continue as guest'),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_outline, size: 14, color: cs.onSurfaceVariant),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                'Offline-first demo — data stays on this device',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _openAuth(BuildContext context, AuthMode mode) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AuthScreen(mode: mode)),
    );
  }

  void _enterShell(BuildContext context) {
    final state = context.readState();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => GroomShell(state: state!)),
      (_) => false,
    );
  }
}

enum AuthMode { login, register }

/// Full-screen login / registration form with inline validation and
/// responsive single-column (phone) or split-panel (tablet/desktop) layout.
class AuthScreen extends StatefulWidget {
  final AuthMode mode;
  const AuthScreen({super.key, required this.mode});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _obscure = true;
  bool _acceptedTerms = false;
  bool _submitting = false;
  String? _error;

  bool get _isRegister => widget.mode == AuthMode.register;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;
    if (_isRegister && !_acceptedTerms) {
      setState(() => _error = 'Please accept the terms to create an account.');
      return;
    }

    final state = context.readState();
    if (state == null) return;
    setState(() => _submitting = true);

    final email = _email.text.trim();
    if (_isRegister) {
      await state.signIn(_name.text, email, _phone.text);
    } else {
      final isExisting =
          state.userEmail != null && state.userEmail!.toLowerCase() == email.toLowerCase();
      final name = isExisting
          ? (state.userName ?? displayNameFromEmail(email))
          : displayNameFromEmail(email);
      final phone = isExisting ? (state.userPhone ?? '') : '';
      await state.signIn(name, email, phone);
    }

    if (!mounted) return;
    setState(() => _submitting = false);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => GroomShell(state: state)),
      (_) => false,
    );
  }

  void _switchMode() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => AuthScreen(
          mode: _isRegister ? AuthMode.login : AuthMode.register,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(GroomSpacing.lg),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _brandPanel(context)),
                        const SizedBox(width: 40),
                        Expanded(child: _formPanel(context, cs)),
                      ],
                    )
                  : Column(
                      children: [
                        _compactHeader(context),
                        const SizedBox(height: 20),
                        _formPanel(context, cs),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _compactHeader(BuildContext context) {
    return Row(
      children: [
        const GroomLogo(size: 42),
        const SizedBox(width: 12),
        Text('GroomGo', style: Theme.of(context).textTheme.titleLarge),
        const Spacer(),
        TextButton(
          onPressed: () => Navigator.of(context).maybePop(),
          child: const Text('Back'),
        ),
      ],
    );
  }

  Widget _brandPanel(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(GroomSpacing.xl),
      decoration: BoxDecoration(
        gradient: groomBrandOf(context).heroGradient,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const GroomLogo(size: 58),
          ),
          const SizedBox(height: 30),
          Text(
            _isRegister ? 'Join the GroomGo family' : 'Welcome back',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: groomBrandOf(context).bannerInk,
                ),
          ),
          const SizedBox(height: 12),
          Text(
            _isRegister
                ? 'Create a local profile to book at-home grooming, store pet details and never miss a breed-appropriate bath.'
                : 'Your pets, bookings and care plans are right where you left them.',
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              color: groomBrandOf(context).bannerInk.withValues(alpha: 0.92),
            ),
          ),
          const SizedBox(height: 30),
          ...[
            'At-home bath, haircut, nails & tick care',
            'Verified groomers with arrival updates',
            'Breed-based recurring care reminders',
          ].map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Icon(Icons.check_circle_outline,
                      size: 18, color: groomBrandOf(context).bannerInk),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item,
                      style: TextStyle(
                        color: groomBrandOf(context).bannerInk,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          TextButton.icon(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Back'),
            style: TextButton.styleFrom(
                foregroundColor: groomBrandOf(context).bannerInk),
          ),
        ],
      ),
    );
  }

  Widget _formPanel(BuildContext context, ColorScheme cs) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GroomPill(
            label: _isRegister ? 'Create account' : 'Sign in',
            icon: _isRegister ? Icons.person_add_alt : Icons.login,
            color: cs.primary,
          ),
          const SizedBox(height: 14),
          Text(
            _isRegister ? 'Create your profile' : 'Sign in to GroomGo',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            _isRegister
                ? 'All details are saved locally on this device.'
                : 'Local demo sign-in — no password is transmitted or stored.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          if (_error != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: GroomColors.danger.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _error!,
                style: const TextStyle(
                  color: GroomColors.danger,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
          Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              children: [
                if (_isRegister) ...[
                  GroomTextField(
                    controller: _name,
                    label: 'Full name',
                    hintText: 'e.g. Aarav Sharma',
                    prefixIcon: Icons.person_outline,
                    validator: validateName,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),
                ],
                GroomTextField(
                  controller: _email,
                  label: 'Email address',
                  hintText: 'you@example.com',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: validateEmail,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 12),
                if (_isRegister) ...[
                  GroomTextField(
                    controller: _phone,
                    label: 'Phone number',
                    hintText: '+91 98765 43210',
                    prefixIcon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    validator: validatePhone,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),
                ],
                GroomTextField(
                  controller: _password,
                  label: 'Password',
                  hintText: 'At least 6 characters',
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscure,
                  validator: validatePassword,
                  textInputAction: _isRegister
                      ? TextInputAction.next
                      : TextInputAction.done,
                  suffix: IconButton(
                    tooltip: _obscure ? 'Show password' : 'Hide password',
                    icon: Icon(
                      _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                if (_isRegister) ...[
                  const SizedBox(height: 12),
                  GroomTextField(
                    controller: _confirm,
                    label: 'Confirm password',
                    hintText: 'Re-enter your password',
                    prefixIcon: Icons.lock_reset_outlined,
                    obscureText: _obscure,
                    validator: (v) =>
                        validateConfirmPassword(_password.text, v),
                    textInputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Checkbox(
                        value: _acceptedTerms,
                        onChanged: (v) =>
                            setState(() => _acceptedTerms = v ?? false),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            'I agree to the GroomGo local demo terms and privacy notice.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (!_isRegister)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Local demo: there is no remote account to reset. Use any valid email to sign in.',
                    ),
                  ),
                ),
                child: const Text('Forgot password?'),
              ),
            ),
          const SizedBox(height: 12),
          GroomPrimaryButton(
            label: _isRegister ? 'Create account' : 'Sign in',
            icon: _isRegister ? Icons.person_add_alt : Icons.login,
            loading: _submitting,
            onPressed: _submit,
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                _isRegister
                    ? 'Already have an account?'
                    : 'New to GroomGo?',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              TextButton(
                onPressed: _switchMode,
                child: Text(_isRegister ? 'Sign in' : 'Create account'),
              ),
            ],
          ),
          TextButton(
            onPressed: () {
              final state = context.readState();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => GroomShell(state: state!)),
                (_) => false,
              );
            },
            child: const Text('Continue as guest'),
          ),
        ],
      ),
    );
  }
}

/// Small helper to read the nearest ancestor [AppState] provided above
/// [MaterialApp] via [AnimatedBuilder].
extension AppStateLookup on BuildContext {
  AppState? readState() => dependOnInheritedWidgetOfExactType<_AppStateScope>()?.state;
}

class _AppStateScope extends InheritedWidget {
  final AppState state;
  const _AppStateScope({required this.state, required super.child});

  @override
  bool updateShouldNotify(_AppStateScope oldWidget) => oldWidget.state != state;
}

/// Wraps the app with an inherited [AppState] so intro/auth screens can read it
/// without needing a constructor parameter on every screen.
class AppStateProvider extends StatelessWidget {
  final AppState state;
  final Widget child;
  const AppStateProvider({
    super.key,
    required this.state,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => _AppStateScope(state: state, child: child);
}
