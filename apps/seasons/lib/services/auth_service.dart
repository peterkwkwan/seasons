import 'dart:convert';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';

const List<String> kGoogleSignInScopes = <String>['openid', 'email', 'profile'];
const Duration kGoogleIdTokenExpiryLeeway = Duration(seconds: 60);

class AuthService {
  AuthService({
    SupabaseClient? client,
    GoogleSignIn? googleSignIn,
  })  : _client = client ?? Supabase.instance.client,
        _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final SupabaseClient _client;
  final GoogleSignIn _googleSignIn;
  Future<void>? _googleInit;

  Future<void> _ensureGoogleInitialized() {
    final serverClientId = SupabaseConfig.googleServerClientId.trim();
    if (serverClientId.isEmpty) {
      throw StateError(SupabaseConfig.missingProjectMessage);
    }
    return _googleInit ??= _googleSignIn.initialize(
      serverClientId: serverClientId,
    );
  }

  Future<void> signInWithGoogle() async {
    if (!SupabaseConfig.hasRealProject || !SupabaseConfig.hasGoogleClient) {
      throw StateError(SupabaseConfig.missingProjectMessage);
    }
    await _ensureGoogleInitialized();

    if (_client.auth.currentSession != null) {
      await _client.auth.signOut();
    }
    await _googleSignIn.signOut();

    var account = await _googleSignIn.authenticate(
      scopeHint: kGoogleSignInScopes,
    );
    var idToken = _requireIdToken(account);
    var claims = decodeJwtPayload(idToken);

    if (isGoogleIdTokenExpired(claims)) {
      await _googleSignIn.signOut();
      account = await _googleSignIn.authenticate(
        scopeHint: kGoogleSignInScopes,
      );
      idToken = _requireIdToken(account);
      claims = decodeJwtPayload(idToken);
      if (isGoogleIdTokenExpired(claims)) {
        throw StateError(expiredGoogleIdTokenMessage(claims));
      }
    }

    assertGoogleIdTokenAudience(
      idToken,
      expectedAudience: SupabaseConfig.googleServerClientId.trim(),
    );

    try {
      await _client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
      );
    } on AuthException catch (error) {
      throw AuthException(
        userFacingGoogleAuthMessage(error, claims: claims),
        statusCode: error.statusCode,
        code: error.code,
      );
    }
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
    if (SupabaseConfig.hasGoogleClient) {
      try {
        await _ensureGoogleInitialized();
        await _googleSignIn.signOut();
      } catch (_) {
        // The Supabase session is already gone.
      }
    }
  }

  String _requireIdToken(GoogleSignInAccount account) {
    final idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw StateError(
        'Google Sign-In returned no ID token. GOOGLE_SERVER_CLIENT_ID must be '
        'the Web OAuth client ID, the same value as Supabase Auth → Google → '
        'Client IDs.',
      );
    }
    return idToken;
  }
}

Map<String, dynamic> decodeJwtPayload(String jwt) {
  final parts = jwt.split('.');
  if (parts.length != 3) {
    throw StateError(
      'Google Sign-In returned a non-JWT ID token. Use the Web OAuth client ID '
      'as GOOGLE_SERVER_CLIENT_ID, not the Android client ID.',
    );
  }
  final decoded = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
  final payload = jsonDecode(decoded);
  if (payload is! Map<String, dynamic>) {
    throw StateError('Google ID token payload is not a JSON object.');
  }
  return payload;
}

DateTime? googleIdTokenExpiry(Map<String, dynamic> claims) {
  final exp = claims['exp'];
  if (exp is num) {
    return DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000, isUtc: true);
  }
  return null;
}

bool isGoogleIdTokenExpired(
  Map<String, dynamic> claims, {
  DateTime? now,
  Duration leeway = kGoogleIdTokenExpiryLeeway,
}) {
  final expiry = googleIdTokenExpiry(claims);
  if (expiry == null) {
    return false;
  }
  final clock = (now ?? DateTime.now()).toUtc();
  return !expiry.isAfter(clock.subtract(leeway));
}

String expiredGoogleIdTokenMessage(Map<String, dynamic> claims) {
  final expiry = googleIdTokenExpiry(claims);
  return 'Google returned an expired ID token '
      '(exp=${expiry?.toIso8601String() ?? '?'}). Turn on automatic date and '
      'time, force-stop the app, and try again.';
}

void assertGoogleIdTokenAudience(
  String idToken, {
  required String expectedAudience,
}) {
  if (expectedAudience.isEmpty) {
    return;
  }
  final audiences = audienceFromClaims(decodeJwtPayload(idToken));
  if (!audiences.contains(expectedAudience)) {
    throw StateError(
      'Google ID token audience does not match GOOGLE_SERVER_CLIENT_ID. Use '
      'the Web OAuth client ID in both places, not the Android client ID.',
    );
  }
}

List<String> audienceFromClaims(Map<String, dynamic> claims) {
  final aud = claims['aud'];
  return <String>[
    if (aud is String) aud,
    if (aud is List) ...aud.whereType<String>(),
  ];
}

String userFacingGoogleAuthMessage(
  AuthException error, {
  Map<String, dynamic>? claims,
}) {
  final lower = error.message.toLowerCase();
  if (lower.contains('bad id token')) {
    if (claims != null && isGoogleIdTokenExpired(claims)) {
      return expiredGoogleIdTokenMessage(claims);
    }
    return 'Google ID token was rejected. Confirm the Web client ID matches '
        'Supabase Auth → Google → Client IDs, and turn Skip nonce check on.';
  }
  if (lower.contains('unacceptable audience')) {
    return 'Supabase rejected the Google ID token audience. Add the Web '
        'OAuth client ID to Supabase Auth → Google → Client IDs.';
  }
  if (lower.contains('nonce')) {
    return 'Google ID token nonce check failed. Turn Skip nonce check on '
        'under Supabase Auth → Providers → Google.';
  }
  return error.message;
}
