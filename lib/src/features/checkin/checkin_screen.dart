import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


class CheckInPage extends ConsumerWidget {
  const CheckInPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    return Scaffold(
      appBar: AppBar(title: const Text('Check-in')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // StreamBuilder<int>(
            //   stream: service.liveCountStream(),
            //   builder: (context, snap) {
            //     final count = snap.data ?? 0;
            //     return Padding(
            //       padding: const EdgeInsets.all(8.0),
            //       child: Text('Live check-ins: $count', style: Theme.of(context).textTheme.headline6),
            //     );
            //   },
            // ),
            const SizedBox(height: 12),
            // ElevatedButton(
            //   onPressed: () async {
            //     final user = auth.currentUser;
            //     if (user == null) {
            //       // quick anonymous sign-in
            //       await auth.signInAnonymously();
            //     }
            //     final ok = await service.tryCheckIn(auth.currentUser!.uid);
            //     final message = ok ? 'Checked in!' : 'You are not within range.';
            //     if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
            //   },
            //   child: const Text('Check In Now'),
            // ),
            const SizedBox(height: 8),
            // ElevatedButton(
            //   onPressed: () async {
            //     final user = auth.currentUser;
            //     if (user == null) {
            //       if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No user to check out.')));
            //       return;
            //     }
            //     await service.checkout(user.uid);
            //     if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Checked out')));
            //   },
            //   child: const Text('Manual Check Out'),
            // ),
            const SizedBox(height: 16),
            const Text('Note: counts update in real-time. Users auto-checkout when they leave radius.'),
          ],
        ),
      ),
    );
  }
}
