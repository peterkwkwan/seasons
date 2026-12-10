import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:seasons_app/config/firebase_config.dart';
import 'package:seasons_app/services/auth_service.dart';

void main() {
  test('placeholder Firebase options are not a project', () {
    expect(FirebaseConfig.hasRealProject, isFalse);
    expect(FirebaseConfig.isConfigured, isFalse);
    expect(FirebaseConfig.options.projectId, 'YOUR_PROJECT_ID');
    expect(FirebaseConfig.options.storageBucket, isNull);
  });

  test('ID token expiry keeps a sixty second clock leeway', () {
    final now = DateTime.utc(2026, 12, 10, 4);
    Map<String, dynamic> claimsAt(DateTime expiry) => <String, dynamic>{
          'aud': 'web-client.apps.googleusercontent.com',
          'exp': expiry.millisecondsSinceEpoch ~/ 1000,
        };
    expect(
      isGoogleIdTokenExpired(
        claimsAt(now.subtract(const Duration(seconds: 90))),
        now: now,
      ),
      isTrue,
    );
    expect(
      isGoogleIdTokenExpired(
        claimsAt(now.subtract(const Duration(seconds: 30))),
        now: now,
      ),
      isFalse,
    );
    expect(
      isGoogleIdTokenExpired(
        claimsAt(now.add(const Duration(minutes: 5))),
        now: now,
      ),
      isFalse,
    );
  });

  test('audience must be the Web client id', () {
    final token = _jwt(<String, dynamic>{
      'aud': 'android-client.apps.googleusercontent.com',
      'exp': 2_000_000_000,
    });
    expect(
      () => assertGoogleIdTokenAudience(
        token,
        expectedAudience: 'web-client.apps.googleusercontent.com',
      ),
      throwsStateError,
    );
    expect(
      audienceFromClaims(decodeJwtPayload(token)),
      ['android-client.apps.googleusercontent.com'],
    );
  });
}

String _jwt(Map<String, dynamic> payload) {
  String part(Object value) {
    return base64Url.encode(utf8.encode(jsonEncode(value)));
  }

  return '${part(<String, dynamic>{'alg': 'none'})}.${part(payload)}.sig';
}
