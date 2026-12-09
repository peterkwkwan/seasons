import 'package:flutter/material.dart';

import '../models/diary.dart';
import '../theme/seasons_colors.dart';
import '../theme/seasons_theme.dart';
import '../time/hk_calendar.dart';
import '../widgets/seasons_widgets.dart';

class TrendsScreen extends StatefulWidget {
  const TrendsScreen({
    super.key,
    required this.today,
    required this.checkIns,
  });

  final DateTime today;
  final Map<String, CheckIn> checkIns;

  @override
  State<TrendsScreen> createState() => _TrendsScreenState();
}

class _TrendsScreenState extends State<TrendsScreen> {
  int _days = 7;

  @override
  Widget build(BuildContext context) {
    final window = windowEndingToday(_days, _clockFor(widget.today));
    final logged = window.where((day) => widget.checkIns.containsKey(isoDate(day))).length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      children: [
        const ScreenHeading(
          eyebrow: 'YOUR PATTERNS',
          title: 'Trends',
          subtitle: 'See how your symptoms change over time.',
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _RangeControl(
              days: _days,
              onChanged: (days) => setState(() => _days = days),
            ),
            const Spacer(),
            Text(
              rangeLabel(window.first, window.last),
              style: const TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w500,
                fontSize: 12,
                color: SeasonsColors.muted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '$logged of $_days days logged',
          style: SeasonsType.body,
        ),
        const SizedBox(height: 12),
        for (final symptom in Symptom.values) ...[
          _SymptomChart(
            symptom: symptom,
            days: window,
            checkIns: widget.checkIns,
          ),
          const SizedBox(height: 12),
        ],
        Text(
          'A dash is a day with no check-in. None is a logged score.',
          style: SeasonsType.body.copyWith(fontSize: 12),
        ),
      ],
    );
  }
}

/// [windowEndingToday] reads the clock. Pass a UTC instant whose Hong Kong
/// date is [today] so a fixed diary day does not depend on the device clock.
DateTime _clockFor(DateTime today) =>
    DateTime.utc(today.year, today.month, today.day).subtract(hkOffset);

class _RangeControl extends StatelessWidget {
  const _RangeControl({required this.days, required this.onChanged});

  final int days;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: SeasonsColors.track,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            _RangeChip(
              label: '7 days',
              selected: days == 7,
              onTap: () => onChanged(7),
            ),
            _RangeChip(
              label: '30 days',
              selected: days == 30,
              onTap: () => onChanged(30),
            ),
          ],
        ),
      ),
    );
  }
}

class _RangeChip extends StatelessWidget {
  const _RangeChip({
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
      color: selected ? SeasonsColors.plum : Colors.transparent,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
              fontSize: 12,
              color: selected ? SeasonsColors.creamButton : SeasonsColors.plum,
            ),
          ),
        ),
      ),
    );
  }
}

class _SymptomChart extends StatelessWidget {
  const _SymptomChart({
    required this.symptom,
    required this.days,
    required this.checkIns,
  });

  final Symptom symptom;
  final List<DateTime> days;
  final Map<String, CheckIn> checkIns;

  @override
  Widget build(BuildContext context) {
    final showEveryLabel = days.length <= 7;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: SeasonsColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SeasonsColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              symptom.label,
              style: const TextStyle(
                fontFamily: 'DM Serif Display',
                fontSize: 22,
                color: SeasonsColors.plum,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 96,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final day in days)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1),
                        child: _Bar(mark: markFor(checkIns[isoDate(day)], symptom)),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                for (var i = 0; i < days.length; i++)
                  Expanded(
                    child: Text(
                      showEveryLabel || i == 0 || i == days.length - 1 || days[i].day % 5 == 0
                          ? '${days[i].day}'
                          : '',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w500,
                        fontSize: 10,
                        color: SeasonsColors.muted,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.mark});

  final DayMark mark;

  @override
  Widget build(BuildContext context) {
    if (mark == DayMark.gap) {
      return Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          width: 10,
          height: 2,
          color: SeasonsColors.border,
        ),
      );
    }
    final height = switch (mark) {
      DayMark.none => 10.0,
      DayMark.mild => 32.0,
      DayMark.moderate => 56.0,
      DayMark.severe => 84.0,
      DayMark.gap => 2.0,
    };
    final color = switch (mark) {
      DayMark.mild => SeasonsColors.barMild,
      DayMark.moderate => SeasonsColors.muted,
      DayMark.none || DayMark.severe || DayMark.gap => SeasonsColors.plum,
    };
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        width: double.infinity,
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }
}
