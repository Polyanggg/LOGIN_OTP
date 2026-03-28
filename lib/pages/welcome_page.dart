import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/auth_background.dart';
import '../widgets/tech_ui.dart';
import 'login_page.dart';

class _WelcomeContinueIntent extends Intent {
  const _WelcomeContinueIntent();
}

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  static void _openLogin(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        pageBuilder: (context, animation, secondary) {
          return const LoginPage();
        },
        transitionsBuilder: (context, animation, secondary, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position:
                  Tween<Offset>(
                    begin: const Offset(0.04, 0.02),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    ),
                  ),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final size = MediaQuery.sizeOf(context);

    return Shortcuts(
      shortcuts: {
        const SingleActivator(LogicalKeyboardKey.enter):
            const _WelcomeContinueIntent(),
        const SingleActivator(LogicalKeyboardKey.numpadEnter):
            const _WelcomeContinueIntent(),
      },
      child: Actions(
        actions: {
          _WelcomeContinueIntent: CallbackAction<_WelcomeContinueIntent>(
            onInvoke: (_) {
              _openLogin(context);
              return null;
            },
          ),
        },
        child: Focus(
          autofocus: true,
          child: Scaffold(
            body: AuthBackground(
              child: SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 28,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  SizedBox(height: size.height < 640 ? 16 : 24),
                                  Row(
                                    children: [
                                      TechBadge(
                                        label: 'TLS · OTP',
                                        leading: Icon(
                                          Icons.shield_outlined,
                                          size: 16,
                                          color: colorScheme.primary,
                                        ),
                                      ),
                                      const Spacer(),
                                      TechSectionLabel(
                                        'Gateway',
                                        icon: Icons.hub_outlined,
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: size.height < 640 ? 20 : 36),
                                  Center(
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        Container(
                                          width: 132,
                                          height: 132,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color: colorScheme.primary
                                                    .withValues(alpha: 0.35),
                                                blurRadius: 40,
                                                spreadRadius: 2,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.all(24),
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: colorScheme.primary
                                                  .withValues(alpha: 0.45),
                                              width: 1.2,
                                            ),
                                            gradient: LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                colorScheme
                                                    .surfaceContainerHighest,
                                                colorScheme.surface.withValues(
                                                  alpha: 0.4,
                                                ),
                                              ],
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.memory_rounded,
                                            size: 56,
                                            color: colorScheme.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 28),
                                  Text(
                                    'Secure access',
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      letterSpacing: 3,
                                      fontWeight: FontWeight.w600,
                                      color: colorScheme.primary.withValues(
                                        alpha: 0.9,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Welcome',
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.headlineMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.8,
                                          height: 1.1,
                                        ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Identity verified by email OTP. Continue to authenticate your session.',
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                      height: 1.5,
                                    ),
                                  ),
                                  const SizedBox(height: 28),
                                  _FeatureRow(colorScheme: colorScheme),
                                  SizedBox(height: size.height < 640 ? 16 : 40),
                                  FilledButton.icon(
                                    onPressed: () => _openLogin(context),
                                    icon: const Icon(
                                      Icons.login_rounded,
                                      size: 22,
                                    ),
                                    label: const Text('Continue to sign in'),
                                    style: FilledButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 16,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Enter ↵  ·  Zero-trust friendly flow',
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colorScheme.outline,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium;

    Widget chip(IconData icon, String title, String sub) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: colorScheme.primary.withValues(alpha: 0.2),
            ),
            color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
          ),
          child: Column(
            children: [
              Icon(icon, size: 22, color: colorScheme.primary),
              const SizedBox(height: 6),
              Text(
                title,
                textAlign: TextAlign.center,
                style: style?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                sub,
                textAlign: TextAlign.center,
                style: style?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        chip(Icons.enhanced_encryption_outlined, 'AES', 'In transit'),
        const SizedBox(width: 10),
        chip(Icons.pin_outlined, 'OTP', 'Email'),
        const SizedBox(width: 10),
        chip(Icons.devices_other_outlined, 'DEVICE', 'Trusted'),
      ],
    );
  }
}
