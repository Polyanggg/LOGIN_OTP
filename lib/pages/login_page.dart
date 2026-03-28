import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../widgets/auth_background.dart';
import '../widgets/tech_ui.dart';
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
          tooltip: 'Back',
        ),
      ),
      body: AuthBackground(
        bottomHeavy: true,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 4),
                    TechSectionLabel(
                      'Session login',
                      icon: Icons.terminal_rounded,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Authenticate',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isOtpSent
                          ? 'Enter the one-time token from your inbox.'
                          : 'Provide credentials. We will issue an OTP to your email.',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 22),
                    _StepHeader(isOtp: _isOtpSent, colorScheme: colorScheme),
                    const SizedBox(height: 18),
                    TechGlassPanel(
                      child: Form(
                        key: _formKey,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 280),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          transitionBuilder: (child, animation) {
                            return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, 0.04),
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
                                )
                              : _CredentialFields(
                                  key: const ValueKey('cred'),
                                  emailFocus: _emailFocus,
                                  passwordFocus: _passwordFocus,
                                  emailController: _emailController,
                                  passwordController: _passwordController,
                                  obscurePassword: _obscurePassword,
                                  onTogglePassword: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  onSubmitFromPassword: _login,
                                ),
                        ),
                      ),
                    ),
                    if (_message.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _MessageBanner(text: _message, isError: _messageIsError),
                    ],
                    const SizedBox(height: 22),
                    FilledButton(
                      onPressed: _loading
                          ? null
                          : (_isOtpSent ? _verifyOtp : _login),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: _loading
                          ? SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: colorScheme.onPrimary,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _isOtpSent
                                      ? Icons.verified_outlined
                                      : Icons.mark_email_read_outlined,
                                  size: 22,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  _isOtpSent
                                      ? 'Verify and continue'
                                      : 'Send code to email',
                                ),
                              ],
                            ),
                    ),
                    if (_isOtpSent) ...[
                      const SizedBox(height: 12),
                      TextButton.icon(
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
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Change email or password'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StepHeader extends StatelessWidget {
  const _StepHeader({required this.isOtp, required this.colorScheme});

  final bool isOtp;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget step(int n, String label, bool active, bool done) {
      return Expanded(
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active
                    ? colorScheme.primary
                    : done
                    ? colorScheme.primaryContainer
                    : colorScheme.surfaceContainerHighest,
                border: Border.all(
                  color: active || done
                      ? colorScheme.primary.withValues(alpha: 0.35)
                      : colorScheme.outlineVariant,
                ),
              ),
              child: done && !active
                  ? Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: colorScheme.primary,
                    )
                  : Text(
                      '$n',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: active
                            ? colorScheme.onPrimary
                            : colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active
                      ? colorScheme.onSurface
                      : colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Row(
      children: [
        step(1, 'Credentials', !isOtp, isOtp),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Icon(
            Icons.arrow_forward_ios_rounded,
            color: colorScheme.primary.withValues(alpha: 0.45),
            size: 14,
          ),
        ),
        step(2, 'OTP verify', isOtp, false),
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
  });

  final FocusNode emailFocus;
  final FocusNode passwordFocus;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final VoidCallback onTogglePassword;
  final VoidCallback onSubmitFromPassword;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: emailController,
          focusNode: emailFocus,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
          decoration: const InputDecoration(
            labelText: 'Email',
            hintText: 'you@example.com',
            prefixIcon: Icon(Icons.alternate_email_rounded),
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
        const SizedBox(height: 18),
        TextFormField(
          controller: passwordController,
          focusNode: passwordFocus,
          obscureText: obscurePassword,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.password],
          decoration: InputDecoration(
            labelText: 'Password',
            prefixIcon: const Icon(Icons.lock_outline_rounded),
            suffixIcon: IconButton(
              tooltip: obscurePassword ? 'Show password' : 'Hide password',
              onPressed: onTogglePassword,
              icon: Icon(
                obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
          onFieldSubmitted: (_) => onSubmitFromPassword(),
          validator: (v) {
            if (v == null || v.isEmpty) return 'Enter your password';
            return null;
          },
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
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool loading;
  final VoidCallback onVerify;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          maxLength: 8,
          enabled: !loading,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            letterSpacing: 4,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
          decoration: InputDecoration(
            labelText: 'One-time code',
            hintText: '000000',
            counterText: '',
            prefixIcon: Icon(Icons.pin_rounded, color: colorScheme.primary),
          ),
          onFieldSubmitted: (_) => onVerify(),
        ),
        const SizedBox(height: 8),
        Text(
          'Tip: paste the code from your inbox if your mail app copied it.',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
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

    final bg = isError
        ? colorScheme.errorContainer.withValues(alpha: 0.55)
        : colorScheme.primaryContainer.withValues(alpha: 0.45);
    final fg = isError
        ? colorScheme.onErrorContainer
        : colorScheme.onPrimaryContainer;
    final icon = isError
        ? Icons.error_outline_rounded
        : Icons.info_outline_rounded;

    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: (isError ? colorScheme.error : colorScheme.primary).withValues(
            alpha: 0.22,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: fg),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: fg, height: 1.35),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
