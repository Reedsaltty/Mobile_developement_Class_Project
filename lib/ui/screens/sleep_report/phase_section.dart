import 'dart:math';

import 'package:flutter/material.dart';

import '../../../model/phase_segment.dart';
import '../../../model/sleep_metrics.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';

String phaseName(SleepPhase phase) {
  switch (phase) {
    case SleepPhase.awake:
      return 'Awake';
    case SleepPhase.light:
      return 'Light';
    case SleepPhase.deep:
      return 'Deep';
    case SleepPhase.rem:
      return 'REM';
  }
}

Color phaseColor(SleepPhase phase) {
  switch (phase) {
    case SleepPhase.awake:
      return AppColors.phaseAwake;
    case SleepPhase.light:
      return AppColors.phaseLight;
    case SleepPhase.deep:
      return AppColors.phaseDeep;
    case SleepPhase.rem:
      return AppColors.phaseRem;
  }
}

// Whole percents that still add up to 100. Rounding each one alone can give 101
Map<SleepPhase, int> wholeShares(Map<SleepPhase, double> shares) {
  final double rem = shares[SleepPhase.rem] ?? 0;
  final double light = shares[SleepPhase.light] ?? 0;
  final double deep = shares[SleepPhase.deep] ?? 0;
  final int total = (rem + light + deep).round();
  return {
    SleepPhase.rem: rem.round(),
    SleepPhase.light: light.round(),
    SleepPhase.deep: max(0, total - rem.round() - light.round()),
  };
}

// One bar for each phase of a night. The longest phase fills the width
class PhaseTotals extends StatelessWidget {
  final SleepMetrics metrics;

  const PhaseTotals({super.key, required this.metrics});

  // The order never changes, so nights are easy to compare
  static const List<SleepPhase> order = [
    SleepPhase.light,
    SleepPhase.rem,
    SleepPhase.deep,
    SleepPhase.awake,
  ];

  Duration lengthOf(SleepPhase phase) {
    if (phase == SleepPhase.awake) {
      return metrics.timeInBed - metrics.totalSleep;
    }
    return metrics.totalSleep * (metrics.phaseShare(phase) / 100);
  }

  String noteOf(SleepPhase phase) {
    if (phase != SleepPhase.awake) {
      return '${wholeShares(metrics.phaseShares)[phase]}% of sleep';
    }
    switch (metrics.awakenings) {
      case 0:
        return 'before falling asleep';
      case 1:
        return 'woke once';
      default:
        return 'woke ${metrics.awakenings} times';
    }
  }

  @override
  Widget build(BuildContext context) {
    int longest = 1; // not 0, to divide safely
    for (final phase in order) {
      if (lengthOf(phase).inSeconds > longest) {
        longest = lengthOf(phase).inSeconds;
      }
    }

    return Column(
      spacing: 16,
      children: [
        for (final phase in order)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(phaseName(phase)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      noteOf(phase),
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 74),
                    child: Text(
                      shortLengthText(lengthOf(phase)),
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              FractionallySizedBox(
                // At least 1%, so a short phase is still visible
                widthFactor: (lengthOf(phase).inSeconds / longest).clamp(
                  0.01,
                  1.0,
                ),
                child: Container(
                  height: 16,
                  decoration: BoxDecoration(
                    color: phaseColor(phase),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

// One bar split into the sleep phases, with a legend under it
class PhaseShareBar extends StatelessWidget {
  final Map<SleepPhase, double> shares; // percent of the sleep

  const PhaseShareBar({super.key, required this.shares});

  static const List<SleepPhase> order = [
    SleepPhase.rem,
    SleepPhase.light,
    SleepPhase.deep,
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Row(
            children: [
              for (final phase in order)
                Expanded(
                  flex: ((shares[phase] ?? 0) * 10).round(),
                  child: Container(height: 22, color: phaseColor(phase)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final phase in order)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LegendItem(color: phaseColor(phase), label: phaseName(phase)),
                  Text(
                    '${wholeShares(shares)[phase]}%',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

// A small colored box and what the color means
class LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const LegendItem({super.key, required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
        ),
      ],
    );
  }
}
