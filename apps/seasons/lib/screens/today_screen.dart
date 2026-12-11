import 'package:flutter/material.dart';

import '../models/diary.dart';
import '../theme/seasons_colors.dart';
import '../time/hk_calendar.dart';
import '../widgets/seasons_widgets.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({
    super.key,
    required this.today,
    required this.saved,
    required this.onSave,
  });

  final DateTime today;
  final CheckIn? saved;
  final Future<String?> Function(CheckIn draft) onSave;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  late Map<Symptom, Score?> _scores;
  late PeriodAnswer _period;
  late OverallFeeling? _feeling;
  late final TextEditingController _note;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scores = {
      for (final symptom in Symptom.values) symptom: widget.saved?.scores[symptom],
    };
    _period = widget.saved?.period ?? PeriodAnswer.skip;
    _feeling = widget.saved?.overallFeeling;
    _note = TextEditingController(text: widget.saved?.note ?? '');
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  bool get _ready => _scores.values.every((score) => score != null);

  Future<void> _save() async {
    if (!_ready || _busy) {
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final draft = CheckIn(
      logDate: widget.today,
      scores: {
        for (final symptom in Symptom.values) symptom: _scores[symptom]!,
      },
      period: _period,
      overallFeeling: _feeling,
      note: _note.text,
    );
    final error = await widget.onSave(draft);
    if (!mounted) {
      return;
    }
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        ScreenHeading(
          eyebrow: eyebrowDate(widget.today),
          title: 'Today',
          subtitle: 'How are you feeling today?',
        ),
        const SizedBox(height: 15),
        OverallFeelingControl(
          value: _feeling,
          onChanged: (feeling) => setState(() => _feeling = feeling),
        ),
        const SizedBox(height: 15),
        for (final symptom in Symptom.values) ...[
          ScoreControl(
            symptom: symptom,
            value: _scores[symptom],
            onChanged: (score) => setState(() => _scores[symptom] = score),
          ),
          const SizedBox(height: 14),
        ],
        PeriodControl(
          value: _period,
          onChanged: (answer) => setState(() => _period = answer),
        ),
        const SizedBox(height: 16),
        const HealthConnectStrip(),
        const SizedBox(height: 16),
        const Text('Notes (optional)', style: TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: SeasonsColors.plum,
        )),
        const SizedBox(height: 8),
        TextField(
          key: const Key('note-field'),
          controller: _note,
          minLines: 3,
          maxLines: 5,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            color: SeasonsColors.plum,
          ),
          decoration: InputDecoration(
            hintText: 'Anything else you want to remember?',
            hintStyle: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: SeasonsColors.muted,
            ),
            filled: true,
            fillColor: SeasonsColors.card,
            contentPadding: const EdgeInsets.all(12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: SeasonsColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: const BorderSide(color: SeasonsColors.plum),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const DisclaimerLine(),
        const SizedBox(height: 10),
        PrimaryButton(
          key: const Key('save-check-in'),
          label: 'Save check-in',
          icon: Icons.arrow_forward,
          busy: _busy,
          onPressed: _ready && !_busy ? _save : null,
        ),
        if (!_ready) ...[
          const SizedBox(height: 8),
          const Text(
            'Set all six to save.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              color: SeasonsColors.muted,
            ),
          ),
        ],
        if (_error != null) ...[
          const SizedBox(height: 8),
          ErrorNote(message: _error),
        ],
      ],
    );
  }
}
