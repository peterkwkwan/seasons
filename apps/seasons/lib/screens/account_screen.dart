import 'package:flutter/material.dart';

import '../theme/seasons_colors.dart';
import '../theme/seasons_theme.dart';
import '../widgets/seasons_widgets.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({
    super.key,
    required this.name,
    required this.email,
    required this.clinicName,
    required this.onReport,
    required this.onSignOut,
  });

  final String name;
  final String email;
  final String clinicName;
  final VoidCallback onReport;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      children: [
        const ScreenHeading(
          eyebrow: 'SETTINGS & SHARING',
          title: 'Account',
          subtitle: 'Manage your journal and what you share.',
        ),
        const SizedBox(height: 18),
        _Card(
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: SeasonsColors.lilac,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.person_outline, color: SeasonsColors.plum),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: SeasonsColors.plum,
                      ),
                    ),
                    Text(email, style: SeasonsType.body),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('CLINIC', style: SeasonsType.eyebrow),
              const SizedBox(height: 4),
              Text(
                clinicName,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: SeasonsColors.plum,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        DecoratedBox(
          decoration: BoxDecoration(
            color: SeasonsColors.plum,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Expanded(
                      child: Text(
                        'FOR YOUR NEXT VISIT',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w700,
                          fontSize: 10,
                          letterSpacing: 1.6,
                          color: SeasonsColors.lime,
                        ),
                      ),
                    ),
                    Icon(Icons.description_outlined, color: SeasonsColors.creamButton),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Clinician report',
                  style: TextStyle(
                    fontFamily: 'DM Serif Display',
                    fontSize: 27,
                    height: 35 / 27,
                    color: SeasonsColors.creamButton,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Bring a PDF of your symptoms and notes to your next appointment.',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    height: 20 / 14,
                    color: SeasonsColors.onPlum,
                  ),
                ),
                const SizedBox(height: 12),
                PrimaryButton(
                  label: 'Create a report',
                  icon: Icons.arrow_forward,
                  light: true,
                  onPressed: onReport,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            key: const Key('sign-out'),
            onPressed: onSignOut,
            child: const Text(
              'Sign out',
              style: TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: SeasonsColors.plum,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: SeasonsColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SeasonsColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: child,
      ),
    );
  }
}
