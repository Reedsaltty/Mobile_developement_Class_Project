import 'package:flutter/material.dart';

import '../../../model/SleepReport.dart';
import '../../../model/SleepSession.dart';
import '../../../model/sleep_metrics.dart';
import '../../../model/sleep_night.dart';
import '../../utils/format.dart';
import '../../widgets/message_banner.dart';
import '../../widgets/title_card.dart';
import 'phase_section.dart';
import 'report_header.dart';
import 'sound_section.dart';
import 'stat_list.dart';

class DayReport extends StatelessWidget {
  final Sleepsession session;
  final Sleepreport report;
  final SleepNight night; // the session and others of the same night

  const DayReport({
    super.key,
    required this.session,
    required this.report,
    required this.night,
  });

  // 3 awakenings, 1 from noise: "3 (1 from noise)"
  String awakeningsText(SleepMetrics metrics) {
    if (metrics.noiseAwakenings == 0) {
      return '${metrics.awakenings}';
    }
    return '${metrics.awakenings} (${metrics.noiseAwakenings} from noise)';
  }

  @override
  Widget build(BuildContext context) {
    final metrics = session.metrics; // null: not analysed
    final sounds = report.soundSummary; // null: recording was off
    final tip = report.tip;
    final quality = report.perceivedQuality;

    return Column(
      spacing: 16,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReportHeader(
          value: shortLengthText(report.duration),
          caption:
              '${report.rating}% of your '
              '${lengthText(session.goal.targetGoal)} goal',
          score: metrics?.score,
          scoreLabel: 'Sleep score',
        ),
        if (report.forgotToStop)
          const MessageBanner(
            icon: Icons.schedule,
            message:
                'Did you forget to stop? This session ran for over 16 hours.',
          ),
        if (metrics != null)
          TitleCard(
            title: 'Time in each phase',
            child: PhaseTotals(metrics: metrics),
          )
        else
          const MessageBanner(
            icon: Icons.bar_chart,
            message:
                'This night is not analysed, so it has no score or phases.',
          ),
        if (tip != null) MessageBanner(icon: Icons.error_outline, message: tip),
        TitleCard(
          title: 'The night in detail',
          child: StatList(
            stats: {
              if (metrics != null) ...{
                'Time asleep': shortLengthText(metrics.totalSleep),
                'Time to fall asleep': shortLengthText(metrics.latency),
                'Sleep efficiency': '${metrics.efficiency.round()}%',
                'Awakenings': awakeningsText(metrics),
                'Sleep cycles': '${metrics.cycles}',
                if (session.recordSound)
                  'Snoring': '${metrics.snoringShare.round()}% of sleep',
              },
              if (night.sessions.length > 1)
                'Whole night':
                    '${shortLengthText(night.duration)} '
                    'in ${night.sessions.length} sessions',
              'Sleep debt': report.nightDebt == Duration.zero
                  ? 'None'
                  : shortLengthText(report.nightDebt),
              if (session.touchesGoalHours) ...{
                'Bedtime': gapText(report.bedtimeGap),
                'Wake up': gapText(report.wakeupGap),
              },
              'Your rating': quality == null ? 'Not rated' : '$quality of 5',
            },
          ),
        ),
        if (sounds != null)
          SoundSection(summary: sounds)
        else
          const MessageBanner(
            icon: Icons.mic_off,
            message: 'Sound recording was off, so there is no sound summary.',
          ),
      ],
    );
  }
}
