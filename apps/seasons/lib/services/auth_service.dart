import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../config/firebase_config.dart';

const List<String> kGoogleSignInScopes = <String>['openid', 'email', 'profile'];
const Duration kGoogleIdTokenExpiryLeeway = Duration(seconds: 60);

class AuthService {
  AuthService({
    FirebaseAuth? auth,
    GoogleSignIn? googleSignIn,
  })  : _auth = auth,
        _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final FirebaseAuth? _auth;
  final GoogleSignIn _googleSignIn;
  Future<void>? _googleInit;

  FirebaseAuth get _firebaseAuth => _auth ?? FirebaseAuth.instance;

  Future<void> _ensureGoogleInitialized() {
    final serverClientId = FirebaseConfig.googleServerClientId.trim();
    if (serverClientId.isEmpty || serverClientId.startsWith('YOUR_WEB_CLIENT_ID')) {
      throw StateError(FirebaseConfig.missingProjectMessage);
    }
    return _googleInit ??= _googleSignIn.initialize(
      serverClientId: serverClientId,
    );
  }

  Future<void> signInWithGoogle() async {
    if (!FirebaseConfig.isConfigured) {
      throw StateError(FirebaseConfig.missingProjectMessage);
    }
    await _ensureGoogleInitialized();

    if (_firebaseAuth.currentUser != null) {
      await _firebaseAuth.signOut();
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
      expectedAudience: FirebaseConfig.googleServerClientId.trim(),
    );

    try {
      await _firebaseAuth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      );
    } on FirebaseAuthException catch (error) {
      if (isGoogleIdTokenExpired(claims)) {
        throw StateError(expiredGoogleIdTokenMessage(claims));
      }
      throw StateError(userFacingFirebaseAuthMessage(error));
    }
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    if (FirebaseConfig.hasGoogleClient) {
      try {
        await _ensureGoogleInitialized();
        await _googleSignIn.signOut();
      } catch (_) {
        // The Firebase session is already gone.
      }
    }
  }

  String _requireIdToken(GoogleSignInAccount account) {
    final idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw StateError(
        'Google Sign-In returned no ID token. GOOGLE_SERVER_CLIENT_ID must be '
        'the Web client id from Firebase Authentication → Google, not the '
        'Android client id.',
      );
    }
    return idToken;
  }
}

Map<String, dynamic> decodeJwtPayload(String jwt) {
  final parts = jwt.split('.');
  if (parts.length != 3) {
    throw StateError(
      'Google Sign-In returned a non-JWT ID token. Use the Web client id '
      'as GOOGLE_SERVER_CLIENT_ID, not the Android client id.',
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
      'the Web client id from Firebase Authentication → Google, not the '
      'Android client id.',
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

String userFacingFirebaseAuthMessage(FirebaseAuthException error) {
  switch (error.code) {
    case 'network-request-failed':
      return 'Could not reach Google. Try again.';
    case 'invalid-credential':
    case 'invalid-id-token':
      return 'Google sign-in was rejected. GOOGLE_SERVER_CLIENT_ID must be '
          'the Web client id from Firebase Authentication → Google.';
    default:
      final message = error.message?.trim();
      if (message == null || message.isEmpty) {
        return 'Sign-in failed. Try again.';
      }
      return message;
  }
}
