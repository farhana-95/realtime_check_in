// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:uuid/uuid.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:realtime_check_in/src/models/location_model.dart';
// import 'package:realtime_check_in/src/features/checkin/checkin_service.dart';
// import 'package:realtime_check_in/src/features/auth/auth_service.dart';
// import 'dart:async';
// import 'package:flutter_map/flutter_map.dart';
// import 'package:latlong2/latlong.dart';

// class MapScreen extends ConsumerStatefulWidget {
//   const MapScreen({super.key});
//
//   @override
//   ConsumerState<MapScreen> createState() => _MapScreenState();
// }
//
// class _MapScreenState extends ConsumerState<MapScreen> {
//   LatLng? _pin;
//   int _radius = 50;
//   bool _creating = false;
//
//   void _onMapTap(TapPosition tapPosition, LatLng latlng) {
//     setState(() => _pin = latlng);
//   }
//
//   Future<void> _createPoint() async {
//     final auth = ref.read(authServiceProvider);
//
//     // Auto-login test account
//     User? user = await auth.signInAnonymously();
//     if (user == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Failed to login test account')),
//       );
//       return;
//     }
//
//     setState(() => _creating = true);
//
//     try {
//       final cp = LocationModel(
//         id: const Uuid().v4(),
//         lat: _pin!.latitude,
//         lng: _pin!.longitude,
//         radiusMeters: _radius,
//         ownerId: user.uid,
//         createdAt: Timestamp.now(),
//       );
//
//       await ref.read(checkInServiceProvider).createCheckInPoint(cp);
//
//       if (!mounted) return;
//       ScaffoldMessenger.of(context)
//           .showSnackBar(const SnackBar(content: Text('Check-in point created')));
//     } catch (e) {
//       ScaffoldMessenger.of(context)
//           .showSnackBar(SnackBar(content: Text('Error: $e')));
//     } finally {
//       if (mounted) setState(() => _creating = false);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final markers = _pin == null
//         ? <Marker>[]
//         : [
//       Marker(
//         point: _pin!,
//         width: 40,
//         height: 40,
//         child: const Icon(Icons.location_pin, color: Colors.red, size: 40),
//       )
//     ];
//
//     final circles = _pin == null
//         ? <CircleMarker>[]
//         : [
//       CircleMarker(
//         point: _pin!,
//         color: Colors.blue.withOpacity(0.2),
//         borderStrokeWidth: 2,
//         borderColor: Colors.blue,
//         radius: _radius.toDouble(),
//       )
//     ];
//
//     return Scaffold(
//       appBar: AppBar(title: const Text('Create Check-in Point')),
//       body: Column(
//         children: [
//           Expanded(
//             child: FlutterMap(
//               options: MapOptions(
//                 initialCenter: LatLng(23.8103, 90.4125),
//                 initialZoom: 12,
//                 onTap: _onMapTap,
//               ),
//               children: [
//                 TileLayer(
//                   urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
//                   subdomains: const ['a', 'b', 'c'],
//                 ),
//                 CircleLayer(circles: circles),
//                 MarkerLayer(markers: markers),
//               ],
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(12.0),
//             child: Row(
//               children: [
//                 const Text('Radius (m): '),
//                 Expanded(
//                   child: Slider(
//                     value: _radius.toDouble(),
//                     min: 10,
//                     max: 1000,
//                     divisions: 99,
//                     onChanged: (v) => setState(() => _radius = v.toInt()),
//                   ),
//                 ),
//                 ElevatedButton(
//                   onPressed: _creating ? null : _createPoint,
//                   child: _creating
//                       ? const SizedBox(
//                     width: 16,
//                     height: 16,
//                     child: CircularProgressIndicator(strokeWidth: 2),
//                   )
//                       : const Text('Create'),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:uuid/uuid.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:realtime_check_in/src/models/location_model.dart';
import 'package:realtime_check_in/src/features/checkin/checkin_service.dart';
import 'package:realtime_check_in/src/features/auth/auth_service.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _CheckInMapScreenState();
}

class _CheckInMapScreenState extends ConsumerState<MapScreen> {
  LatLng? _pin;
  int _radius = 50;
  bool _creating = false;
  bool _joining = false;

