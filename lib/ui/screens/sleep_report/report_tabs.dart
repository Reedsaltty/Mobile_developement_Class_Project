import 'package:flutter/material.dart';

import '../../../model/TrendSummary.dart';
import '../../theme/app_theme.dart';

enum ReportTab {
  day('Day', null),
  week('Week', TrendPeriod.week),
  month('Month', TrendPeriod.month);

  final String label;
  final TrendPeriod? period; // null: one night

  const ReportTab(this.label, this.period);
}

class ReportTabs extends StatelessWidget {
  final ReportTab selected;
  final ValueChanged<ReportTab> onPressed;

  const ReportTabs({
    super.key,
    required this.selected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            for (final tab in ReportTab.values)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: tab == selected,
                  child: Material(
                    color: tab == selected
                        ? AppColors.accent
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => onPressed(tab),
                      child: Container(
                        height: 44,
                        alignment: Alignment.center,
                        child: Text(
                          tab.label,
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: tab == selected
                                ? AppColors.onAccent
                                : AppColors.muted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
