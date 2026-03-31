import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

import '../widgets/auth_background.dart';
import '../widgets/app_ui.dart';
import 'welcome_user_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _otpController = TextEditingController();

  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _otpFocus = FocusNode();

  bool _isOtpSent = false;
  bool _loading = false;
  bool _obscurePassword = true;
  String _message = '';
  bool _messageIsError = false;

  // Replace with your local IP if testing on a real device
  final String baseUrl = 'http://127.0.0.1:8000';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _emailFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _otpFocus.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _focusOtpNextFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _otpFocus.requestFocus();
    });
  }

  void _focusEmailNextFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _emailFocus.requestFocus();
    });
  }

  void _setMessage(String text, {bool error = false}) {
    setState(() {
      _message = text;
      _messageIsError = error;
    });
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _message = '';
    });
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': _emailController.text.trim(),
          'password': _passwordController.text,
        }),
      );

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200) {
        setState(() {
          _isOtpSent = true;
          _message =
              data['message']?.toString() ?? 'Check your email for the code.';
          _messageIsError = false;
        });
        _focusOtpNextFrame();
      } else {
        _setMessage(data['detail']?.toString() ?? 'Login failed', error: true);
      }
    } catch (e) {
      _setMessage(
        'Could not reach the server. Check your connection and API URL.',
        error: true,
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _verifyOtp() async {
    if (_otpController.text.trim().length < 4) {
      _setMessage('Enter the code from your email.', error: true);
      return;
    }
    setState(() {
      _loading = true;
      _message = '';
    });
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/verify-otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': _emailController.text.trim(),
          'otp_code': _otpController.text.trim(),
        }),
      );

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200) {
        if (!mounted) return;
        await Navigator.of(context).pushReplacement(
          PageRouteBuilder<void>(
            pageBuilder: (context, a, s) =>
                WelcomeUserPage(email: _emailController.text.trim()),
            transitionsBuilder: (context, animation, secondary, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      } else {
        _setMessage(data['detail']?.toString() ?? 'Invalid OTP', error: true);
      }
    } catch (e) {
      _setMessage(
        'Could not verify. Check your connection and try again.',
        error: true,
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  InputDecoration _vaultDecoration(
    BuildContext context, {
    required String labelText,
    String? hintText,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    final cs = Theme.of(context).colorScheme;
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: BorderSide.none,
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: BorderSide(color: cs.error, width: 2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: BorderSide(color: cs.error, width: 2),
      ),
      filled: true,
      fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.96),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GameHudBar(
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                color: colorScheme.onSurface,
                onPressed: () => Navigator.of(context).maybePop(),
                tooltip: 'Back',
              ),
              title: 'Stage: Sign In',
              subtitle: _isOtpSent
                  ? 'Phase 2 — OTP code'
                  : 'Phase 1 — Credentials',
            ),
            Expanded(
              child: AuthBackground(
                bottomHeavy: true,
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: colorScheme.primary.withValues(
                                    alpha: 0.45,
                                  ),
                                  width: 2,
                                ),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Icon(
                                    Icons.security_rounded,
                                    color: colorScheme.primary,
                                    size: 32,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        AppSectionLabel(
                                          'Vault',
                                          icon: Icons.key_rounded,
                                          color: colorScheme.primary,
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'AUTHENTICATE',
                                          style: GoogleFonts.orbitron(
                                            fontSize: 24,
                                            fontWeight: FontWeight.w900,
                                            color: colorScheme.primary,
                                            height: 1.1,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            _isOtpSent
                                ? 'Enter the one-time token from your inbox.'
                                : 'Provide credentials. We will issue an OTP to your email.',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _isOtpSent
                                ? 'Tip: check spam folder if nothing arrives in ~1 min.'
                                : 'Tip: use the account your server recognizes.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant.withValues(
                                alpha: 0.85,
                              ),
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _ArcadeStageBar(
                            phaseOtp: _isOtpSent,
                            colorScheme: colorScheme,
                          ),
                          const SizedBox(height: 18),
                          AppCard(
                            headerTitle: _isOtpSent
                                ? 'Security code'
                                : 'Player credentials',
                            headerIcon: _isOtpSent
                                ? Icons.pin_rounded
                                : Icons.badge_rounded,
                            padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
                            child: Form(
                              key: _formKey,
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 320),
                                switchInCurve: Curves.easeOutCubic,
                                switchOutCurve: Curves.easeInCubic,
                                transitionBuilder: (child, animation) {
                                  return FadeTransition(
                                    opacity: animation,
                                    child: SlideTransition(
                                      position: Tween<Offset>(
                                        begin: const Offset(0, 0.05),
                                        end: Offset.zero,
                                      ).animate(animation),
                                      child: child,
                                    ),
                                  );
                                },
                                child: _isOtpSent
                                    ? _OtpFields(
                                        key: const ValueKey('otp'),
                                        controller: _otpController,
                                        focusNode: _otpFocus,
                                        loading: _loading,
                                        onVerify: _verifyOtp,
                                        vaultDecoration: _vaultDecoration,
                                      )
                                    : _CredentialFields(
                                        key: const ValueKey('cred'),
                                        emailFocus: _emailFocus,
                                        passwordFocus: _passwordFocus,
                                        emailController: _emailController,
                                        passwordController: _passwordController,
                                        obscurePassword: _obscurePassword,
                                        onTogglePassword: () => setState(
                                          () => _obscurePassword =
                                              !_obscurePassword,
                                        ),
                                        onSubmitFromPassword: _login,
                                        vaultDecoration: _vaultDecoration,
                                      ),
                              ),
                            ),
                          ),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 280),
                            switchInCurve: Curves.easeOut,
                            switchOutCurve: Curves.easeIn,
                            child: _message.isEmpty
                                ? const SizedBox(height: 0)
                                : Padding(
                                    key: ValueKey(_message),
                                    padding: const EdgeInsets.only(top: 16),
                                    child: _MessageBanner(
                                      text: _message,
                                      isError: _messageIsError,
                                    ),
                                  ),
                          ),
                          const SizedBox(height: 22),
                          GameActionButton(
                            label: _isOtpSent
                                ? 'Verify and continue'
                                : 'Send code to email',
                            icon: _isOtpSent
                                ? Icons.verified_outlined
                                : Icons.mark_email_read_outlined,
                            loading: _loading,
                            onPressed: () {
                              if (_isOtpSent) {
                                _verifyOtp();
                              } else {
                                _login();
                              }
                            },
                          ),
                          if (_isOtpSent) ...[
                            const SizedBox(height: 12),
                            GameSecondaryButton(
                              icon: Icons.edit_outlined,
                              label: 'Change email or password',
                              onPressed: _loading
                                  ? null
                                  : () {
                                      setState(() {
                                        _isOtpSent = false;
                                        _otpController.clear();
                                        _message = '';
                                      });
                                      _focusEmailNextFrame();
                                    },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArcadeStageBar extends StatelessWidget {
  const _ArcadeStageBar({
    required this.phaseOtp,
    required this.colorScheme,
  });

  final bool phaseOtp;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StageSegment(
            label: '01  Credentials',
            active: !phaseOtp,
            complete: phaseOtp,
            colorScheme: colorScheme,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Icon(
            Icons.chevron_right_rounded,
            color: colorScheme.primary.withValues(alpha: 0.7),
            size: 28,
          ),
        ),
        Expanded(
          child: _StageSegment(
            label: '02  OTP',
            active: phaseOtp,
            complete: false,
            colorScheme: colorScheme,
          ),
        ),
      ],
    );
  }
}

class _StageSegment extends StatelessWidget {
  const _StageSegment({
    required this.label,
    required this.active,
    required this.complete,
    required this.colorScheme,
  });

  final String label;
  final bool active;
  final bool complete;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final fill = complete
        ? colorScheme.secondary
        : active
            ? colorScheme.primary
            : colorScheme.surfaceContainerHighest;
    final target = complete || active ? 1.0 : 0.18;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.orbitron(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: active || complete
                      ? colorScheme.onSurface
                      : colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            if (complete)
              Icon(
                Icons.check_circle_rounded,
                size: 16,
                color: colorScheme.secondary,
              ),
          ],
        ),
        const SizedBox(height: 8),
        TweenAnimationBuilder<double>(
          key: ValueKey('$active$complete$target'),
          tween: Tween<double>(begin: 0, end: target),
          duration: const Duration(milliseconds: 520),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: value.clamp(0.0, 1.0),
                minHeight: 12,
                backgroundColor: colorScheme.surfaceContainerHighest,
                color: fill,
              ),
            );
          },
        ),
      ],
    );
  }
}

