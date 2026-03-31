import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../widgets/auth_background.dart';
import '../widgets/app_ui.dart';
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
                    begin: const Offset(0.08, 0),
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
            body: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GameHudBar(
                    title: 'Login Quest',
                    subtitle: 'Co-op: email + OTP',
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _MiniStat(
                          icon: Icons.favorite,
                          color: colorScheme.tertiary,
                          label: 'HP',
                          value: '100',
                        ),
                        const SizedBox(width: 10),
                        _MiniStat(
                          icon: Icons.monetization_on_rounded,
                          color: colorScheme.primary,
                          label: 'XP',
                          value: '01',
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: AuthBackground(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final wide = constraints.maxWidth >= 760;
                          return SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: constraints.maxHeight - 40,
                              ),
                              child: wide
                                  ? _WideQuestLayout(
                                      theme: theme,
                                      colorScheme: colorScheme,
                                      size: size,
                                      onContinue: () =>
                                          _openLogin(context),
                                    )
                                  : _NarrowQuestLayout(
                                      theme: theme,
                                      colorScheme: colorScheme,
                                      size: size,
                                      onContinue: () =>
                                          _openLogin(context),
                                    ),
                            ),
                          );
                        },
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

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: cs.primary.withValues(alpha: 0.45), width: 2),
        borderRadius: BorderRadius.circular(4),
        color: cs.surface.withValues(alpha: 0.55),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 0,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            '$label ',
            style: GoogleFonts.exo2(fontSize: 10, color: cs.onSurfaceVariant),
          ),
          Text(
            value,
            style: GoogleFonts.orbitron(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: cs.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _NarrowQuestLayout extends StatelessWidget {
  const _NarrowQuestLayout({
    required this.theme,
    required this.colorScheme,
    required this.size,
    required this.onContinue,
  });

  final ThemeData theme;
  final ColorScheme colorScheme;
  final Size size;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Welcome',
          textAlign: TextAlign.center,
          style: GoogleFonts.orbitron(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: colorScheme.primary,
            shadows: [
              Shadow(
                color: colorScheme.secondary.withValues(alpha: 0.9),
                offset: const Offset(3, 3),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'PLAYER 1 — READY?',
          textAlign: TextAlign.center,
          style: GoogleFonts.orbitron(
            fontSize: 12,
            letterSpacing: 2,
            color: colorScheme.secondary,
          ),
        ),
        SizedBox(height: size.height < 640 ? 20 : 32),
        Center(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: colorScheme.tertiary, width: 3),
              color: colorScheme.surfaceContainerHighest.withValues(
                alpha: 0.45,
              ),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.tertiary.withValues(alpha: 0.2),
                  blurRadius: 0,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(
              Icons.sports_esports_rounded,
              size: 72,
              color: colorScheme.primary,
            ),
          ),
        ),
        const SizedBox(height: 24),
        AppCard(
          headerTitle: 'Quest briefing',
          headerIcon: Icons.menu_book_rounded,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSectionLabel(
                'Objective',
                icon: Icons.flag_rounded,
                color: colorScheme.secondary,
              ),
              const SizedBox(height: 12),
              Text(
                'Clear the sign-in stage. We send a one-time code to your email — like a boss key.',
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.45),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _PowerUpRow(colorScheme: colorScheme),
        SizedBox(height: size.height < 640 ? 20 : 32),
        GameActionButton(
          label: 'Continue to sign in',
          icon: Icons.arrow_forward_rounded,
          onPressed: onContinue,
        ),
        const SizedBox(height: 12),
        Text(
          'Press Enter — insert coin not required',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _WideQuestLayout extends StatelessWidget {
  const _WideQuestLayout({
    required this.theme,
    required this.colorScheme,
    required this.size,
    required this.onContinue,
  });

  final ThemeData theme;
  final ColorScheme colorScheme;
  final Size size;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Welcome',
                style: GoogleFonts.orbitron(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  color: colorScheme.primary,
                  shadows: [
                    Shadow(
                      color: colorScheme.secondary.withValues(alpha: 0.85),
                      offset: const Offset(4, 4),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'PLAYER 1 — READY?',
                style: GoogleFonts.orbitron(
                  fontSize: 13,
                  letterSpacing: 3,
                  color: colorScheme.secondary,
                ),
              ),
              SizedBox(height: size.height < 560 ? 16 : 24),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: colorScheme.tertiary,
                      width: 3,
                    ),
                    color: colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.4,
                    ),
                  ),
                  child: Icon(
                    Icons.sports_esports_rounded,
                    size: 88,
                    color: colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 28),
        Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                headerTitle: 'Quest briefing',
                headerIcon: Icons.menu_book_rounded,
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppSectionLabel(
                      'Objective',
                      icon: Icons.flag_rounded,
                      color: colorScheme.secondary,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Clear the sign-in stage. We send a one-time code to your email — like a boss key.',
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.45),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              _PowerUpRow(colorScheme: colorScheme),
              const SizedBox(height: 22),
              GameActionButton(
                label: 'Continue to sign in',
                icon: Icons.arrow_forward_rounded,
                onPressed: onContinue,
              ),
              const SizedBox(height: 10),
              Text(
                'Press Enter to continue',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PowerUpRow extends StatelessWidget {
  const _PowerUpRow({required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    Widget tile(IconData i, String a, String b) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: colorScheme.secondary.withValues(alpha: 0.35),
              width: 2,
            ),
            color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
            boxShadow: [
              BoxShadow(
                color: colorScheme.primary.withValues(alpha: 0.08),
                blurRadius: 0,
                offset: const Offset(3, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              Icon(i, size: 26, color: colorScheme.secondary),
              const SizedBox(height: 6),
              Text(
                a,
                textAlign: TextAlign.center,
                style: GoogleFonts.orbitron(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                b,
                textAlign: TextAlign.center,
                style: GoogleFonts.exo2(
                  fontSize: 10,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        tile(Icons.lock_rounded, 'SHIELD', 'TLS'),
        const SizedBox(width: 10),
        tile(Icons.mail_rounded, 'CODE', 'OTP'),
        const SizedBox(width: 10),
        tile(Icons.smartphone_rounded, 'DEVICE', 'OK'),
      ],
    );
  }
}
