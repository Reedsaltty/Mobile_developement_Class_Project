import 'package:flutter/material.dart';

import '../../../model/Reminder.dart';
import '../../../service/reminder_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/app_button.dart';
import '../../widgets/input_row.dart';
import '../../widgets/message_banner.dart';
import '../../widgets/segmented_control.dart';
import '../../widgets/title_card.dart';
import '../../widgets/toggle_row.dart';

class BedtimeReminderScreen extends StatefulWidget {
  final Reminder? reminder; // null: no reminder saved yet
  final Duration bedtime;
  final int minutesBefore;

  const BedtimeReminderScreen({
    super.key,
    required this.reminder,
    required this.bedtime,
    required this.minutesBefore,
  });

  @override
  State<BedtimeReminderScreen> createState() => _BedtimeReminderScreenState();
}

class _BedtimeReminderScreenState extends State<BedtimeReminderScreen> {
  bool isEnabled = false;
  int minutesBefore = 0; // 15 minutes to 4 hours
  Set<int> repeatDays = {}; // 1 is Monday, 7 is Sunday

  @override
  void initState() {
    super.initState();
    final Reminder? reminder = widget.reminder;
    minutesBefore = widget.minutesBefore; // the suggestion if none is saved

    // Start with the saved reminder
    if (reminder != null) {
      isEnabled = reminder.enabled;
      repeatDays = Set.of(reminder.repeatDays); // a copy we can change
    }
  }

  void onEnabledChanged(bool value) {
    setState(() {
      isEnabled = value;
    });
  }

  void onBeforeChanged(int change) {
    final int newMinutes = minutesBefore + change;

    if (newMinutes >= 15 && newMinutes <= ReminderService.maxMinutesBefore) {
      setState(() {
        minutesBefore = newMinutes;
      });
    }
  }

  void onDayPressed(int day) {
    setState(() {
      if (repeatDays.contains(day)) {
        repeatDays.remove(day);
      } else {
        repeatDays.add(day);
      }
    });
  }

  void onSavePressed() {
    Navigator.pop(
      context,
      Reminder(
        reminderTime(widget.bedtime, minutesBefore),
        repeatDays,
        isEnabled,
      ),
    );
  }

  String get message {
    final String time = clockText(reminderTime(widget.bedtime, minutesBefore));
    if (repeatDays.isEmpty) {
      return 'Reminds you at $time, once.';
    }
    return 'Reminds you at $time.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Reminder',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  ToggleRow(
                    icon: Icons.notifications_none,
                    label: 'Bedtime reminder',
                    value: isEnabled,
                    onChanged: onEnabledChanged,
                  ),
                  const SizedBox(height: 16),
                  if (isEnabled)
                    Column(
                      children: [
                        InputRow(
                          label: 'Before bedtime',
                          value: lengthText(Duration(minutes: minutesBefore)),
                          onLess: () => onBeforeChanged(-15),
                          onMore: () => onBeforeChanged(15),
                        ),
                        const SizedBox(height: 16),
                        TitleCard(
                          title: 'Repeat',
                          child: SegmentedControl(
                            options: const [
                              'M',
                              'Tu',
                              'W',
                              'Th',
                              'F',
                              'Sa',
                              'Su',
                            ],
                            selected: repeatDays,
                            onPressed: onDayPressed,
                          ),
                        ),
                        const SizedBox(height: 16),
                        MessageBanner(
                          icon: Icons.notifications_none,
                          message: message,
                        ),
                        const SizedBox(height: 16),
                        const MessageBanner(
                          icon: Icons.notifications_off_outlined,
                          message:
                              'This app cannot send notifications yet. Your '
                              'reminder is saved, but it cannot ring.',
                        ),
                      ],
                    )
                  else
                    const Text(
                      "You won't get a bedtime reminder.",
                      style: TextStyle(color: AppColors.muted),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: AppButton(
                label: 'Save reminder',
                onPressed: onSavePressed,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
