import 'package:cloud_firestore/cloud_firestore.dart';

class LocationModel {
  final String id;
  final double lat;
  final double lng;
  final int radiusMeters;
  final String ownerId;
  final Timestamp createdAt;

  LocationModel({
    required this.id,
    required this.lat,
    required this.lng,
    required this.radiusMeters,
    required this.ownerId,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'lat': lat,
    'lng': lng,
    'radiusMeters': radiusMeters,
    'ownerId': ownerId,
    'createdAt': createdAt,
  };

  factory LocationModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LocationModel(
      id: doc.id,
      lat: (data['lat'] as num).toDouble(),
      lng: (data['lng'] as num).toDouble(),
      radiusMeters: (data['radiusMeters'] as num).toInt(),
      ownerId: data['ownerId'] as String,
      createdAt: data['createdAt'] as Timestamp,
    );
  }
}
