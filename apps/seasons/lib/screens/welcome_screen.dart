import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/seasons_colors.dart';
import '../widgets/seasons_widgets.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.busy,
    required this.error,
    required this.onGoogle,
  });

  final bool busy;
  final String? error;
  final VoidCallback onGoogle;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: SeasonsColors.plum,
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 18, 28, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SeasonsWordmark(onPlum: true),
                      const SizedBox(height: 36),
                          const Text(
                            'A MENOPAUSE JOURNAL',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
                              height: 14 / 10,
                              letterSpacing: 1.6,
                              color: SeasonsColors.lime,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Find your\nrhythm.',
                            style: TextStyle(
                              fontFamily: 'DM Serif Display',
                              fontSize: 61,
                              height: 59 / 61,
                              color: SeasonsColors.creamButton,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Track how you feel, notice patterns, and bring a clearer picture to your next visit.',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 15,
                              height: 23 / 15,
                              color: SeasonsColors.onPlum,
                            ),
                          ),
                          const SizedBox(height: 28),
                          Center(
                            child: SvgPicture.asset(
                              'assets/images/orbit_motif.svg',
                              width: 296,
                              height: 240,
                            ),
                          ),
                          const Spacer(),
                          FilledButton(
                            onPressed: busy ? null : onGoogle,
                            style: FilledButton.styleFrom(
                              backgroundColor: SeasonsColors.creamButton,
                              foregroundColor: SeasonsColors.plum,
                              disabledBackgroundColor: SeasonsColors.creamButton,
                              disabledForegroundColor: SeasonsColors.plum,
                              minimumSize: const Size.fromHeight(54),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              textStyle: const TextStyle(
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                            child: busy
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: SeasonsColors.plum,
                                    ),
                                  )
                                : FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SvgPicture.asset(
                                          'assets/images/google_g.svg',
                                          width: 18,
                                          height: 18,
                                        ),
                                        const SizedBox(width: 12),
                                        const Text('Continue with Google'),
                                      ],
                                    ),
                                  ),
                          ),
                          const SizedBox(height: 14),
                          ErrorNote(message: error, onPlum: true),
                          if (error != null) const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SvgPicture.asset(
                                'assets/images/lock.svg',
                                width: 14,
                                height: 14,
                              ),
                              SizedBox(width: 7),
                              Flexible(
                                child: Text(
                                  'Enrollment shares your name and recent check-ins with your clinic.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 12,
                                    height: 15 / 12,
                                    color: SeasonsColors.onPlum,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Privacy policy',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w500,
                                  fontSize: 11,
                                  color: SeasonsColors.onPlum,
                                ),
                              ),
                              SizedBox(width: 16),
                              Text(
                                'Terms of use',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w500,
                                  fontSize: 11,
                                  color: SeasonsColors.onPlum,
                                ),
                              ),
                            ],
                          ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
