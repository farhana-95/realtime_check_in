import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


class CheckInScreen extends ConsumerWidget {
  const CheckInScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    return Scaffold(
      appBar: AppBar(title: const Text('Check-in')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {},
              child: const Text('Check In Now'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: ()  {},
              child: const Text('Manual Check Out'),
            ),
            const SizedBox(height: 16),
            const Text('Note: counts update in real-time. Users auto-checkout when they leave radius.'),
          ],
        ),
      ),
    );
  }
}
