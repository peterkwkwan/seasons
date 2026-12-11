import 'package:flutter/material.dart';

import '../models/diary.dart';
import '../theme/seasons_colors.dart';
import '../theme/seasons_theme.dart';
import '../time/hk_calendar.dart';
import '../widgets/seasons_widgets.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    required this.today,
    required this.checkIns,
    required this.onOpenToday,
    this.onMonth,
  });

  final DateTime today;
  final Map<String, CheckIn> checkIns;
  final VoidCallback onOpenToday;
  final ValueChanged<DateTime>? onMonth;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late DateTime _month;
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    _month = DateTime.utc(widget.today.year, widget.today.month);
    _selected = widget.today;
  }

  void _shiftMonth(int delta) {
    final next = DateTime.utc(_month.year, _month.month + delta);
    final thisMonth = DateTime.utc(widget.today.year, widget.today.month);
    if (next.isAfter(thisMonth)) {
      return;
    }
    setState(() {
      _month = next;
      if (_selected.year != next.year || _selected.month != next.month) {
        _selected = next.year == widget.today.year && next.month == widget.today.month
            ? widget.today
            : next;
      }
    });
    widget.onMonth?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final selectedRow = widget.checkIns[isoDate(_selected)];
    final selectedIsToday = isSameDay(_selected, widget.today);
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      children: [
        const ScreenHeading(
          eyebrow: 'YOUR JOURNAL',
          title: 'History',
          subtitle: 'Revisit a day or see when you checked in.',
        ),
        const SizedBox(height: 16),
        _Calendar(
          month: _month,
          today: widget.today,
          selected: _selected,
          checkIns: widget.checkIns,
          canGoForward: _month.year != widget.today.year ||
              _month.month != widget.today.month,
          onPrevious: () => _shiftMonth(-1),
          onNext: () => _shiftMonth(1),
          onSelect: (day) => setState(() => _selected = day),
        ),
        const SizedBox(height: 16),
        _DayCard(
          day: _selected,
          checkIn: selectedRow,
          isToday: selectedIsToday,
          onOpenToday: widget.onOpenToday,
        ),
      ],
    );
  }
}

class _Calendar extends StatelessWidget {
  const _Calendar({
    required this.month,
    required this.today,
    required this.selected,
    required this.checkIns,
    required this.canGoForward,
    required this.onPrevious,
    required this.onNext,
    required this.onSelect,
  });

  final DateTime month;
  final DateTime today;
  final DateTime selected;
  final Map<String, CheckIn> checkIns;
  final bool canGoForward;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final first = DateTime.utc(month.year, month.month);
    final leading = first.weekday - 1;
    final count = DateUtils.getDaysInMonth(month.year, month.month);
    final cells = leading + count;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: SeasonsColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SeasonsColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Column(
          children: [
            Row(
              children: [
                _MonthArrow(icon: Icons.chevron_left, onPressed: onPrevious),
                Expanded(
                  child: Text(
                    monthLabel(month),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                      fontSize: 17,
                      color: SeasonsColors.plum,
                    ),
                  ),
                ),
                _MonthArrow(
                  icon: Icons.chevron_right,
                  onPressed: canGoForward ? onNext : null,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final label in ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                  Expanded(
                    child: Center(
                      child: Text(
                        label,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                          color: SeasonsColors.muted,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (var i = 0; i < cells; i++)
                  if (i < leading)
                    const SizedBox.shrink()
                  else
                    _DayCell(
                      day: DateTime.utc(month.year, month.month, i - leading + 1),
                      today: today,
                      selected: selected,
                      logged: checkIns.containsKey(
                        isoDate(DateTime.utc(month.year, month.month, i - leading + 1)),
                      ),
                      onSelect: onSelect,
                    ),
              ],
            ),
            const SizedBox(height: 8),
            const Row(
              children: [
                _LegendSwatch(color: SeasonsColors.lilac, label: 'Logged'),
                SizedBox(width: 12),
                _LegendSwatch(color: SeasonsColors.plum, label: 'Selected'),
                SizedBox(width: 12),
                _TodaySwatch(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthArrow extends StatelessWidget {
  const _MonthArrow({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SeasonsColors.cream,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(9),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(
            icon,
            size: 18,
            color: onPressed == null ? SeasonsColors.border : SeasonsColors.plum,
          ),
        ),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.today,
    required this.selected,
    required this.logged,
    required this.onSelect,
  });

  final DateTime day;
  final DateTime today;
  final DateTime selected;
  final bool logged;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final future = isAfterHkToday(day, today);
    final isSelected = isSameDay(day, selected);
    final isToday = isSameDay(day, today);
    Color? fill;
    Color text = SeasonsColors.plum;
    Border? border;
    if (isSelected) {
      fill = SeasonsColors.plum;
      text = SeasonsColors.creamButton;
    } else if (isToday) {
      fill = SeasonsColors.card;
      border = Border.all(color: SeasonsColors.plum);
    } else if (logged) {
      fill = SeasonsColors.lilac;
    }
    return Padding(
      padding: const EdgeInsets.all(2),
      child: Material(
        color: fill ?? Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: border?.top ?? BorderSide.none,
        ),
        child: InkWell(
          onTap: future ? null : () => onSelect(day),
          borderRadius: BorderRadius.circular(10),
          child: Center(
            child: Text(
              '${day.day}',
              style: TextStyle(
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: future ? SeasonsColors.border : text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendSwatch extends StatelessWidget {
  const _LegendSwatch({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: SeasonsType.body.copyWith(fontSize: 12)),
      ],
    );
  }
}

class _TodaySwatch extends StatelessWidget {
  const _TodaySwatch();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: SeasonsColors.card,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: SeasonsColors.plum),
          ),
        ),
        const SizedBox(width: 6),
        Text('Today', style: SeasonsType.body.copyWith(fontSize: 12)),
      ],
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.day,
    required this.checkIn,
    required this.isToday,
    required this.onOpenToday,
  });

  final DateTime day;
  final CheckIn? checkIn;
  final bool isToday;
  final VoidCallback onOpenToday;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: SeasonsColors.lilac,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    longDate(day),
                    style: const TextStyle(
                      fontFamily: 'DM Serif Display',
                      fontSize: 22,
                      color: SeasonsColors.plum,
                    ),
                  ),
                ),
                if (checkIn != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: SeasonsColors.card,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Logged',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        color: SeasonsColors.plum,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (checkIn == null)
              Text(
                isToday ? 'No check-in yet today.' : 'No check-in for this day.',
                style: SeasonsType.body.copyWith(color: SeasonsColors.plum),
              )
            else ...[
              if (checkIn!.overallFeeling != null)
                _DetailRow('Overall feeling', checkIn!.overallFeeling!.label),
              for (final symptom in Symptom.values)
                _DetailRow(symptom.label, checkIn!.scores[symptom]!.label),
              _DetailRow('Period', checkIn!.period.label),
              const _DetailRow('Time asleep', sampleSleep),
              const _DetailRow('Steps', sampleSteps),
              const SizedBox(height: 8),
              Text(
                checkIn!.note == null ? 'No note' : '“${checkIn!.note}”',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  height: 20 / 14,
                  color: SeasonsColors.plum,
                ),
              ),
            ],
            if (isToday) ...[
              const SizedBox(height: 12),
              TextButton(
                key: const Key('open-today'),
                onPressed: onOpenToday,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  checkIn == null ? 'Log today' : "Edit today's check-in",
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: SeasonsColors.plum,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: SeasonsType.body),
          ),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: SeasonsColors.plum,
            ),
          ),
        ],
      ),
    );
  }
}
