import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:realtime_check_in/src/models/location_model.dart';
import 'package:realtime_check_in/src/utils/geo.dart';

final checkInServiceProvider = Provider((ref) => CheckInService(ref));

class CheckInService {
  final Ref ref;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  StreamSubscription<Position>? _positionSub;
  Timer? _heartbeatTimer;

  CheckInService(this.ref);

  /// Create or overwrite the single active check-in point
  Future<void> createCheckInPoint(LocationModel lm) async {
    final docRef = _firestore.collection('meta').doc('active_checkin_point');
    await docRef.set(lm.toMap());
  }

  /// Watch the active check-in point (null if none)
  Stream<LocationModel?> watchActivePoint() {
    final docRef = _firestore.collection('meta').doc('active_checkin_point');
    return docRef.snapshots().map((snap) {
      if (!snap.exists) return null;
      return LocationModel.fromDoc(snap);
    });
  }

  /// Attempt to check in userId (must be authenticated uid)
  Future<bool> tryCheckIn(String userId) async {
    final activeSnap = await _firestore.collection('meta').doc('active_checkin_point').get();
    if (!activeSnap.exists) return false;
    final lm = LocationModel.fromDoc(activeSnap);

    final pos = await _getCurrentPosition();
    final meters = distanceMeters(lm.lat, lm.lng, pos.latitude, pos.longitude);
    if (meters <= lm.radiusMeters) {
      final doc = _firestore
          .collection('meta')
          .doc('active_checkin_point')
          .collection('active_checkins')
          .doc(userId);
      await doc.set({
        'userId': userId,
        'lastSeenAt': FieldValue.serverTimestamp(),
        'lat': pos.latitude,
        'lng': pos.longitude,
      });

      _startHeartbeat(userId);
      _startPositionListener(userId, lm);
      return true;
    }
    return false;
  }

  Future<Position> _getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('PPPPPPP Location services are disabled.');
    }
    LocationPermission permission = await Geolocator.checkPermission();
    print("PPPPPPPP $permission");
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permission denied.');
      }
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied.');
    }
    return await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.best);
  }

  void _startHeartbeat(String userId) {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 25), (_) async {
      final doc = _firestore
          .collection('meta')
          .doc('active_checkin_point')
          .collection('active_checkins')
          .doc(userId);
      try {
        await doc.update({'lastSeenAt': FieldValue.serverTimestamp()});
      } catch (e) {
        // if doc deleted, cancel heartbeat
        _heartbeatTimer?.cancel();
      }
    });
  }

  void _startPositionListener(String userId, LocationModel lm) {
    _positionSub?.cancel();
    _positionSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(distanceFilter: 10),
    ).listen((pos) async {
      final meters = distanceMeters(lm.lat, lm.lng, pos.latitude, pos.longitude);
      final collDoc = _firestore
          .collection('meta')
          .doc('active_checkin_point')
          .collection('active_checkins')
          .doc(userId);
      if (meters > lm.radiusMeters) {
        await checkout(userId);
      } else {
        try {
          await collDoc.update({
            'lat': pos.latitude,
            'lng': pos.longitude,
            'lastSeenAt': FieldValue.serverTimestamp(),
          });
        } catch (e) {
          // ignore failures (doc could be removed)
          debugPrint("Error updating user position: $e");
        }
      }
    });
  }

  Future<void> checkout(String userId) async {
    _heartbeatTimer?.cancel();
    _positionSub?.cancel();
    final doc = _firestore
        .collection('meta')
        .doc('active_checkin_point')
        .collection('active_checkins')
        .doc(userId);
    try {
      await doc.delete();
      print("Checked Out");
    } catch (e) {
      // ignore if already deleted
      debugPrint("Error deleting user : $e");
    }
  }

  /// Live count: consider as live if lastSeenAt within last 40s
  Stream<int> liveCountStream() {
    final coll = _firestore.collection('meta').doc('active_checkin_point').collection('active_checkins');
    return coll.snapshots().map((snap) {
      final cutoff = DateTime.now().subtract(const Duration(seconds: 40));
      int live = 0;
      for (final doc in snap.docs) {
        final data = doc.data();
        final ts = data['lastSeenAt'] as Timestamp?;
        if (ts != null) {
          if (ts.toDate().isAfter(cutoff)) live++;
        }
      }
      return live;
    });
  }

  void dispose() {
    _heartbeatTimer?.cancel();
    _positionSub?.cancel();
  }
}