  /// Ensures user is logged in anonymously
  Future<User?> _ensureUser() async {
    final auth = ref.read(authServiceProvider);
    User? user = auth.currentUser;

    user ??= await auth.signInAnonymously();
    if (user == null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Anonymous login failed')),
      );
    }
    return user;
  }

  /// Handles new check-in point
  Future<void> _createPoint() async {
    if (_pin == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a point on map')),
      );
      return;
    }

    final user = await _ensureUser();
    if (user == null) return;

    setState(() => _creating = true);
    try {
      final cp = LocationModel(
        id: const Uuid().v4(),
        lat: _pin!.latitude,
        lng: _pin!.longitude,
        radiusMeters: _radius,
        ownerId: user.uid,
        createdAt: Timestamp.now(),
      );

      await ref.read(checkInServiceProvider).createCheckInPoint(cp);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Check-in point created successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error creating point: $e')),
      );
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  /// Handles check-in
  Future<void> _joinCheckIn() async {
    final user = await _ensureUser();
    if (user == null) return;

    setState(() => _joining = true);
    try {
      final ok = await ref.read(checkInServiceProvider).tryCheckIn(user.uid);
      final message = ok ? 'Checked in successfully!' : 'You are not within range.';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Check-in failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _joining = false);
    }
  }

  /// Manual check-out
  Future<void> _checkout() async {
    final user = ref.read(authServiceProvider).currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No active user to check out')),
      );
      return;
    }

    try {
      await ref.read(checkInServiceProvider).checkout(user.uid);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Checked out successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final checkInService = ref.read(checkInServiceProvider);

    final markers = _pin == null
        ? <Marker>[]
        : [
      Marker(
        point: _pin!,
        width: 40,
        height: 40,
        child: const Icon(Icons.location_pin, color: Colors.red, size: 40),
      )
    ];

    final circles = _pin == null
        ? <CircleMarker>[]
        : [
      CircleMarker(
        point: _pin!,
        color: Colors.blue.withOpacity(0.2),
        borderStrokeWidth: 2,
        borderColor: Colors.blue,
        radius: _radius.toDouble(),
      )
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Check-in Map')),
      body: Column(
        children: [
          Expanded(
            child: FlutterMap(
              options: MapOptions(
                initialCenter: LatLng(23.8103, 90.4125),
                initialZoom: 12,
                onTap: (tap, latlng) => setState(() => _pin = latlng),
              ),
              children: [
                TileLayer(
                  urlTemplate:
                  'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                  subdomains: const ['a', 'b', 'c'],
                ),
                CircleLayer(circles: circles),
                MarkerLayer(markers: markers),
              ],
            ),
          ),
          _BottomPanel(
            radius: _radius,
            onRadiusChange: (v) => setState(() => _radius = v),
            onCreate: _creating ? null : _createPoint,
            onJoin: _joining ? null : _joinCheckIn,
            onCheckout: _checkout,
            isCreating: _creating,
            isJoining: _joining,
            countStream: checkInService.liveCountStream(),
          ),
        ],
      ),
    );
  }

}
class _BottomPanel extends StatelessWidget {
  final int radius;
  final ValueChanged<int> onRadiusChange;
  final VoidCallback? onCreate;
  final VoidCallback? onJoin;
  final VoidCallback? onCheckout;
  final bool isCreating;
  final bool isJoining;
  final Stream<int> countStream;

  const _BottomPanel({
    required this.radius,
    required this.onRadiusChange,
    required this.onCreate,
    required this.onJoin,
    required this.onCheckout,
    required this.isCreating,
    required this.isJoining,
    required this.countStream,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StreamBuilder<int>(
            stream: countStream,
            builder: (context, snapshot) {
              final count = snapshot.data ?? 0;
              return Text(
                'Live check-ins: $count',
                style: Theme.of(context).textTheme.titleLarge,
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text('Radius (m): '),
              Expanded(
                child: Slider(
                  value: radius.toDouble(),
                  min: 10,
                  max: 1000,
                  divisions: 99,
                  onChanged: (v) => onRadiusChange(v.toInt()),
                ),
              ),
              ElevatedButton(
                onPressed: onCreate,
                child: isCreating
                    ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Text('Create'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              ElevatedButton(
                onPressed: onJoin,
                child: isJoining
                    ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Text('Check In'),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: onCheckout,
                child: const Text('Check Out'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Note: Counts update live. Users auto-checkout when leaving the radius.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
