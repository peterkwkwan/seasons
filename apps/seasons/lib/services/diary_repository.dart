import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/diary.dart';
import '../time/hk_calendar.dart';

class PatientProfile {
  const PatientProfile({required this.name, required this.email});

  final String name;
  final String email;
}

class DiaryRepository {
  DiaryRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<void> upsertProfile(User user) async {
    final meta = user.userMetadata ?? const <String, dynamic>{};
    final displayName = (meta['full_name'] ?? meta['name'] ?? meta['display_name'])
        ?.toString();
    await _client.from('profiles').upsert(
      <String, dynamic>{
        'id': user.id,
        'email': user.email,
        'display_name': _emptyToNull(displayName),
      },
      onConflict: 'id',
    );
  }

  Future<PatientProfile> profileFor(User user) async {
    final row = await _client
        .from('profiles')
        .select('display_name, email')
        .eq('id', user.id)
        .maybeSingle();
    final meta = user.userMetadata ?? const <String, dynamic>{};
    final metaName = _emptyToNull(
      (meta['full_name'] ?? meta['name'] ?? meta['display_name'])?.toString(),
    );
    final storedName = _emptyToNull(row?['display_name']?.toString());
    final storedEmail = _emptyToNull(row?['email']?.toString());
    final email = storedEmail ?? user.email ?? '';
    return PatientProfile(
      name: storedName ?? metaName ?? email,
      email: email,
    );
  }

  Future<Clinic?> clinicForCode(String rawCode) async {
    final localError = localClinicCodeError(rawCode);
    if (localError != null) {
      return null;
    }
    final rows = await _client.rpc(
      'clinic_for_code',
      params: <String, dynamic>{'p_code': normalizeClinicCode(rawCode)},
    );
    if (rows is! List || rows.isEmpty) {
      return null;
    }
    final first = rows.first;
    if (first is! Map) {
      return null;
    }
    return Clinic.fromRow(Map<String, dynamic>.from(first));
  }

  Future<Clinic?> activeClinic() async {
    final row = await _client
        .from('enrollments')
        .select('status, clinics(id, code, name, region)')
        .eq('status', 'active')
        .maybeSingle();
    if (row == null) {
      return null;
    }
    final clinic = row['clinics'];
    if (clinic is Map) {
      return Clinic.fromRow(Map<String, dynamic>.from(clinic));
    }
    return null;
  }

  Future<void> joinClinic(Clinic clinic) async {
    await _client.from('enrollments').insert(<String, dynamic>{
      'patient_id': _client.auth.currentUser!.id,
      'clinic_id': clinic.id,
      'status': 'active',
    });
  }

  Future<List<CheckIn>> checkInsBetween(DateTime start, DateTime end) async {
    final rows = await _client
        .from('check_ins')
        .select()
        .gte('log_date', isoDate(start))
        .lte('log_date', isoDate(end))
        .order('log_date');
    return [
      for (final row in rows) CheckIn.fromRow(Map<String, dynamic>.from(row)),
    ];
  }

  Future<void> saveCheckIn(CheckIn checkIn) async {
    if (!checkIn.isComplete) {
      throw StateError('Set all six to save.');
    }
    if (!isHkToday(checkIn.logDate)) {
      throw StateError('You can only save a check-in for today.');
    }
    await _client.from('check_ins').upsert(
      checkIn.toRow(_client.auth.currentUser!.id),
      onConflict: 'patient_id,log_date',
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

String readableError(Object error) {
  if (error is AuthException) {
    return error.message;
  }
  if (error is PostgrestException) {
    final message = error.message;
    if (message.contains('Earlier days')) {
      return 'Earlier days stay as saved.';
    }
    if (message.contains('Asia/Hong_Kong')) {
      return 'You can only save a check-in for today.';
    }
    return message;
  }
  if (error is StateError) {
    return error.message;
  }
  return 'Something went wrong. Try again.';
}
