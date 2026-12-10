import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'config/firebase_config.dart';
import 'models/diary.dart';
import 'screens/clinic_code_screen.dart';
import 'screens/home_shell.dart';
import 'screens/welcome_screen.dart';
import 'services/auth_service.dart';
import 'services/diary_repository.dart';
import 'theme/seasons_colors.dart';
import 'theme/seasons_theme.dart';
import 'time/hk_calendar.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Object? initError;
  if (FirebaseConfig.isConfigured) {
    try {
      await Firebase.initializeApp(options: FirebaseConfig.options);
    } catch (error) {
      initError = error;
    }
  }
  runApp(SeasonsApp(initError: initError));
}

class SeasonsApp extends StatelessWidget {
  const SeasonsApp({super.key, this.initError});

  final Object? initError;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Seasons',
      debugShowCheckedModeBanner: false,
      theme: seasonsTheme(),
      home: SessionGate(initError: initError),
    );
  }
}

class SessionGate extends StatelessWidget {
  const SessionGate({super.key, this.initError});

  final Object? initError;

  @override
  Widget build(BuildContext context) {
    if (!FirebaseConfig.isConfigured) {
      return const WelcomeGate(
        blockedMessage: FirebaseConfig.missingProjectMessage,
      );
    }
    if (initError != null) {
      return WelcomeGate(blockedMessage: readableError(initError!));
    }
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: SeasonsColors.cream,
            body: Center(
              child: CircularProgressIndicator(color: SeasonsColors.plum),
            ),
          );
        }
        final user = snapshot.data;
        if (user == null) {
          return const WelcomeGate();
        }
        return EnrolledGate(key: ValueKey(user.uid), user: user);
      },
    );
  }
}

class WelcomeGate extends StatefulWidget {
  const WelcomeGate({super.key, this.blockedMessage});

  final String? blockedMessage;

  @override
  State<WelcomeGate> createState() => _WelcomeGateState();
}

class _WelcomeGateState extends State<WelcomeGate> {
  final AuthService _auth = AuthService();
  bool _busy = false;
  String? _error;

  Future<void> _signIn() async {
    if (widget.blockedMessage != null) {
      setState(() => _error = widget.blockedMessage);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _auth.signInWithGoogle();
    } catch (error) {
      if (mounted) {
        setState(() => _error = readableError(error));
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WelcomeScreen(
      busy: _busy,
      error: _error,
      onGoogle: _signIn,
    );
  }
}

class EnrolledGate extends StatefulWidget {
  const EnrolledGate({super.key, required this.user});

  final User user;

  @override
  State<EnrolledGate> createState() => _EnrolledGateState();
}

class _EnrolledGateState extends State<EnrolledGate> {
  final DiaryRepository _repo = DiaryRepository();
  final AuthService _auth = AuthService();
  bool _loading = true;
  bool _busy = false;
  String? _error;
  Clinic? _pending;
  Clinic? _clinic;
  PatientProfile? _profile;
  final Map<String, CheckIn> _checkIns = {};

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await _repo.upsertProfile(widget.user);
      final profile = await _repo.profileFor(widget.user);
      final clinic = await _repo.activeClinic();
      if (clinic != null) {
        await _replaceDiary();
      }
      if (!mounted) {
        return;
      }
      setState(() {
        _profile = profile;
        _clinic = clinic;
        _pending = null;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = readableError(error);
        _loading = false;
      });
    }
  }

  Future<void> _replaceDiary() async {
    final today = hkToday();
    final trendStart = today.subtract(const Duration(days: 29));
    final monthStart = DateTime.utc(today.year, today.month);
    final start = trendStart.isBefore(monthStart) ? trendStart : monthStart;
    final rows = await _repo.checkInsBetween(start, today);
    _checkIns
      ..clear()
      ..addEntries([
        for (final row in rows) MapEntry(isoDate(row.logDate), row),
      ]);
  }

  Future<void> _ensureMonth(DateTime month) async {
    final start = DateTime.utc(month.year, month.month);
    final end = DateTime.utc(month.year, month.month + 1, 0);
    try {
      final rows = await _repo.checkInsBetween(start, end);
      if (!mounted) {
        return;
      }
      setState(() {
        for (final row in rows) {
          _checkIns[isoDate(row.logDate)] = row;
        }
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _error = readableError(error));
    }
  }

  Future<String?> _lookup(String code) async {
    setState(() => _busy = true);
    try {
      final clinic = await _repo.clinicForCode(code);
      if (!mounted) {
        return null;
      }
      if (clinic == null) {
        return unknownClinicCodeMessage;
      }
      setState(() => _pending = clinic);
      return null;
    } catch (error) {
      return readableError(error);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _join() async {
    final clinic = _pending;
    if (clinic == null || _busy) {
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _repo.joinClinic(clinic);
      await _replaceDiary();
      if (!mounted) {
        return;
      }
      setState(() {
        _clinic = clinic;
        _pending = null;
        _busy = false;
      });
    } catch (error) {
      try {
        final existing = await _repo.activeClinic();
        if (existing != null) {
          await _replaceDiary();
          if (!mounted) {
            return;
          }
          setState(() {
            _clinic = existing;
            _pending = null;
            _busy = false;
          });
          return;
        }
      } catch (_) {
        // Fall through to the original error.
      }
      if (!mounted) {
        return;
      }
      setState(() {
        _error = readableError(error);
        _busy = false;
      });
    }
  }

  Future<String?> _save(CheckIn draft) async {
    try {
      await _repo.saveCheckIn(draft);
      if (mounted) {
        setState(() => _checkIns[isoDate(draft.logDate)] = draft);
      }
      return null;
    } catch (error) {
      return readableError(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: SeasonsColors.cream,
        body: Center(child: CircularProgressIndicator(color: SeasonsColors.plum)),
      );
    }
    if (_clinic == null && _profile == null) {
      return Scaffold(
        backgroundColor: SeasonsColors.cream,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _error ?? 'The diary could not be opened.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    color: SeasonsColors.plum,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _bootstrap,
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final clinic = _clinic;
    final profile = _profile;
    if (clinic != null && profile != null) {
      return HomeShell(
        today: hkToday(),
        clinic: clinic,
        profile: profile,
        checkIns: _checkIns,
        onSave: _save,
        onMonth: _ensureMonth,
        onSignOut: _auth.signOut,
      );
    }
    final pending = _pending;
    if (pending != null) {
      return ConfirmClinicScreen(
        clinic: pending,
        busy: _busy,
        error: _error,
        onJoin: _join,
        onDifferentCode: () => setState(() {
          _pending = null;
          _error = null;
        }),
      );
    }
    return ClinicCodeScreen(busy: _busy, onContinue: _lookup);
  }
}
