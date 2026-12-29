import 'package:material_ui/material_ui.dart';
import '../core/theme/app_theme.dart';
import '../l10n/app_strings.dart';
import '../state/savevia_store.dart';

class AuthValidators {
  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _mobileRegex = RegExp(r'^\d{10}$');

  static String? validateName(String? value) {
    final v = (value ?? '').trim();
    if (v.length < 2) return 'Enter at least 2 characters for full name.';
    return null;
  }

  static String? validateEmail(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Email address is required.';
    if (!_emailRegex.hasMatch(v)) return 'Enter a valid email address.';
    return null;
  }

  static String? validateMobile(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Mobile number is required.';
    if (!_mobileRegex.hasMatch(v)) return 'Enter a valid 10-digit mobile number.';
    return null;
  }

  static String? validatePassword(String? value) {
    final v = value ?? '';
    if (v.length < 6) return 'Password must be at least 6 characters.';
    return null;
  }

  static String? validateConfirmPassword(String? value, String original) {
    if ((value ?? '').isEmpty) return 'Please confirm your password.';
    if (value != original) return 'Passwords do not match.';
    return null;
  }
}

class _AuthHeaderBanner extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _AuthHeaderBanner({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppGradients.heroBanner,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppPalette.crispWhite.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: AppPalette.crispWhite, size: 28),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: AppPalette.crispWhite,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppPalette.crispWhite.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}

