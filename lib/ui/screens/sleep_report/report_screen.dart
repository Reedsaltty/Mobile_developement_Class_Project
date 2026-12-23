import 'package:flutter/material.dart';

import '../../../model/SleepSession.dart';
import '../../../model/TrendSummary.dart';
import '../../../service/sleep_goal_service.dart';
import '../../../service/sleep_session_service.dart';
import '../../../service/sleep_trend_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/app_button.dart';
import 'day_report.dart';
import 'report_tabs.dart';
import 'trend_report.dart';

class ReportScreen extends StatefulWidget {
  final SleepGoalService goalService;
  final SleepSessionService sessionService;
  final SleepTrendService trendService;
  final DateTime now;
  final VoidCallback onTrackPressed; // opens the Sleep tab

  const ReportScreen({
    super.key,
    required this.goalService,
    required this.sessionService,
    required this.trendService,
    required this.now,
    required this.onTrackPressed,
  });

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  ReportTab tab = ReportTab.day;
  int page = 0; // 0: the newest night, week or month. 1: the one before
  int savedSessions = 0;

  @override
  void initState() {
    super.initState();
    savedSessions = widget.sessionService.history.length;
  }

  @override
  void didUpdateWidget(ReportScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Pages count back from the newest session, so a new one moves them all.
    // Show the new night instead of a different old one
    final int count = widget.sessionService.history.length;
    if (count != savedSessions) {
      savedSessions = count;
      page = 0;
    }
  }

  void onTabPressed(ReportTab newTab) {
    setState(() {
      tab = newTab;
      page = 0;
    });
  }

  void onPageChanged(int change) {
    setState(() {
      page = page + change;
    });
  }

  // Opens the day report of a night in the week or month
  void onNightPressed(Sleepsession session) {
    final history = widget.sessionService.history;
    setState(() {
      tab = ReportTab.day;
      page = history.length - 1 - history.indexOf(session);
    });
  }

  DateTime get yesterday =>
      DateTime(widget.now.year, widget.now.month, widget.now.day - 1);

  DateTime daysBefore(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day - days);

  // The session on this page, or null when there is none
  Sleepsession? get daySession {
    final history = widget.sessionService.history;
    return page < history.length ? history[history.length - 1 - page] : null;
  }

  // The night on this page of the day report
  DateTime get dayNight {
    final session = daySession;
    if (session != null) {
      return SleepTrendService.nightOf(session.startTime);
    }
    final history = widget.sessionService.history;
    if (history.isEmpty) {
      return daysBefore(yesterday, page);
    }
    // Pages after the oldest session go back one date at a time
    final oldest = SleepTrendService.nightOf(history.first.startTime);
    return daysBefore(oldest, page - (history.length - 1));
  }

  // The last night on this page of the week or month report
  DateTime lastNightOf(TrendPeriod period) {
    final history = widget.sessionService.history;
    final newest = history.isEmpty
        ? yesterday
        : SleepTrendService.nightOf(history.last.startTime);
    return daysBefore(newest, page * period.days);
  }

  @override
  Widget build(BuildContext context) {
    final TrendPeriod? period = tab.period; // null: the day report
    final String title;
    final Widget? report; // null: nothing is saved here

    if (period == null) {
      final session = daySession;
      final night = dayNight;
      title = night == yesterday
          ? 'Last night, ${dayText(night)}'
          : longDayText(night);
      report = session == null
          ? null
          : DayReport(
              session: session,
              report: widget.sessionService.buildReport(session),
              night: widget.sessionService.nightFor(session),
            );
    } else {
      final history = widget.sessionService.history;
      final lastNight = lastNightOf(period);
      final firstNight = daysBefore(lastNight, period.days - 1);
      final sessions = widget.trendService.sessionsUntil(
        history,
        period,
        lastNight,
      );
      title = '${dayText(firstNight)} to ${dayText(lastNight)}';
      report = sessions.isEmpty
          ? null
          : TrendReport(
              period: period,
              firstNight: firstNight,
              nights: widget.trendService.nightsOf(sessions),
              summary: widget.trendService.averageUntil(
                history,
                period,
                lastNight,
              ),
              debt: widget.trendService.debtUntil(history, period, lastNight),
              goal: widget.goalService.currentGoal,
              onNightPressed: onNightPressed,
            );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Report',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              key: ValueKey('$tab $page'), // a new page starts at the top
              padding: const EdgeInsets.all(20),
              children: [
                ReportTabs(selected: tab, onPressed: onTabPressed),
                const SizedBox(height: 16),
                Row(
                  children: [
                    IconButton(
                      onPressed: () => onPageChanged(1),
                      icon: const Icon(Icons.chevron_left),
                      tooltip: 'Earlier',
                    ),
                    Expanded(
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                    IconButton(
                      onPressed: page == 0 ? null : () => onPageChanged(-1),
                      icon: const Icon(Icons.chevron_right),
                      tooltip: 'Later',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                report ?? const _EmptyReport(),
              ],
            ),
          ),
          if (report == null)
            Padding(
              padding: const EdgeInsets.all(20),
              child: AppButton(
                label: 'Track tonight',
                onPressed: widget.onTrackPressed,
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyReport extends StatelessWidget {
  const _EmptyReport();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 56, horizontal: 12),
      child: Column(
        spacing: 14,
        children: [
          Icon(Icons.bedtime_outlined, size: 56, color: AppColors.accent),
          Text(
            'No sleep saved here yet',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          Text(
            'Track a night and it shows up in this report.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