class _CredentialFields extends StatelessWidget {
  const _CredentialFields({
    super.key,
    required this.emailFocus,
    required this.passwordFocus,
    required this.emailController,
    required this.passwordController,
    required this.obscurePassword,
    required this.onTogglePassword,
    required this.onSubmitFromPassword,
    required this.vaultDecoration,
  });

  final FocusNode emailFocus;
  final FocusNode passwordFocus;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final VoidCallback onTogglePassword;
  final VoidCallback onSubmitFromPassword;
  final InputDecoration Function(
    BuildContext, {
    required String labelText,
    String? hintText,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) vaultDecoration;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GameFieldFrame(
          focusNode: emailFocus,
          child: TextFormField(
            controller: emailController,
            focusNode: emailFocus,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            decoration: vaultDecoration(
              context,
              labelText: 'Email',
              hintText: 'you@example.com',
              prefixIcon: Icon(
                Icons.alternate_email_rounded,
                color: Theme.of(context).colorScheme.secondary,
              ),
            ),
            onFieldSubmitted: (_) {
              FocusScope.of(context).requestFocus(passwordFocus);
            },
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Enter your email';
              if (!v.contains('@')) return 'Enter a valid email';
              return null;
            },
          ),
        ),
        const SizedBox(height: 16),
        GameFieldFrame(
          focusNode: passwordFocus,
          child: TextFormField(
            controller: passwordController,
            focusNode: passwordFocus,
            obscureText: obscurePassword,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            decoration: vaultDecoration(
              context,
              labelText: 'Password',
              prefixIcon: Icon(
                Icons.lock_outline_rounded,
                color: Theme.of(context).colorScheme.secondary,
              ),
              suffixIcon: IconButton(
                tooltip: obscurePassword ? 'Show password' : 'Hide password',
                onPressed: onTogglePassword,
                icon: Icon(
                  obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            onFieldSubmitted: (_) => onSubmitFromPassword(),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Enter your password';
              return null;
            },
          ),
        ),
      ],
    );
  }
}

