import 'package:flutter/material.dart';

import '../models/diary.dart';
import '../services/diary_repository.dart';
import '../theme/seasons_colors.dart';
import '../time/hk_calendar.dart';
import '../widgets/seasons_widgets.dart';
import 'account_screen.dart';
import 'history_screen.dart';
import 'report_screen.dart';
import 'today_screen.dart';
import 'trends_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.today,
    required this.clinic,
    required this.profile,
    required this.checkIns,
    required this.onSave,
    required this.onMonth,
    required this.onSignOut,
  });

  final DateTime today;
  final Clinic clinic;
  final PatientProfile profile;
  final Map<String, CheckIn> checkIns;
  final Future<String?> Function(CheckIn draft) onSave;
  final ValueChanged<DateTime> onMonth;
  final VoidCallback onSignOut;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  SeasonsTab _tab = SeasonsTab.today;

  void _openReport() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ReportScreen(
          patientName: widget.profile.name,
          clinicName: widget.clinic.name,
          today: widget.today,
          checkIns: widget.checkIns,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SeasonsColors.cream,
      body: Column(
        children: [
          Expanded(
            child: SafeArea(
              bottom: false,
              child: IndexedStack(
                index: _tab.index,
                children: [
                  TodayScreen(
                    today: widget.today,
                    saved: widget.checkIns[isoDate(widget.today)],
                    onSave: widget.onSave,
                  ),
                  HistoryScreen(
                    today: widget.today,
                    checkIns: widget.checkIns,
                    onOpenToday: () => setState(() => _tab = SeasonsTab.today),
                    onMonth: widget.onMonth,
                  ),
                  TrendsScreen(
                    today: widget.today,
                    checkIns: widget.checkIns,
                  ),
                  AccountScreen(
                    name: widget.profile.name,
                    email: widget.profile.email,
                    clinicName: widget.clinic.name,
                    onReport: _openReport,
                    onSignOut: widget.onSignOut,
                  ),
                ],
              ),
            ),
          ),
          SeasonsTabBar(
            current: _tab,
            onSelected: (tab) => setState(() => _tab = tab),
          ),
        ],
      ),
    );
  }
}
