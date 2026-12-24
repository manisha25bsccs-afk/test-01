import 'package:flutter/material.dart';
import 'app_state.dart';
import 'catalog.dart';
import 'models.dart';
import 'widgets.dart';

class ProfileScreen extends StatelessWidget {
  final AppState state;
  const ProfileScreen({super.key, required this.state});

  Future<void> _authSheet(BuildContext context, {required bool register}) async {
    final name = TextEditingController();
    final email = TextEditingController();
    final phone = TextEditingController();
    final password = TextEditingController();
    bool obscure = true;
    String? error;

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 8, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: ListView(
            shrinkWrap: true,
            children: [
              Text(register ? 'Create account' : 'Welcome back',
                  style: Theme.of(ctx).textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(register
                  ? 'Local demo account — saved on this device'
                  : 'Sign in to your local GroomGo profile',
                  style: Theme.of(ctx).textTheme.bodySmall),
              const SizedBox(height: 14),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(error!,
                      style: const TextStyle(
                          color: Color(0xFFC2394B),
                          fontWeight: FontWeight.w700)),
                ),
              if (register)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TextField(
                    controller: name,
                    decoration: const InputDecoration(
                        labelText: 'Full name',
                        prefixIcon: Icon(Icons.person_outline)),
                  ),
                ),
              TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined)),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                    labelText: 'Phone number',
                    prefixIcon: Icon(Icons.phone_outlined)),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: password,
                obscureText: obscure,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                        obscure ? Icons.visibility : Icons.visibility_off),
                    onPressed: () => setLocal(() => obscure = !obscure),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  if (register && name.text.trim().isEmpty) {
                    setLocal(() => error = 'Please enter your name.');
                    return;
                  }
                  if (!email.text.contains('@')) {
                    setLocal(() => error = 'Enter a valid email address.');
                    return;
                  }
                  if (phone.text.trim().length < 7) {
                    setLocal(() => error = 'Enter a valid phone number.');
                    return;
                  }
                  if (password.text.length < 6) {
                    setLocal(
                        () => error = 'Password must be at least 6 characters.');
                    return;
                  }
                  await state.signIn(
                    register ? name.text : email.text.split('@').first,
                    email.text,
                    phone.text,
                  );
                  if (ctx.mounted) Navigator.of(ctx).pop(true);
                },
                child: Text(register ? 'Register' : 'Sign in'),
              ),
            ],
          ),
        ),
      ),
    );
    if (ok == true && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Signed in')));
    }
  }

  Future<void> _addressSheet(BuildContext context, {SavedAddress? existing}) async {
    final label = TextEditingController(text: existing?.label ?? 'Home');
    final house = TextEditingController(text: existing?.house ?? '');
    final street = TextEditingController(text: existing?.street ?? '');
    final city = TextEditingController(text: existing?.city ?? '');
    final stateText = TextEditingController(text: existing?.state ?? '');
    final pin = TextEditingController(text: existing?.postalCode ?? '');
    String? error;

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 8, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: ListView(
            shrinkWrap: true,
            children: [
              Text(existing == null ? 'Add address' : 'Edit address',
                  style: Theme.of(ctx).textTheme.headlineSmall),
              const SizedBox(height: 12),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(error!,
                      style: const TextStyle(
                          color: Color(0xFFC2394B),
                          fontWeight: FontWeight.w700)),
                ),
              TextField(
                  controller: label,
                  decoration: const InputDecoration(labelText: 'Label (Home / Work)')),
              const SizedBox(height: 10),
              TextField(
                  controller: house,
                  decoration: const InputDecoration(labelText: 'House / Flat No.')),
              const SizedBox(height: 10),
              TextField(
                  controller: street,
                  decoration: const InputDecoration(labelText: 'Street')),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                      child: TextField(
                          controller: city,
                          decoration: const InputDecoration(labelText: 'City'))),
                  const SizedBox(width: 10),
                  Expanded(
                      child: TextField(
                          controller: stateText,
                          decoration:
                              const InputDecoration(labelText: 'State'))),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                  controller: pin,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Postal code')),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  if ([house, street, city, stateText, pin]
                      .any((c) => c.text.trim().isEmpty)) {
                    setLocal(() => error = 'Please fill in all address fields.');
                    return;
                  }
                  final a = SavedAddress(
                    id: existing?.id ?? state.generateId('a'),
                    label: label.text.trim().isEmpty ? 'Home' : label.text.trim(),
                    house: house.text.trim(),
                    street: street.text.trim(),
                    city: city.text.trim(),
                    state: stateText.text.trim(),
                    postalCode: pin.text.trim(),
                  );
                  if (existing == null) {
                    await state.addAddress(a);
                  } else {
                    await state.updateAddress(a);
                  }
                  if (ctx.mounted) Navigator.of(ctx).pop(true);
                },
                child: const Text('Save address'),
              ),
            ],
          ),
        ),
      ),
    );
    if (ok == true && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Address saved')));
    }
  }

  void _showNotifications(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Notifications',
                      style: Theme.of(ctx).textTheme.headlineSmall),
                ),
                TextButton(
                    onPressed: () => state.markNotificationsRead(),
                    child: const Text('Mark all read')),
              ],
            ),
            const SizedBox(height: 8),
            Flexible(
              child: state.notifications.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('No notifications yet.'),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      itemCount: state.notifications.length,
                      separatorBuilder: (_, index) =>
                          const Divider(height: 16),
                      itemBuilder: (_, i) {
                        final n = state.notifications[i];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            Icons.notifications_none,
                            color: n.read
                                ? Theme.of(ctx).colorScheme.onSurfaceVariant
                                : Theme.of(ctx).colorScheme.primary,
                          ),
                          title: Text(n.title,
                              style: TextStyle(
                                  fontWeight:
                                      n.read ? FontWeight.w500 : FontWeight.w800)),
                          subtitle: Text(n.body),
                          trailing: Text('${n.time.day}/${n.time.month}',
                              style: Theme.of(ctx).textTheme.bodySmall),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAdmin(BuildContext context) {
    final completed = state.bookings
        .where((b) => b.status == BookingStatus.completed)
        .length;
    final revenue = state.bookings
        .where((b) => b.status != BookingStatus.cancelled)
        .fold<double>(0, (s, b) => s + b.total);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: ListView(
          shrinkWrap: true,
          children: [
            Text('Admin overview (demo)',
                style: Theme.of(ctx).textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text('Role-based access: local demo role only. No remote database.',
                style: Theme.of(ctx).textTheme.bodySmall),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _StatCard('Customers', '${state.userName != null ? 1 : 0}'),
                _StatCard('Pets', '${state.pets.length}'),
                _StatCard('Groomers', '${GroomCatalog.groomers.length}'),
                _StatCard('Bookings', '${state.bookings.length}'),
                _StatCard('Completed', '$completed'),
                _StatCard('Revenue', rupees(revenue)),
              ],
            ),
            const SizedBox(height: 18),
            Text('Services (${GroomCatalog.services.length})',
                style: Theme.of(ctx).textTheme.titleMedium),
            ...GroomCatalog.services.map((s) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(s.name),
                  trailing: Text(rupees(s.price)),
                )),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final paid = state.bookings
        .where((b) => b.status == BookingStatus.completed)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Profile',
                  style: Theme.of(context).textTheme.displaySmall),
            ),
            IconButton(
              onPressed: () => _showNotifications(context),
              icon: Badge(
                label: Text('${state.unreadNotifications}'),
                isLabelVisible: state.unreadNotifications > 0,
                child: const Icon(Icons.notifications_outlined),
              ),
              tooltip: 'Notifications',
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                const GroomLogo(size: 52),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(state.userName ?? 'Guest',
                          style: Theme.of(context).textTheme.titleMedium),
                      Text(state.userEmail ?? 'Not signed in',
                          style: Theme.of(context).textTheme.bodyMedium),
                      if (state.userPhone != null)
                        Text(state.userPhone!,
                            style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                if (state.isSignedIn)
                  TextButton(
                      onPressed: () => state.signOut(),
                      child: const Text('Log out'))
                else
                  FilledButton(
                    onPressed: () => _authSheet(context, register: false),
                    child: const Text('Sign in'),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        if (!state.isSignedIn)
          OutlinedButton(
            onPressed: () => _authSheet(context, register: true),
            child: const Text('Create an account'),
          ),
        const SizedBox(height: 20),

        SectionHeader(
          title: 'Saved addresses',
          action: TextButton(
              onPressed: () => _addressSheet(context),
              child: const Text('Add')),
        ),
        const SizedBox(height: 10),
        if (state.addresses.isEmpty)
          const Card(
              child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No saved addresses yet.'))),
        ...state.addresses.map((a) => Card(
              child: ListTile(
                leading: const Icon(Icons.home_outlined),
                title: Text(a.label),
                subtitle: Text(a.full),
                trailing: Wrap(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _addressSheet(context, existing: a),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => state.deleteAddress(a.id),
                    ),
                  ],
                ),
              ),
            )),
        const SizedBox(height: 18),

        SectionHeader(title: 'Settings'),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Dark theme'),
                subtitle: const Text('Material 3 dark colour scheme'),
                value: state.darkMode,
                onChanged: (v) => state.setDarkMode(v),
              ),
              SwitchListTile(
                title: const Text('In-app notifications'),
                subtitle: const Text('Booking and arrival updates'),
                value: state.notificationsEnabled,
                onChanged: (v) => state.setNotificationsEnabled(v),
              ),
              SwitchListTile(
                title: const Text('Grooming reminders'),
                subtitle: const Text('Reminders for upcoming recurring care'),
                value: state.remindersEnabled,
                onChanged: (v) => state.setRemindersEnabled(v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        SectionHeader(title: 'Payment history'),
        const SizedBox(height: 8),
        if (paid.isEmpty)
          const Card(
              child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No completed payments yet.'))),
        ...paid.map((b) => Card(
              child: ListTile(
                leading: const Icon(Icons.receipt_long_outlined),
                title: Text(
                    '${rupees(b.total)} · ${b.paymentMethod}'),
                subtitle: Text('${state.petName(b.petId)} · ${formatDate(b.date)}'),
                trailing: const Icon(Icons.check_circle,
                    color: Color(0xFF2E9E5B)),
              ),
            )),
        const SizedBox(height: 18),

        SectionHeader(title: 'Help & support'),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Frequently asked questions',
                    style: Theme.of(context).textTheme.titleMedium),
                ...GroomCatalog.faqs.map((f) => Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text('• $f',
                          style: Theme.of(context).textTheme.bodyMedium),
                    )),
                const SizedBox(height: 14),
                const Text('Contact: care@groomgo.example · +91 1800 123 456'),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text(
                              'Demo support request saved locally — no backend configured.')),
                    );
                  },
                  icon: const Icon(Icons.support_agent),
                  label: const Text('Submit support request'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: () => _showAdmin(context),
          icon: const Icon(Icons.admin_panel_settings_outlined),
          label: const Text('Admin overview (demo role)'),
        ),
        const SizedBox(height: 18),
        Text(
          'GroomGo v1.0.0+1 · Offline-first local storage\nNo secrets or third-party credentials stored.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  const _StatCard(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(value,
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Theme.of(context).colorScheme.primary)),
              const SizedBox(height: 4),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
