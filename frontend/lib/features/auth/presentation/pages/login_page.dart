import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/errors/error_mapper.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/l10n/locale_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/atelier_card.dart';
import '../../../../core/ui/brand.dart';
import '../../domain/repositories/auth_repository.dart';
import '../bloc/auth_bloc.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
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
                  if (wide) {
                    return Row(
                      children: [
                        const Expanded(flex: 11, child: _BrandPanel()),
                        Expanded(
                          flex: 9,
                          child: _FormArea(
                            locale: locale,
                            formKey: _formKey,
                            emailController: _emailController,
                            passwordController: _passwordController,
                            obscurePassword: _obscurePassword,
                            onTogglePassword: () =>
                                setState(() => _obscurePassword = !_obscurePassword),
                            loading: state is AuthLoading,
                          ),
                        ),
                      ],
                    );
                  }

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
                              _LanguagePill(locale: locale),
                            ],
                          ),
                          const SizedBox(height: 34),
                          _FormCard(
                            locale: locale,
                            formKey: _formKey,
                            emailController: _emailController,
                            passwordController: _passwordController,
                            obscurePassword: _obscurePassword,
                            onTogglePassword: () =>
                                setState(() => _obscurePassword = !_obscurePassword),
                            loading: state is AuthLoading,
                            compact: true,
                          ),
                        ],
                      ),
                    ),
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

class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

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
              colors: palette.heroGradient,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: -110,
                right: -80,
                child: Container(
                  width: 340,
                  height: 340,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
              ),
              Positioned(
                bottom: -120,
                left: -90,
                child: Container(
                  width: 360,
                  height: 360,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: palette.butter.withValues(alpha: 0.16),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(46, 42, 46, 38),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const BrandLogo(inverted: true, markSize: 50),
                    const Spacer(),
                    Text(
                      'Wear your\nmood.',
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            color: Colors.white,
                            fontSize: 76,
                            height: 0.98,
                          ),
                    ),
                    const SizedBox(height: 22),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 430),
                      child: Text(
                        'A quiet little atelier for your wardrobe. Build looks from what you own, matched to the weather and the version of you that showed up today.',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: Colors.white.withValues(alpha: 0.78),
                              height: 1.6,
                            ),
                      ),
                    ),
                    const Spacer(),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: const [
                        _FeatureChip(emoji: '🪄', label: 'Smart pairings'),
                        _FeatureChip(emoji: '🌤️', label: 'Weather aware'),
                        _FeatureChip(emoji: '🧺', label: 'Your own closet'),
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

class _FeatureChip extends StatelessWidget {
  final String emoji;
  final String label;

  const _FeatureChip({required this.emoji, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 7),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 12,
                ),
          ),
        ],
      ),
    );
  }
}

class _FormArea extends StatelessWidget {
  final String locale;
  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final VoidCallback onTogglePassword;
  final bool loading;

