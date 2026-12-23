import 'package:flutter/material.dart';

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed; // null: the button is disabled

  const AppButton({super.key, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      width: double.infinity, // as wide as the screen
      child: FilledButton(onPressed: onPressed, child: Text(label, style: TextStyle(fontSize: 18 , fontWeight: FontWeight.bold),)),
    );
  }
}
