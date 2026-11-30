import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/locale_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/atelier_card.dart';
import '../../../../core/ui/brand.dart';
import '../bloc/auth_bloc.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _cityController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleCubit>().state;

    return BlocProvider(
      create: (_) => getIt<AuthBloc>(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SoftBackdrop(
          child: BlocConsumer<AuthBloc, AuthState>(
            listener: (context, state) {
              if (state is AuthAuthenticated) {
                context.go('/wardrobe');
              } else if (state is AuthError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.message)),
                );
              }
            },
            builder: (context, state) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 940;
                  final form = _RegisterForm(
                    locale: locale,
                    formKey: _formKey,
                    emailController: _emailController,
                    passwordController: _passwordController,
                    firstNameController: _firstNameController,
                    lastNameController: _lastNameController,
                    cityController: _cityController,
                    obscurePassword: _obscurePassword,
                    onTogglePassword: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    loading: state is AuthLoading,
                    compact: !wide,
                  );

                  if (!wide) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(22, 24, 22, 42),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: constraints.maxHeight - 66),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                const BrandLogo(markSize: 42),
                                const Spacer(),
                                IconButton(
                                  onPressed: () => context.go('/login'),
                                  icon: const Icon(Icons.arrow_back_rounded),
                                ),
                              ],
                            ),
                            const SizedBox(height: 26),
                            form,
                          ],
                        ),
                      ),
                    );
                  }

                  return Row(
                    children: [
                      Expanded(flex: 9, child: _RegisterBrandPanel(locale: locale)),
                      Expanded(
                        flex: 11,
                        child: Center(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(horizontal: 54, vertical: 30),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 520),
                              child: form,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _RegisterBrandPanel extends StatelessWidget {
  final String locale;

  const _RegisterBrandPanel({required this.locale});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 0, 18),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(36),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [palette.sage, Color.lerp(palette.sage, Colors.black, 0.28)!],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                bottom: -100,
                right: -80,
                child: Container(
                  width: 320,
                  height: 320,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.09),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(46),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const BrandLogo(inverted: true, markSize: 50),
                    const Spacer(),
                    Text(
                      'Start your\nstyle file.',
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(
                            color: Colors.white,
                            fontSize: 64,
                            height: 0.98,
                          ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'One closet, endless combinations. Add your pieces once and let the atelier do the mixing.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Colors.white.withValues(alpha: 0.8),
                            height: 1.6,
                          ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        const Text('🧵', style: TextStyle(fontSize: 26)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            AppStrings.get('registerPanelNote', locale),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.72),
                                ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RegisterForm extends StatelessWidget {
  final String locale;
  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController firstNameController;
  final TextEditingController lastNameController;
  final TextEditingController cityController;
  final bool obscurePassword;
  final VoidCallback onTogglePassword;
  final bool loading;
  final bool compact;

  const _RegisterForm({
    required this.locale,
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.firstNameController,
    required this.lastNameController,
    required this.cityController,
    required this.obscurePassword,
    required this.onTogglePassword,
    required this.loading,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return StaggeredFadeIn(
      child: AtelierCard(
        padding: EdgeInsets.all(compact ? 24 : 34),
        radius: 30,
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: palette.sage.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'NEW HERE',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: palette.sage,
                            letterSpacing: 1.6,
                          ),
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => context.go('/login'),
                    child: Text(AppStrings.get('haveAccountLogin', locale)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Create your\nstyle file.',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontSize: compact ? 36 : 44,
                      height: 1,
                    ),
              ),
              const SizedBox(height: 10),
              Text(
                AppStrings.get('registerSubtitle', locale),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: palette.muted,
                      height: 1.5,
                    ),
              ),
              const SizedBox(height: 26),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: firstNameController,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: AppStrings.get('firstName', locale),
                        prefixIcon: const Icon(Icons.person_outline_rounded),
                      ),
                      validator: (v) =>
                          (v?.trim().isNotEmpty == true) ? null : AppStrings.get('required', locale),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: lastNameController,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: AppStrings.get('lastName', locale),
                        prefixIcon: const Icon(Icons.badge_outlined),
                      ),
                      validator: (v) =>
                          (v?.trim().isNotEmpty == true) ? null : AppStrings.get('required', locale),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: emailController,
                autocorrect: false,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: AppStrings.get('email', locale),
                  prefixIcon: const Icon(Icons.alternate_email_rounded),
                ),
                validator: (v) =>
                    v?.trim().contains('@') == true ? null : AppStrings.get('invalidEmail', locale),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: passwordController,
                obscureText: obscurePassword,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: AppStrings.get('password', locale),
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                    ),
                    onPressed: onTogglePassword,
                  ),
                ),
                validator: (v) {
                  if ((v?.length ?? 0) < 8) return AppStrings.get('minChars', locale);
                  if (!RegExp(r'[A-Z]').hasMatch(v!)) return AppStrings.get('needUppercase', locale);
                  if (!RegExp(r'[a-z]').hasMatch(v)) return AppStrings.get('needLowercase', locale);
                  if (!RegExp(r'[0-9]').hasMatch(v)) return AppStrings.get('needDigit', locale);
                  return null;
                },
              ),
              const SizedBox(height: 10),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: passwordController,
                builder: (context, value, _) {
                  final text = value.text;
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _PasswordHint(
                        label: AppStrings.get('needUppercase', locale),
                        ok: RegExp(r'[A-Z]').hasMatch(text),
                      ),
                      _PasswordHint(
                        label: AppStrings.get('needLowercase', locale),
                        ok: RegExp(r'[a-z]').hasMatch(text),
                      ),
                      _PasswordHint(
                        label: AppStrings.get('needDigit', locale),
                        ok: RegExp(r'[0-9]').hasMatch(text),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: cityController,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: AppStrings.get('cityOptional', locale),
                  prefixIcon: const Icon(Icons.location_city_outlined),
                ),
              ),
              const SizedBox(height: 24),
              BrandButton(
                label: loading
                    ? AppStrings.get('creatingAccount', locale)
                    : AppStrings.get('createAccount', locale),
                icon: Icons.auto_awesome_rounded,
                loading: loading,
                onPressed: loading
                    ? null
                    : () {
                        if (formKey.currentState!.validate()) {
                          context.read<AuthBloc>().add(
                                AuthRegisterRequested(
                                  email: emailController.text.trim(),
                                  password: passwordController.text,
                                  firstName: firstNameController.text.trim(),
                                  lastName: lastNameController.text.trim(),
                                  city: cityController.text.trim().isEmpty
                                      ? null
                                      : cityController.text.trim(),
                                ),
                              );
                        }
                      },
              ),
              const SizedBox(height: 12),
              Text(
                AppStrings.get('termsNote', locale),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PasswordHint extends StatelessWidget {
  final String label;
  final bool ok;

  const _PasswordHint({required this.label, required this.ok});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: ok ? palette.sage.withValues(alpha: 0.16) : palette.surfaceAlt,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: ok ? palette.sage : palette.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            ok ? Icons.check_circle_rounded : Icons.circle_outlined,
            size: 12,
            color: ok ? palette.sage : palette.muted,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: ok ? palette.sage : palette.muted,
                  letterSpacing: 0.2,
                ),
          ),
        ],
      ),
    );
  }
}