class _GradientSubmitButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _GradientSubmitButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AppGradients.actionButton,
          borderRadius: BorderRadius.circular(14),
        ),
        child: FilledButton.icon(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: AppPalette.crispWhite,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          icon: Icon(icon, size: 19),
          label: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  final SaveviaStore store;
  final AppStrings strings;

  const LoginScreen({
    super.key,
    required this.store,
    required this.strings,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    widget.store.signIn(email: _emailController.text);
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _AuthHeaderBanner(
                    icon: Icons.lock_open_rounded,
                    title: strings.text('loginTitle'),
                    subtitle: strings.text('loginSubtitle'),
                  ),
                  const SizedBox(height: 18),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Form(
                        key: _formKey,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                labelText: strings.text('emailLabel'),
                                prefixIcon: const Icon(Icons.email_outlined),
                              ),
                              validator: AuthValidators.validateEmail,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              decoration: InputDecoration(
                                labelText: strings.text('passwordLabel'),
                                prefixIcon: const Icon(Icons.lock_outline_rounded),
                                suffixIcon: IconButton(
                                  tooltip: 'Toggle password visibility',
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_rounded
                                        : Icons.visibility_off_rounded,
                                  ),
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                ),
                              ),
                              validator: AuthValidators.validatePassword,
                            ),
                            const SizedBox(height: 6),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    buildSmoothRoute(
                                      ForgotPasswordScreen(strings: strings),
                                    ),
                                  );
                                },
                                child: Text(strings.text('forgotPassword')),
                              ),
                            ),
                            const SizedBox(height: 8),
                            _GradientSubmitButton(
                              icon: Icons.login_rounded,
                              label: strings.text('signIn'),
                              onPressed: _submit,
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    buildSmoothRoute(
                                      GuestLoginScreen(
                                        store: widget.store,
                                        strings: strings,
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.person_outline_rounded),
                                label: Text(strings.text('guestBtn')),
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  buildSmoothRoute(
                                    RegistrationScreen(
                                      store: widget.store,
                                      strings: strings,
                                    ),
                                  ),
                                );
                              },
                              child: Text(strings.text('noAccount')),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RegistrationScreen extends StatefulWidget {
  final SaveviaStore store;
  final AppStrings strings;

  const RegistrationScreen({
    super.key,
    required this.store,
    required this.strings,
  });

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _register() {
    if (!_formKey.currentState!.validate()) return;
    widget.store.registerUser(
      name: _nameController.text,
      email: _emailController.text,
    );
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;
    return Scaffold(
      appBar: AppBar(title: Text(strings.text('registerTitle'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                children: [
                  _AuthHeaderBanner(
                    icon: Icons.person_add_alt_1_rounded,
                    title: strings.text('registerTitle'),
                    subtitle: strings.text('registerSubtitle'),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Form(
                        key: _formKey,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _nameController,
                              decoration: InputDecoration(
                                labelText: strings.text('fullNameLabel'),
                                prefixIcon: const Icon(Icons.badge_outlined),
                              ),
                              validator: AuthValidators.validateName,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                labelText: strings.text('emailLabel'),
                                prefixIcon: const Icon(Icons.email_outlined),
                              ),
                              validator: AuthValidators.validateEmail,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _mobileController,
                              keyboardType: TextInputType.phone,
                              decoration: InputDecoration(
                                labelText: strings.text('mobileLabel'),
                                prefixIcon: const Icon(Icons.phone_android_rounded),
                              ),
                              validator: AuthValidators.validateMobile,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: true,
                              decoration: InputDecoration(
                                labelText: strings.text('passwordLabel'),
                                prefixIcon: const Icon(Icons.lock_outline_rounded),
                              ),
                              validator: AuthValidators.validatePassword,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _confirmController,
                              obscureText: true,
                              decoration: InputDecoration(
                                labelText: strings.text('confirmPasswordLabel'),
                                prefixIcon: const Icon(Icons.verified_user_outlined),
                              ),
                              validator: (val) => AuthValidators.validateConfirmPassword(
                                val,
                                _passwordController.text,
                              ),
                            ),
                            const SizedBox(height: 18),
                            _GradientSubmitButton(
                              icon: Icons.how_to_reg_rounded,
                              label: strings.text('registerBtn'),
                              onPressed: _register,
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: Text(strings.text('haveAccount')),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ForgotPasswordScreen extends StatefulWidget {
  final AppStrings strings;

  const ForgotPasswordScreen({super.key, required this.strings});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _sendReset() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;
    return Scaffold(
      appBar: AppBar(title: Text(strings.text('forgotTitle'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                children: [
                  _AuthHeaderBanner(
                    icon: Icons.mark_email_read_rounded,
                    title: strings.text('forgotTitle'),
                    subtitle: strings.text('forgotSubtitle'),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Form(
                        key: _formKey,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                labelText: strings.text('emailLabel'),
                                prefixIcon: const Icon(Icons.email_outlined),
                              ),
                              validator: AuthValidators.validateEmail,
                            ),
                            const SizedBox(height: 16),
                            _GradientSubmitButton(
                              icon: Icons.send_rounded,
                              label: strings.text('sendReset'),
                              onPressed: _sendReset,
                            ),
                            if (_sent) ...[
                              const SizedBox(height: 14),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppPalette.mintTint,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppPalette.civicGreen),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      color: AppPalette.civicGreen,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '${strings.text('resetSent')} ${_emailController.text.trim()}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: AppPalette.deepBlue,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: Text(strings.text('backToLogin')),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GuestLoginScreen extends StatefulWidget {
  final SaveviaStore store;
  final AppStrings strings;

  const GuestLoginScreen({
    super.key,
    required this.store,
    required this.strings,
  });

  @override
  State<GuestLoginScreen> createState() => _GuestLoginScreenState();
}

class _GuestLoginScreenState extends State<GuestLoginScreen> {
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _enterAsGuest() {
    widget.store.continueAsGuest(displayName: _nameController.text);
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;
    return Scaffold(
      appBar: AppBar(title: Text(strings.text('guestTitle'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                children: [
                  _AuthHeaderBanner(
                    icon: Icons.person_pin_circle_rounded,
                    title: strings.text('guestTitle'),
                    subtitle: strings.text('guestSubtitle'),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _GuestPerk(text: 'Browse all government schemes offline'),
                          const _GuestPerk(text: 'Bookmark guides into stage folders'),
                          const _GuestPerk(text: 'Track document checklists & activity'),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Display Name (Optional)',
                              hintText: 'Citizen Guest',
                              prefixIcon: Icon(Icons.person_outline_rounded),
                            ),
                          ),
                          const SizedBox(height: 16),
                          _GradientSubmitButton(
                            icon: Icons.explore_rounded,
                            label: strings.text('guestEnter'),
                            onPressed: _enterAsGuest,
                          ),
                          const SizedBox(height: 8),
                          Center(
                            child: TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: Text(strings.text('backToLogin')),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GuestPerk extends StatelessWidget {
  final String text;

  const _GuestPerk({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            size: 18,
            color: AppPalette.civicGreen,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
