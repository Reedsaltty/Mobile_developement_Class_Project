import 'package:flutter/material.dart';

import '../../../model/SleepReport.dart';
import '../../../model/SleepSession.dart';
import '../../../service/sleep_analysis_service.dart';
import '../../../service/sleep_goal_service.dart';
import '../../../service/sleep_session_service.dart';
import '../../utils/format.dart';
import '../../widgets/app_button.dart';
import '../../widgets/big_readout.dart';
import '../../widgets/message_banner.dart';
import '../../widgets/metric_row.dart';
import '../sleep_session/sleep_rating_section.dart';
import '../sleep_session/sleep_session_screen.dart';

class HomeScreen extends StatefulWidget {
  final SleepGoalService goalService;
  final SleepSessionService sessionService;
  final SleepAnalysisService analysisService;
  final DateTime now; // AppShell sends a new one every second

  const HomeScreen({
    super.key,
    required this.goalService,
    required this.sessionService,
    required this.analysisService,
    required this.now,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isTooShort = false; // true: the last session was not saved

  void onStartPressed() {
    setState(() {
      widget.sessionService.startSession(DateTime.now());
      isTooShort = false;
    });
  }

  // The device clock was set back, so the session can not end now
  void onClockMovedBack(Sleepsession session) async {
    final bool? isDiscarded = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('The clock moved back'),
        content: Text(
          'This session started at ${clockText(timeOfDay(session.startTime))}, '
          'which is later than the time now. Keep tracking and end it later, '
          'or discard it.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep tracking'),
          ),
        ],
      ),
    );

    if (isDiscarded == true && mounted) {
      setState(() {
        // A session of 0 minutes is ended but not saved
        widget.sessionService.stopSession(session.startTime);
      });
    }
  }

  void onEndPressed(Sleepsession session) async {
    final DateTime now = DateTime.now();
    if (now.isBefore(session.startTime)) {
      onClockMovedBack(session);
      return;
    }

    // null: under 30 minutes, so the service did not save it
    final Sleepreport? report = widget.sessionService.stopSession(now);
    setState(() {
      isTooShort = report == null;
    });

    if (report != null) {
      await widget.analysisService.analyse(session);
      if (!mounted) return;

      final int? quality = await showModalBottomSheet<int>(
        context: context,
        isScrollControlled: true,
        builder: (context) => SleepRatingSection(
          sleptText: 'You slept ${lengthText(report.duration)}.',
        ),
      );

      if (quality != null) {
        widget.sessionService.ratePerceivedQuality(session, quality);
      }
    }
  }

  // The time left until the next bedtime
  Duration get untilBedtime {
    final Duration bedtime = widget.goalService.currentGoal.bedtime;
    final int seconds = bedtime.inSeconds - timeOfDay(widget.now).inSeconds;
    return Duration(seconds: seconds % 86400); // 86400 seconds in a day
  }

  @override
  Widget build(BuildContext context) {
    final Sleepsession? session = widget.sessionService.currentSession;
    if (session != null) {
      return SleepSessionScreen(
        session: session,
        now: widget.now,
        onEndPressed: () => onEndPressed(session),
      );
    }

    final goal = widget.goalService.currentGoal;
    final history = widget.sessionService.history;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Sleep',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (isTooShort)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: MessageBanner(
                      icon: Icons.error_outline,
                      message: 'That session was under 30 minutes, so it was not saved.',
                    ),
                  ),
                BigReadout(
                  caption: 'Until bedtime',
                  value: timerText(untilBedtime),
                  facts: [
                    FactTile(label: 'Bed', value: clockText(goal.bedtime)),
                    FactTile(label: 'Goal', value: lengthText(goal.targetGoal)),
                    FactTile(label: 'Wake', value: clockText(goal.waketime)),
                  ],
                ),
                const SizedBox(height: 16),
                const MetricRow(
                  icon: Icons.mic_off,
                  label: 'Sound recording is off',
                  value: 'This app cannot use the microphone yet',
                ),
                if (history.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: MetricRow(
                      icon: Icons.bar_chart,
                      label: 'Last sleep: ${lengthText(history.last.duration)}',
                      value: '${history.last.rating()}% of your goal',
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: AppButton(label: 'Start sleep', onPressed: onStartPressed),
          ),
        ],
      ),
    );
  }
}
