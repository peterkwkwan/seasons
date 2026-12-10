import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/diary.dart';
import '../time/hk_calendar.dart';
import 'auth_service.dart';

class PatientProfile {
  const PatientProfile({required this.name, required this.email});

  final String name;
  final String email;
}

class DiaryRepository {
  DiaryRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore,
        _auth = auth;

  final FirebaseFirestore? _firestore;
  final FirebaseAuth? _auth;

  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  String get _uid {
    final uid = (_auth ?? FirebaseAuth.instance).currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      throw StateError('Sign in again.');
    }
    return uid;
  }

  Future<void> upsertProfile(User user) async {
    final ref = _db.collection('profiles').doc(user.uid);
    final existing = await ref.get();
    final fields = <String, dynamic>{
      'email': _email(user),
      'display_name': _displayName(user),
      'updated_at': FieldValue.serverTimestamp(),
    };
    if (!existing.exists) {
      fields['created_at'] = FieldValue.serverTimestamp();
      await ref.set(fields);
      return;
    }
    await ref.update(fields);
  }

  Future<PatientProfile> profileFor(User user) async {
    final row = await _db.collection('profiles').doc(user.uid).get();
    final data = row.data();
    final storedName = _emptyToNull(data?['display_name']?.toString());
    final storedEmail = _emptyToNull(data?['email']?.toString());
    final email = storedEmail ?? _email(user) ?? '';
    return PatientProfile(
      name: storedName ?? _displayName(user) ?? email,
      email: email,
    );
  }

  Future<Clinic?> clinicForCode(String rawCode) async {
    final localError = localClinicCodeError(rawCode);
    if (localError != null) {
      return null;
    }
    final code = normalizeClinicCode(rawCode);
    final doc = await _db.collection('clinics').doc(code).get();
    if (!doc.exists) {
      return null;
    }
    return _clinicFromDoc(doc);
  }

  Future<Clinic?> activeClinic() async {
    final enrollment = await _db.collection('enrollments').doc(_uid).get();
    final data = enrollment.data();
    if (data == null || data['status'] != 'active') {
      return null;
    }
    final clinicId = data['clinic_id']?.toString();
    if (clinicId == null || clinicId.isEmpty) {
      return null;
    }
    final clinic = await _db.collection('clinics').doc(clinicId).get();
    if (!clinic.exists) {
      return null;
    }
    return _clinicFromDoc(clinic);
  }

  Future<void> joinClinic(Clinic clinic) async {
    await _db.collection('enrollments').doc(_uid).set(<String, dynamic>{
      'clinic_id': clinic.id,
      'status': 'active',
      'created_at': FieldValue.serverTimestamp(),
      'ended_at': null,
    });
  }

  Future<List<CheckIn>> checkInsBetween(DateTime start, DateTime end) async {
    final startIso = isoDate(start);
    final endIso = isoDate(end);
    final snap = await _db
        .collection('check_ins')
        .doc(_uid)
        .collection('days')
        .orderBy(FieldPath.documentId)
        .startAt(<Object>[startIso])
        .endAt(<Object>[endIso])
        .get();
    return [
      for (final doc in snap.docs)
        CheckIn.fromRow(<String, dynamic>{
          ...doc.data(),
          'log_date': doc.id,
        }),
    ];
  }

  Future<void> saveCheckIn(CheckIn checkIn) async {
    if (!checkIn.isComplete) {
      throw StateError('Set all six to save.');
    }
    if (!isHkToday(checkIn.logDate)) {
      throw StateError('You can only save a check-in for today.');
    }
    final ref = _db
        .collection('check_ins')
        .doc(_uid)
        .collection('days')
        .doc(isoDate(checkIn.logDate));
    final existing = await ref.get();
    final fields = <String, dynamic>{
      ...checkIn.toRow(),
      'updated_at': FieldValue.serverTimestamp(),
    };
    try {
      if (!existing.exists) {
        fields['created_at'] = FieldValue.serverTimestamp();
        await ref.set(fields);
      } else {
        await ref.update(fields);
      }
    } on FirebaseException catch (error) {
      if (error.code == 'permission-denied') {
        throw StateError('You can only save a check-in for today.');
      }
      rethrow;
    }
  }
}

Clinic _clinicFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
  final data = doc.data() ?? const <String, dynamic>{};
  final code = (data['code'] ?? doc.id).toString();
  return Clinic(
    id: doc.id,
    code: code,
    name: data['name']?.toString() ?? '',
    region: data['region']?.toString() ?? '',
  );
}

String? _displayName(User user) {
  final direct = _emptyToNull(user.displayName);
  if (direct != null) {
    return direct;
  }
  for (final info in user.providerData) {
    final name = _emptyToNull(info.displayName);
    if (name != null) {
      return name;
    }
  }
  return null;
}

String? _email(User user) {
  final direct = _emptyToNull(user.email);
  if (direct != null) {
    return direct;
  }
  for (final info in user.providerData) {
    final email = _emptyToNull(info.email);
    if (email != null) {
      return email;
    }
  }
  return null;
}

String? _emptyToNull(String? value) {
  final trimmed = value?.trim();
  if (trimmed == null || trimmed.isEmpty) {
    return null;
  }
  return trimmed;
}

String readableError(Object error) {
  if (error is FirebaseAuthException) {
    return userFacingFirebaseAuthMessage(error);
  }
  if (error is FirebaseException && error.code == 'permission-denied') {
    return 'That change was not allowed.';
  }
  if (error is StateError) {
    return error.message;
  }
  return 'Something went wrong. Try again.';
}
