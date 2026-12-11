import 'package:flutter_test/flutter_test.dart';
import 'package:seasons_app/models/diary.dart';
import 'package:seasons_app/time/hk_calendar.dart';

void main() {
  test('Hong Kong calendar day rolls at 16:00 UTC', () {
    final before = DateTime.utc(2026, 12, 9, 15, 59);
    final after = DateTime.utc(2026, 12, 9, 16);
    expect(isoDate(hkToday(before)), '2026-12-09');
    expect(isoDate(hkToday(after)), '2026-12-10');
  });

  test('7 and 30 day windows end on the Hong Kong today', () {
    final clock = DateTime.utc(2026, 12, 9, 4);
    final week = windowEndingToday(7, clock);
    final month = windowEndingToday(30, clock);
    expect(week, hasLength(7));
    expect(month, hasLength(30));
    expect(isoDate(week.first), '2026-12-03');
    expect(isoDate(week.last), '2026-12-09');
    expect(isoDate(month.first), '2026-11-10');
    expect(isoDate(month.last), '2026-12-09');
  });

  test('blank and unknown clinic codes stay on the code screen', () {
    expect(localClinicCodeError('  '), blankClinicCodeMessage);
    expect(blankClinicCodeMessage, 'Enter the code from your clinic.');
    expect(unknownClinicCodeMessage, 'That code does not match a clinic.');
    expect(normalizeClinicCode(' amber '), 'AMBER');
    expect(localClinicCodeError('amber'), isNull);
  });

  test('enrollment and report copy name Amber Health', () {
    expect(
      enrollmentPromise('Amber Health'),
      'While you are enrolled, Amber Health sees your name and your recent check-ins. '
      'If you leave, or if Amber Health cancels, you keep this diary and the clinic loses access.',
    );
    expect(
      reportAlreadyShared('Amber Health'),
      'Amber Health already sees this summary while you are enrolled.',
    );
  });

  test('None is a logged score and a missing day is a gap', () {
    final row = CheckIn(
      logDate: DateTime.utc(2026, 12, 9),
      scores: {
        for (final symptom in Symptom.values) symptom: Score.none,
      },
    );
    expect(markFor(row, Symptom.hotFlashes), DayMark.none);
    expect(markFor(null, Symptom.hotFlashes), DayMark.gap);
    expect(row.isComplete, isTrue);
    expect(row.toRow()['hot_flashes'], 'none');
    expect(row.toRow()['period'], 'skip');
    expect(row.toRow()['overall_feeling'], isNull);
    expect(row.toRow()['note'], isNull);
    expect(row.toRow()['log_date'], '2026-12-09');
    expect(row.toRow().containsKey('patient_id'), isFalse);

    final restored = CheckIn.fromRow({
      'log_date': '2026-12-09',
      'hot_flashes': 'moderate',
      'night_sweats': 'mild',
      'sleep': 'moderate',
      'mood': 'mild',
      'brain_fog': 'mild',
      'joint_pain': 'none',
      'period': 'spotting',
      'note': 'Woke warm around 2.',
    });
    expect(restored.scores[Symptom.sleep], Score.moderate);
    expect(restored.period, PeriodAnswer.spotting);
    expect(restored.overallFeeling, isNull);
    expect(markFor(restored, Symptom.jointPain), DayMark.none);
    expect(markFor(restored, Symptom.hotFlashes), DayMark.moderate);

    final withFeeling = CheckIn(
      logDate: DateTime.utc(2026, 12, 9),
      scores: {
        for (final symptom in Symptom.values) symptom: Score.mild,
      },
      overallFeeling: OverallFeeling.okay,
    );
    expect(withFeeling.toRow()['overall_feeling'], 'okay');
    expect(CheckIn.fromRow(withFeeling.toRow()).overallFeeling, OverallFeeling.okay);
    expect(() => OverallFeeling.parse('awful'), throwsFormatException);
  });
}
