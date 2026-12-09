import 'package:flutter/material.dart';

import '../models/diary.dart';
import '../services/report_pdf.dart';
import '../theme/seasons_colors.dart';
import '../theme/seasons_theme.dart';
import '../time/hk_calendar.dart';
import '../widgets/seasons_widgets.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({
    super.key,
    required this.patientName,
    required this.clinicName,
    required this.today,
    required this.checkIns,
  });

  final String patientName;
  final String clinicName;
  final DateTime today;
  final Map<String, CheckIn> checkIns;

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  int _days = 7;
  bool _busy = false;
  String? _status;
  String? _error;

  Future<void> _download(List<DateTime> window) async {
    setState(() {
      _busy = true;
      _error = null;
      _status = null;
    });
    try {
      final pdf = await writeAndShareReport(
        patientName: widget.patientName,
        clinicName: widget.clinicName,
        days: window,
        checkIns: widget.checkIns,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _busy = false;
        _status = pdf.shared
            ? 'The PDF is on this phone. Nothing was uploaded.'
            : 'Saved on this phone at ${pdf.file.path}. Nothing was uploaded.';
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _busy = false;
        _error = 'The PDF could not be created. Try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final window = windowEndingToday(_days, _clockFor(widget.today));
    final loggedDays = [
      for (final day in window)
        if (widget.checkIns[isoDate(day)] != null) day,
    ];
    return Scaffold(
      backgroundColor: SeasonsColors.cream,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back, size: 16, color: SeasonsColors.plum),
                label: const Text(
                  'Account',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: SeasonsColors.plum,
                  ),
                ),
              ),
            ),
            const ScreenHeading(
              eyebrow: 'FOR YOUR NEXT VISIT',
              title: 'Clinician report',
              subtitle: 'Review the summary, then keep a PDF on this phone.',
            ),
            const SizedBox(height: 8),
            Text(
              reportAlreadyShared(widget.clinicName),
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                height: 20 / 14,
                color: SeasonsColors.plum,
              ),
            ),
            const SizedBox(height: 16),
            const Text('Date range', style: SeasonsType.label),
            const SizedBox(height: 8),
            Row(
              children: [
                _WindowChip(
                  label: 'Last 7 days',
                  selected: _days == 7,
                  onTap: () => setState(() => _days = 7),
                ),
                const SizedBox(width: 8),
                _WindowChip(
                  label: 'Last 30 days',
                  selected: _days == 30,
                  onTap: () => setState(() => _days = 30),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(rangeLabel(window.first, window.last), style: SeasonsType.body),
            const SizedBox(height: 12),
            DecoratedBox(
              decoration: BoxDecoration(
                color: SeasonsColors.lilac,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('REPORT PREVIEW', style: SeasonsType.eyebrow),
                    const SizedBox(height: 8),
                    const Text(
                      'Symptom summary',
                      style: TextStyle(
                        fontFamily: 'DM Serif Display',
                        fontSize: 25,
                        color: SeasonsColors.plum,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${widget.patientName} · ${loggedDays.length} of ${window.length} days logged',
                      style: SeasonsType.body,
                    ),
                    const SizedBox(height: 12),
                    for (final symptom in Symptom.values) ...[
                      Text(symptom.label, style: SeasonsType.label.copyWith(fontSize: 13)),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          for (final day in window)
                            Text(
                              _token(day, symptom),
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12,
                                color: SeasonsColors.plum,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],
                    const Divider(color: SeasonsColors.border, height: 16),
                    const Text(
                      'Notes',
                      style: TextStyle(
                        fontFamily: 'DM Serif Display',
                        fontSize: 20,
                        color: SeasonsColors.plum,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (loggedDays.isEmpty)
                      Text('No notes in this window.', style: SeasonsType.body)
                    else
                      for (final day in loggedDays)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(
                            '${longDate(day)} — ${widget.checkIns[isoDate(day)]!.note ?? 'No note'}',
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              height: 18 / 13,
                              color: SeasonsColors.plum,
                            ),
                          ),
                        ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const DisclaimerLine(),
            const SizedBox(height: 10),
            PrimaryButton(
              key: const Key('download-pdf'),
              label: 'Download PDF',
              icon: Icons.file_download_outlined,
              busy: _busy,
              onPressed: _busy ? null : () => _download(window),
            ),
            if (_status != null) ...[
              const SizedBox(height: 8),
              Text(_status!, style: SeasonsType.body.copyWith(color: SeasonsColors.plum)),
            ],
            if (_error != null) ...[
              const SizedBox(height: 8),
              ErrorNote(message: _error),
            ],
          ],
        ),
      ),
    );
  }

  String _token(DateTime day, Symptom symptom) {
    final row = widget.checkIns[isoDate(day)];
    if (row == null) {
      return '${day.day} —';
    }
    return '${day.day} ${row.scores[symptom]!.label}';
  }
}

DateTime _clockFor(DateTime today) {
  final day = dateOnly(today);
  return DateTime.utc(day.year, day.month, day.day, 4);
}

class _WindowChip extends StatelessWidget {
  const _WindowChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? SeasonsColors.plum : SeasonsColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: selected ? SeasonsColors.plum : SeasonsColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: selected ? SeasonsColors.creamButton : SeasonsColors.plum,
            ),
          ),
        ),
      ),
    );
  }
}
