import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class SegmentedControl extends StatelessWidget {
  final List<String> options; // the first option is number 1
  final Set<int> selected; // the numbers of the selected options
  final ValueChanged<int> onPressed;

  const SegmentedControl({
    super.key,
    required this.options,
    required this.selected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 6,
      children: [
        for (int number = 1; number <= options.length; number++)
          Expanded(
            child: Semantics(
              button: true,
              selected: selected.contains(number),
              child: GestureDetector(
                onTap: () => onPressed(number),
                child: Container(
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected.contains(number)
                        ? AppColors.accent
                        : AppColors.raised,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    options[number - 1],
                    style: TextStyle(
                      color: selected.contains(number)
                          ? AppColors.onAccent
                          : AppColors.text,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
