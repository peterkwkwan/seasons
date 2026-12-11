import '../time/hk_calendar.dart';

enum Symptom {
  hotFlashes('hot_flashes', 'Hot flashes'),
  nightSweats('night_sweats', 'Night sweats'),
  sleep('sleep', 'Sleep'),
  mood('mood', 'Mood'),
  brainFog('brain_fog', 'Brain fog'),
  jointPain('joint_pain', 'Joint pain');

  const Symptom(this.column, this.label);

  final String column;
  final String label;
}

enum Score {
  none('none', 'None', 0),
  mild('mild', 'Mild', 1),
  moderate('moderate', 'Moderate', 2),
  severe('severe', 'Severe', 3);

  const Score(this.wire, this.label, this.level);

  final String wire;
  final String label;
  final int level;

  static Score parse(Object? value) {
    final wire = value?.toString();
    for (final score in Score.values) {
      if (score.wire == wire) {
        return score;
      }
    }
    throw FormatException('Unknown score: $value');
  }
}

/// Five-step day feeling from the Today frame. Not a symptom score.
enum OverallFeeling {
  rough('rough', 'Rough'),
  low('low', 'Low'),
  okay('okay', 'Okay'),
  good('good', 'Good'),
  great('great', 'Great');

  const OverallFeeling(this.wire, this.label);

  final String wire;
  final String label;

  /// Missing or blank stays unset. A new day does not assume Okay.
  static OverallFeeling? parse(Object? value) {
    if (value == null) {
      return null;
    }
    final wire = value.toString().trim();
    if (wire.isEmpty) {
      return null;
    }
    for (final feeling in OverallFeeling.values) {
      if (feeling.wire == wire) {
        return feeling;
      }
    }
    throw FormatException('Unknown overall feeling: $value');
  }
}

enum PeriodAnswer {
  skip('skip', 'Skip'),
  none('none', 'None'),
  spotting('spotting', 'Spotting'),
  bleeding('bleeding', 'Bleeding');

  const PeriodAnswer(this.wire, this.label);

  final String wire;
  final String label;

  static PeriodAnswer parse(Object? value) {
    final wire = value?.toString();
    for (final answer in PeriodAnswer.values) {
      if (answer.wire == wire) {
        return answer;
      }
    }
    return PeriodAnswer.skip;
  }
}

/// A logged score is never a stand-in for a day with no row.
enum DayMark { gap, none, mild, moderate, severe }

DayMark markFor(CheckIn? checkIn, Symptom symptom) {
  if (checkIn == null) {
    return DayMark.gap;
  }
  return switch (checkIn.scores[symptom]!) {
    Score.none => DayMark.none,
    Score.mild => DayMark.mild,
    Score.moderate => DayMark.moderate,
    Score.severe => DayMark.severe,
  };
}

class Clinic {
  const Clinic({
    required this.id,
    required this.code,
    required this.name,
    required this.region,
  });

  final String id;
  final String code;
  final String name;
  final String region;

  factory Clinic.fromRow(Map<String, dynamic> row) {
    return Clinic(
      id: row['id'].toString(),
      code: row['code'].toString(),
      name: row['name'].toString(),
      region: row['region'].toString(),
    );
  }
}

class CheckIn {
  CheckIn({
    required DateTime logDate,
    required this.scores,
    this.period = PeriodAnswer.skip,
    this.overallFeeling,
    this.note,
  }) : logDate = dateOnly(logDate);

  final DateTime logDate;
  final Map<Symptom, Score> scores;
  final PeriodAnswer period;

  /// Null when she has not chosen a face. Optional on save.
  final OverallFeeling? overallFeeling;
  final String? note;

  bool get isComplete =>
      Symptom.values.every((symptom) => scores.containsKey(symptom));

  /// Fields the client writes. The uid is the document path, not a field.
  /// `created_at` and `updated_at` are added by the repository.
  Map<String, dynamic> toRow() {
    return <String, dynamic>{
      'log_date': isoDate(logDate),
      for (final symptom in Symptom.values) symptom.column: scores[symptom]!.wire,
      'period': period.wire,
      'overall_feeling': overallFeeling?.wire,
      'note': _emptyToNull(note),
    };
  }

  factory CheckIn.fromRow(Map<String, dynamic> row) {
    return CheckIn(
      logDate: parseIsoDate(row['log_date'].toString()),
      scores: {
        for (final symptom in Symptom.values)
          symptom: Score.parse(row[symptom.column]),
      },
      period: PeriodAnswer.parse(row['period']),
      overallFeeling: OverallFeeling.parse(row['overall_feeling']),
      note: _emptyToNull(row['note']?.toString()),
    );
  }
}

String? _emptyToNull(String? value) {
  final trimmed = value?.trim();
  if (trimmed == null || trimmed.isEmpty) {
    return null;
  }
  return trimmed;
}

const String blankClinicCodeMessage = 'Enter the code from your clinic.';
const String unknownClinicCodeMessage = 'That code does not match a clinic.';

String? localClinicCodeError(String raw) {
  if (raw.trim().isEmpty) {
    return blankClinicCodeMessage;
  }
  return null;
}

String normalizeClinicCode(String raw) => raw.trim().toUpperCase();

String enrollmentPromise(String clinicName) =>
    'While you are enrolled, $clinicName sees your name and your recent check-ins. '
    'If you leave, or if $clinicName cancels, you keep this diary and the clinic loses access.';

String reportAlreadyShared(String clinicName) =>
    '$clinicName already sees this summary while you are enrolled.';

const String symptomDisclaimer = 'Symptom tracking, not a diagnosis.';

const String sampleSleep = '6h 42m';
const String sampleSteps = '4,816';

const String healthConnectFooter =
    'From Health Connect. Read only. You enter symptoms yourself. Nothing is read from this phone.';
