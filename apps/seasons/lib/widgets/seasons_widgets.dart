import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../models/diary.dart';
import '../theme/seasons_colors.dart';
import '../theme/seasons_theme.dart';

class ScreenHeading extends StatelessWidget {
  const ScreenHeading({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  final String eyebrow;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(eyebrow, style: SeasonsType.eyebrow),
        const SizedBox(height: 5),
        Text(title, style: SeasonsType.title),
        const SizedBox(height: 5),
        Text(subtitle, style: SeasonsType.body),
      ],
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.icon,
    this.light = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final IconData? icon;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !busy;
    final background = light ? SeasonsColors.lime : SeasonsColors.plum;
    final foreground = light ? SeasonsColors.plum : SeasonsColors.creamButton;
    return FilledButton(
      onPressed: enabled ? onPressed : null,
      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        disabledBackgroundColor:
            light ? background : SeasonsColors.track,
        disabledForegroundColor: light ? foreground : SeasonsColors.muted,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
      child: busy
          ? SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: foreground,
              ),
            )
          : Row(
              children: [
                Expanded(
                  child: Text(label, textAlign: icon == null ? TextAlign.center : TextAlign.left),
                ),
                if (icon != null) Icon(icon, size: 18),
              ],
            ),
    );
  }
}

class ScoreControl extends StatelessWidget {
  const ScoreControl({
    super.key,
    required this.symptom,
    required this.value,
    required this.onChanged,
  });

