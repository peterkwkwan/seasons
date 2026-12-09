import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/diary.dart';
import '../theme/seasons_colors.dart';
import '../theme/seasons_theme.dart';
import '../widgets/seasons_widgets.dart';

class ClinicCodeScreen extends StatefulWidget {
  const ClinicCodeScreen({
    super.key,
    required this.busy,
    required this.onContinue,
  });

  final bool busy;
  final Future<String?> Function(String code) onContinue;

  @override
  State<ClinicCodeScreen> createState() => _ClinicCodeScreenState();
}

class _ClinicCodeScreenState extends State<ClinicCodeScreen> {
  final TextEditingController _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final local = localClinicCodeError(_code.text);
    if (local != null) {
      setState(() => _error = local);
      return;
    }
    final error = await widget.onContinue(_code.text);
    if (!mounted) {
      return;
    }
    setState(() => _error = error);
  }

  @override
  Widget build(BuildContext context) {
    final invalid = _error != null;
    return Scaffold(
      backgroundColor: SeasonsColors.cream,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          children: [
            const ScreenHeading(
              eyebrow: 'YOUR CLINIC',
              title: 'Enter your clinic code',
              subtitle: 'Your clinic gave you this code.',
            ),
            const SizedBox(height: 22),
            TextField(
              key: const Key('clinic-code'),
              controller: _code,
              textCapitalization: TextCapitalization.characters,
              textAlign: TextAlign.center,
              autocorrect: false,
              enableSuggestions: false,
              inputFormatters: [_UpperCaseTextFormatter()],
              style: const TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
                fontSize: 22,
                letterSpacing: 4,
                color: SeasonsColors.plum,
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: SeasonsColors.card,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: invalid ? SeasonsColors.plum : SeasonsColors.border,
                    width: invalid ? 2 : 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: SeasonsColors.plum, width: 2),
                ),
              ),
              onChanged: (_) {
                if (_error != null) {
                  setState(() => _error = null);
                }
              },
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 10),
            ErrorNote(message: _error),
            const SizedBox(height: 18),
            PrimaryButton(
              label: 'Continue',
              busy: widget.busy,
              onPressed: widget.busy ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}

class _UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}

class ConfirmClinicScreen extends StatelessWidget {
  const ConfirmClinicScreen({
    super.key,
    required this.clinic,
    required this.busy,
    required this.error,
    required this.onJoin,
    required this.onDifferentCode,
  });

  final Clinic clinic;
  final bool busy;
  final String? error;
  final VoidCallback onJoin;
  final VoidCallback onDifferentCode;

  @override
  Widget build(BuildContext context) {
    final initial = clinic.name.isEmpty ? '?' : clinic.name[0].toUpperCase();
    return Scaffold(
      backgroundColor: SeasonsColors.cream,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          children: [
            const ScreenHeading(
              eyebrow: 'CONFIRM',
              title: 'Confirm your clinic',
              subtitle: 'Check this is the clinic that gave you the code.',
            ),
            const SizedBox(height: 22),
            DecoratedBox(
              decoration: BoxDecoration(
                color: SeasonsColors.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: SeasonsColors.border),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: SeasonsColors.lilac,
                      child: Text(
                        initial,
                        style: const TextStyle(
                          fontFamily: 'DM Serif Display',
                          fontSize: 22,
                          color: SeasonsColors.plum,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('CLINIC', style: SeasonsType.eyebrow),
                          const SizedBox(height: 2),
                          Text(
                            clinic.name,
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w600,
                              fontSize: 18,
                              color: SeasonsColors.plum,
                            ),
                          ),
                          Text(
                            'Code ${clinic.code} · ${clinic.region}',
                            style: SeasonsType.body,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            DecoratedBox(
              decoration: const BoxDecoration(
                color: SeasonsColors.card,
                border: Border(
                  left: BorderSide(color: SeasonsColors.plum, width: 3),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Text(
                  enrollmentPromise(clinic.name),
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    height: 22 / 15,
                    color: SeasonsColors.plum,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            ErrorNote(message: error),
            if (error != null) const SizedBox(height: 10),
            PrimaryButton(
              label: 'Join ${clinic.name}',
              busy: busy,
              onPressed: busy ? null : onJoin,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: busy ? null : onDifferentCode,
              child: const Text(
                'Use a different code',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: SeasonsColors.muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
