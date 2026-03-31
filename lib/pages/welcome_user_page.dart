import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../widgets/auth_background.dart';
import '../widgets/app_ui.dart';
import 'welcome_page.dart';

/// Shown after successful OTP verification.
class WelcomeUserPage extends StatelessWidget {
  const WelcomeUserPage({super.key, required this.email});

  final String email;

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
              title: 'Quest complete',
              subtitle: 'Achievement unlocked',
              trailing: Icon(
                Icons.emoji_events_rounded,
                color: colorScheme.primary,
                size: 28,
              ),
            ),
            Expanded(
              child: AuthBackground(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppBadge(
                            label: 'Signed in',
                            leading: Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: colorScheme.tertiary,
                                boxShadow: [
                                  BoxShadow(
                                    color: colorScheme.tertiary.withValues(
                                      alpha: 0.85,
                                    ),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: colorScheme.primary,
                                width: 3,
                              ),
                              color: colorScheme.surfaceContainerHighest
                                  .withValues(alpha: 0.5),
                              boxShadow: [
                                BoxShadow(
                                  color: colorScheme.primary.withValues(
                                    alpha: 0.35,
                                  ),
                                  blurRadius: 0,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.military_tech_rounded,
                              size: 72,
                              color: colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 20),
                          AppSectionLabel(
                            'Victory',
                            icon: Icons.star_rate_rounded,
                            color: colorScheme.secondary,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'ACCESS GRANTED',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.orbitron(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 18),
                          AppCard(
                            headerTitle: 'Player ID',
                            headerIcon: Icons.badge_rounded,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.person_outline_rounded,
                                  color: colorScheme.secondary,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    email,
                                    style: GoogleFonts.exo2(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.verified_user_outlined,
                                  size: 22,
                                  color: colorScheme.tertiary,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'OTP verified. Token bound to this session. Log out returns you to the title screen.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 28),
                          GameActionButton(
                            label: 'Terminate session',
                            icon: Icons.logout_rounded,
                            onPressed: () {
                              Navigator.of(context).pushAndRemoveUntil(
                                PageRouteBuilder<void>(
                                  pageBuilder: (c, a, s) =>
                                      const WelcomePage(),
                                  transitionsBuilder: (c, anim, s, child) {
                                    return FadeTransition(
                                      opacity: anim,
                                      child: child,
                                    );
                                  },
                                ),
                                (route) => false,
                              );
                            },
                          ),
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