  const _FormArea({
    required this.locale,
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.obscurePassword,
    required this.onTogglePassword,
    required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 54, vertical: 30),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: _LanguagePill(locale: locale),
              ),
              const SizedBox(height: 24),
              _FormCard(
                locale: locale,
                formKey: formKey,
                emailController: emailController,
                passwordController: passwordController,
                obscurePassword: obscurePassword,
                onTogglePassword: onTogglePassword,
                loading: loading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  final String locale;
  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final VoidCallback onTogglePassword;
  final bool loading;
  final bool compact;

  const _FormCard({
    required this.locale,
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.obscurePassword,
    required this.onTogglePassword,
    required this.loading,
    this.compact = false,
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
                      color: palette.accentSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'WELCOME BACK',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: palette.accent,
                            letterSpacing: 1.6,
                          ),
                    ),
                  ),
                  const Spacer(),
                  const Text('✨', style: TextStyle(fontSize: 24)),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'Good to see\nyou again.',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontSize: compact ? 36 : 44,
                      height: 1,
                    ),
              ),
              const SizedBox(height: 10),
              Text(
                AppStrings.get('loginSubtitle', locale),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: palette.muted,
                      height: 1.5,
                    ),
              ),
              const SizedBox(height: 28),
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
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(context),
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
                validator: (v) =>
                    (v?.isNotEmpty == true) ? null : AppStrings.get('required', locale),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => _showResetPasswordDialog(context, locale),
                  child: Text(AppStrings.get('forgotPassword', locale)),
                ),
              ),
              const SizedBox(height: 12),
              BrandButton(
                label: loading
                    ? AppStrings.get('signingIn', locale)
                    : AppStrings.get('login', locale),
                icon: Icons.arrow_forward_rounded,
                loading: loading,
                onPressed: loading ? null : () => _submit(context),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(child: Divider(color: palette.line)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'or',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: palette.muted,
                            letterSpacing: 1.4,
                          ),
                    ),
                  ),
                  Expanded(child: Divider(color: palette.line)),
                ],
              ),
              const SizedBox(height: 18),
              TextButton(
                onPressed: () => context.go('/register'),
                child: Text(AppStrings.get('noAccountRegister', locale)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit(BuildContext context) {
    if (formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(
            AuthLoginRequested(
              email: emailController.text.trim(),
              password: passwordController.text,
            ),
          );
    }
  }

  Future<void> _showResetPasswordDialog(BuildContext context, String locale) {
    return showDialog<void>(
      context: context,
      builder: (_) => _ResetPasswordDialog(locale: locale, initialEmail: emailController.text),
    );
  }
}

class _LanguagePill extends StatelessWidget {
  final String locale;

  const _LanguagePill({required this.locale});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.palette.surfaceAlt.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: context.palette.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final code in const ['ru', 'en'])
            GestureDetector(
              onTap: () => context.read<LocaleCubit>().setLocale(code),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                  color: locale == code ? context.palette.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  code.toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: locale == code
                            ? context.palette.ink
                            : context.palette.muted,
                        letterSpacing: 1,
                      ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ResetPasswordDialog extends StatefulWidget {
  final String locale;
  final String initialEmail;

  const _ResetPasswordDialog({required this.locale, required this.initialEmail});

  @override
  State<_ResetPasswordDialog> createState() => _ResetPasswordDialogState();
}

class _ResetPasswordDialogState extends State<_ResetPasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _email = TextEditingController(text: widget.initialEmail.trim());
  final _code = TextEditingController();
  final _password = TextEditingController();
  bool _sending = false;
  bool _saving = false;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final locale = widget.locale;

    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(26),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: palette.accentSoft,
                        shape: BoxShape.circle,
                      ),
                      child: const Text('🔑', style: TextStyle(fontSize: 20)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        AppStrings.get('resetPassword', locale),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  AppStrings.get('resetSubtitle', locale),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: palette.muted),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _email,
                  decoration: InputDecoration(
                    labelText: AppStrings.get('email', locale),
                    prefixIcon: const Icon(Icons.alternate_email_rounded),
                  ),
                  validator: (v) =>
                      v?.trim().contains('@') == true ? null : AppStrings.get('invalidEmail', locale),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _code,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: AppStrings.get('resetCode', locale),
                    prefixIcon: const Icon(Icons.pin_outlined),
                  ),
                  validator: (v) =>
                      (v?.trim().length ?? 0) == 6 ? null : AppStrings.get('codeMustBe6', locale),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _password,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: AppStrings.get('newPassword', locale),
                    prefixIcon: const Icon(Icons.lock_reset_rounded),
                  ),
                  validator: (v) {
                    if ((v?.length ?? 0) < 8) return AppStrings.get('minChars', locale);
                    if (!RegExp(r'[A-Z]').hasMatch(v!)) {
                      return AppStrings.get('needUppercase', locale);
                    }
                    if (!RegExp(r'[a-z]').hasMatch(v)) {
                      return AppStrings.get('needLowercase', locale);
                    }
                    if (!RegExp(r'[0-9]').hasMatch(v)) {
                      return AppStrings.get('needDigit', locale);
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: BrandButton(
                        label: _sending
                            ? AppStrings.get('sending', locale)
                            : AppStrings.get('sendCode', locale),
                        secondary: true,
                        small: true,
                        loading: _sending,
                        onPressed: _sending ? null : _requestCode,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: BrandButton(
                        label: AppStrings.get('save', locale),
                        small: true,
                        loading: _saving,
                        onPressed: _saving ? null : _confirm,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _requestCode() async {
    final email = _email.text.trim();
    if (!email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.get('invalidEmail', widget.locale))),
      );
      return;
    }

    setState(() => _sending = true);
    try {
      final code = await getIt<AuthRepository>().requestPasswordResetCode(email: email);
      final isDemoCode = code.length == 6 && int.tryParse(code) != null;
      if (!mounted) return;
      if (isDemoCode) _code.text = code;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isDemoCode
                ? (widget.locale == 'ru'
                    ? 'Код отправлен. Демо-код: $code'
                    : 'Reset code sent. Demo code: $code')
                : (widget.locale == 'ru'
                    ? 'Если такой аккаунт существует, код отправлен.'
                    : 'If the account exists, a reset code has been sent.'),
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(describeError(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _confirm() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await getIt<AuthRepository>().confirmPasswordReset(
        email: _email.text.trim(),
        code: _code.text.trim(),
        newPassword: _password.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.get('passwordResetSuccess', widget.locale))),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(describeError(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