  final Symptom symptom;
  final Score? value;
  final ValueChanged<Score> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(symptom.label, style: SeasonsType.label),
        const SizedBox(height: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            color: SeasonsColors.track,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Row(
              children: [
                for (final score in Score.values)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: _Segment(
                        key: ValueKey('score-${symptom.name}-${score.name}'),
                        label: score.label,
                        selected: value == score,
                        onTap: () => onChanged(score),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class PeriodControl extends StatelessWidget {
  const PeriodControl({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final PeriodAnswer value;
  final ValueChanged<PeriodAnswer> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Period', style: SeasonsType.label),
        const SizedBox(height: 4),
        const Text(
          'Optional. Skip if you prefer not to answer. None means no bleeding that day. Not a cycle tracker.',
          style: SeasonsType.body,
        ),
        const SizedBox(height: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            color: SeasonsColors.track,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Row(
              children: [
                for (final answer in PeriodAnswer.values)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: _Segment(
                        key: ValueKey('period-${answer.name}'),
                        label: answer.label,
                        selected: value == answer,
                        onTap: () => onChanged(answer),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class OverallFeelingControl extends StatelessWidget {
  const OverallFeelingControl({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final OverallFeeling? value;
  final ValueChanged<OverallFeeling> onChanged;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: SeasonsColors.lilac,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Overall feeling', style: SeasonsType.label),
            const SizedBox(height: 9),
            Row(
              children: [
                for (final feeling in OverallFeeling.values) ...[
                  if (feeling != OverallFeeling.rough) const SizedBox(width: 6),
                  Expanded(
                    child: _FeelingOption(
                      feeling: feeling,
                      selected: value == feeling,
                      onTap: () => onChanged(feeling),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FeelingOption extends StatelessWidget {
  const _FeelingOption({
    required this.feeling,
    required this.selected,
    required this.onTap,
  });

  final OverallFeeling feeling;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? SeasonsColors.creamButton : SeasonsColors.plum;
    return Material(
      color: selected ? SeasonsColors.plum : SeasonsColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: InkWell(
        key: ValueKey('feeling-${feeling.name}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              SvgPicture.asset(
                'assets/images/feeling_${feeling.wire}.svg',
                width: 21,
                height: 21,
                colorFilter: ColorFilter.mode(foreground, BlendMode.srcIn),
              ),
              const SizedBox(height: 4),
              Text(
                feeling.label,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                  fontSize: 10,
                  height: 13 / 10,
                  color: foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    super.key,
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
      color: selected ? SeasonsColors.card : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: selected
            ? const BorderSide(color: SeasonsColors.border)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          height: 42,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 12,
                    color: SeasonsColors.plum,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HealthConnectStrip extends StatelessWidget {
  const HealthConnectStrip({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: SeasonsColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SeasonsColors.border),
      ),
      child: const Padding(
        padding: EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('HEALTH CONNECT', style: SeasonsType.eyebrow),
            SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _Sample(
                    label: 'Time asleep',
                    value: sampleSleep,
                    meta: 'Last night',
                  ),
                ),
                Expanded(
                  child: _Sample(
                    label: 'Steps',
                    value: sampleSteps,
                    meta: 'Today',
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Text(healthConnectFooter, style: SeasonsType.body),
          ],
        ),
      ),
    );
  }
}

class _Sample extends StatelessWidget {
  const _Sample({
    required this.label,
    required this.value,
    required this.meta,
  });

  final String label;
  final String value;
  final String meta;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: SeasonsType.body.copyWith(fontSize: 12)),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'DM Serif Display',
            fontSize: 22,
            color: SeasonsColors.plum,
          ),
        ),
        Text(meta, style: SeasonsType.body.copyWith(fontSize: 12)),
      ],
    );
  }
}

class DisclaimerLine extends StatelessWidget {
  const DisclaimerLine({super.key});

  @override
  Widget build(BuildContext context) {
    return const Text(
      symptomDisclaimer,
      style: TextStyle(
        fontFamily: 'Inter',
        fontSize: 12,
        height: 15 / 12,
        color: SeasonsColors.muted,
      ),
    );
  }
}

enum SeasonsTab { today, history, trends, account }

class SeasonsTabBar extends StatelessWidget {
  const SeasonsTabBar({
    super.key,
    required this.current,
    required this.onSelected,
  });

  final SeasonsTab current;
  final ValueChanged<SeasonsTab> onSelected;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: SeasonsColors.tabBar,
        border: Border(top: BorderSide(color: SeasonsColors.tabLine)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Row(
            children: [
              for (final tab in SeasonsTab.values)
                Expanded(
                  child: _TabButton(
                    tab: tab,
                    selected: tab == current,
                    onTap: () => onSelected(tab),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final SeasonsTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? SeasonsColors.plum : SeasonsColors.tabMuted;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: selected ? SeasonsColors.lilac : Colors.transparent,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 3),
              child: Icon(_icon, size: 20, color: color),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            _label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              fontSize: 11,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  String get _label => switch (tab) {
        SeasonsTab.today => 'Today',
        SeasonsTab.history => 'History',
        SeasonsTab.trends => 'Trends',
        SeasonsTab.account => 'Account',
      };

  IconData get _icon => switch (tab) {
        SeasonsTab.today => Icons.wb_sunny_outlined,
        SeasonsTab.history => Icons.calendar_today_outlined,
        SeasonsTab.trends => Icons.show_chart,
        SeasonsTab.account => Icons.person_outline,
      };
}

class SeasonsWordmark extends StatelessWidget {
  const SeasonsWordmark({super.key, this.onPlum = false});

  final bool onPlum;

  @override
  Widget build(BuildContext context) {
    final color = onPlum ? SeasonsColors.creamButton : SeasonsColors.plum;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(
          'assets/images/orbit_mark.svg',
          width: 24,
          height: 24,
        ),
        const SizedBox(width: 9),
        Text(
          'Seasons',
          style: TextStyle(
            fontFamily: 'DM Serif Display',
            fontSize: 25,
            height: 32 / 25,
            color: color,
          ),
        ),
      ],
    );
  }
}

class ErrorNote extends StatelessWidget {
  const ErrorNote({super.key, required this.message, this.onPlum = false});

  final String? message;
  final bool onPlum;

  @override
  Widget build(BuildContext context) {
    if (message == null || message!.isEmpty) {
      return const SizedBox.shrink();
    }
    return Text(
      message!,
      style: TextStyle(
        fontFamily: 'Inter',
        fontWeight: FontWeight.w600,
        fontSize: 14,
        height: 18 / 14,
        color: onPlum ? SeasonsColors.lime : SeasonsColors.plum,
      ),
    );
  }
}