class _OtpFields extends StatelessWidget {
  const _OtpFields({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.loading,
    required this.onVerify,
    required this.vaultDecoration,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool loading;
  final VoidCallback onVerify;
  final InputDecoration Function(
    BuildContext, {
    required String labelText,
    String? hintText,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) vaultDecoration;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.stars_rounded, color: colorScheme.primary, size: 18),
            const SizedBox(width: 8),
            Text(
              'MAIL DROP',
              style: GoogleFonts.orbitron(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
                color: colorScheme.secondary,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(color: colorScheme.outline, width: 1.5),
                borderRadius: BorderRadius.circular(3),
              ),
              child: Text(
                'MAX 8 DIGITS',
                style: GoogleFonts.orbitron(
                  fontSize: 7,
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        GameFieldFrame(
          focusNode: focusNode,
          child: TextFormField(
            controller: controller,
            focusNode: focusNode,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            maxLength: 8,
            enabled: !loading,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: GoogleFonts.orbitron(
              fontSize: 26,
              letterSpacing: 8,
              fontWeight: FontWeight.w800,
              color: colorScheme.primary,
            ),
            textAlign: TextAlign.center,
            decoration: vaultDecoration(
              context,
              labelText: 'One-time code',
              hintText: '000000',
              prefixIcon: Icon(
                Icons.pin_rounded,
                color: colorScheme.secondary,
              ),
            ).copyWith(counterText: ''),
            onFieldSubmitted: (_) => onVerify(),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colorScheme.secondary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: colorScheme.secondary.withValues(alpha: 0.25),
              width: 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                size: 18,
                color: colorScheme.secondary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Paste the code from your inbox if your mail app copied it.',
                  style: GoogleFonts.exo2(
                    fontSize: 12,
                    height: 1.35,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MessageBanner extends StatelessWidget {
  const _MessageBanner({required this.text, required this.isError});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final border = isError ? colorScheme.error : colorScheme.secondary;
    final bg = isError
        ? colorScheme.errorContainer.withValues(alpha: 0.6)
        : colorScheme.primaryContainer.withValues(alpha: 0.42);
    final fg = isError
        ? colorScheme.onErrorContainer
        : colorScheme.onPrimaryContainer;
    final icon = isError
        ? Icons.warning_amber_rounded
        : Icons.check_circle_outline_rounded;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) {
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 8 * (1 - t)),
            child: child,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: border, width: 2),
          boxShadow: [
            BoxShadow(
              color: border.withValues(alpha: 0.15),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 22, color: fg),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: GoogleFonts.exo2(
                  color: fg,
                  height: 1.4,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
