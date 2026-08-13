import 'package:json_annotation/json_annotation.dart';
import 'user_model.dart';

part 'ride_model.g.dart';

enum RideTier { economy, comfort, premium }
enum RideStatus {
  requested,        // Rider has sent request
  offersReceived,   // Drivers are submitting offers
  accepted,         // Rider accepted a driver's offer
  driverEnRoute,    // Driver is heading to pickup
  arrived,          // Driver arrived at pickup
  inProgress,       // Trip is ongoing
  completed,        // Trip finished
  cancelled,        // Trip was cancelled
  rated,            // Rating submitted
}

enum PaymentMethod { card, cash }

extension RideTierExtension on RideTier {
  String get name {
    switch (this) {
      case RideTier.economy:
        return 'Economy';
      case RideTier.comfort:
        return 'Comfort';
      case RideTier.premium:
        return 'Premium';
    }
  }
  
  String get description {
    switch (this) {
      case RideTier.economy:
        return 'Budget-friendly vehicles';
      case RideTier.comfort:
        return 'Mid-range comfortable cars';
      case RideTier.premium:
        return 'Luxury premium vehicles';
    }
  }
  
  double get fareMultiplier {
    switch (this) {
      case RideTier.economy:
        return 1.0;
      case RideTier.comfort:
        return 1.4;
      case RideTier.premium:
        return 2.0;
    }
  }
}

@JsonSerializable()
class RideModel {
  final String id;
  final String riderId;
  final String? driverId;
  final String? offerId;
  
  // Trip details
  final double pickupLat;
  final double pickupLng;
  final String pickupAddress;
  final double dropoffLat;
  final double dropoffLng;
  final String dropoffAddress;
  final double distanceKm;
  final int estimatedDurationMinutes;
  
  // Ride configuration
  final RideTier tier;
  final double proposedFare;
  final PaymentMethod paymentMethod;
  
  // Status tracking
  final RideStatus status;
  final DateTime createdAt;
  final DateTime? acceptedAt;
  final DateTime? driverArrivedAt;
  final DateTime? tripStartedAt;
  final DateTime? tripCompletedAt;
  final DateTime? cancelledAt;
  final String? cancellationReason;
  
  // Actual trip data
  final double? actualDistanceKm;
  final int? actualDurationMinutes;
  final double? finalFare;
  
  // Cancellation info
  final String? cancelledBy; // 'rider' or 'driver'
  
  RideModel({
    required this.id,
    required this.riderId,
    this.driverId,
    this.offerId,
    required this.pickupLat,
    required this.pickupLng,
    required this.pickupAddress,
    required this.dropoffLat,
    required this.dropoffLng,
    required this.dropoffAddress,
    required this.distanceKm,
    required this.estimatedDurationMinutes,
    required this.tier,
    required this.proposedFare,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    this.acceptedAt,
    this.driverArrivedAt,
    this.tripStartedAt,
    this.tripCompletedAt,
    this.cancelledAt,
    this.cancellationReason,
    this.actualDistanceKm,
    this.actualDurationMinutes,
    this.finalFare,
    this.cancelledBy,
  });
  
  factory RideModel.fromJson(Map<String, dynamic> json) => _$RideModelFromJson(json);
  Map<String, dynamic> toJson() => _$RideModelToJson(this);
  
  bool get isActive => status != RideStatus.completed && 
                       status != RideStatus.cancelled && 
                       status != RideStatus.rated;
  
  bool get canCancel => status == RideStatus.requested || 
                        status == RideStatus.offersReceived ||
                        status == RideStatus.accepted ||
                        status == RideStatus.driverEnRoute;
  
  RideModel copyWith({
    String? id,
    String? riderId,
    String? driverId,
    String? offerId,
    double? pickupLat,
    double? pickupLng,
    String? pickupAddress,
    double? dropoffLat,
    double? dropoffLng,
    String? dropoffAddress,
    double? distanceKm,
    int? estimatedDurationMinutes,
    RideTier? tier,
    double? proposedFare,
    PaymentMethod? paymentMethod,
    RideStatus? status,
    DateTime? createdAt,
    DateTime? acceptedAt,
    DateTime? driverArrivedAt,
    DateTime? tripStartedAt,
    DateTime? tripCompletedAt,
    DateTime? cancelledAt,
    String? cancellationReason,
    double? actualDistanceKm,
    int? actualDurationMinutes,
    double? finalFare,
    String? cancelledBy,
  }) {
    return RideModel(
      id: id ?? this.id,
      riderId: riderId ?? this.riderId,
      driverId: driverId ?? this.driverId,
      offerId: offerId ?? this.offerId,
      pickupLat: pickupLat ?? this.pickupLat,
      pickupLng: pickupLng ?? this.pickupLng,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      dropoffLat: dropoffLat ?? this.dropoffLat,
      dropoffLng: dropoffLng ?? this.dropoffLng,
      dropoffAddress: dropoffAddress ?? this.dropoffAddress,
      distanceKm: distanceKm ?? this.distanceKm,
      estimatedDurationMinutes: estimatedDurationMinutes ?? this.estimatedDurationMinutes,
      tier: tier ?? this.tier,
      proposedFare: proposedFare ?? this.proposedFare,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      driverArrivedAt: driverArrivedAt ?? this.driverArrivedAt,
      tripStartedAt: tripStartedAt ?? this.tripStartedAt,
      tripCompletedAt: tripCompletedAt ?? this.tripCompletedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      actualDistanceKm: actualDistanceKm ?? this.actualDistanceKm,
      actualDurationMinutes: actualDurationMinutes ?? this.actualDurationMinutes,
      finalFare: finalFare ?? this.finalFare,
      cancelledBy: cancelledBy ?? this.cancelledBy,
    );
  }
}
