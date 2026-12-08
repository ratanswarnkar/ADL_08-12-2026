import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:flutter/material.dart';

class EventPage extends StatelessWidget {
  const EventPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AppText(
        "Event Screen",
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
