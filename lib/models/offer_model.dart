import 'package:json_annotation/json_annotation.dart';

part 'offer_model.g.dart';

enum OfferStatus {
  pending,      // Offer submitted, waiting for rider
  accepted,     // Rider accepted this offer
  rejected,     // Rider rejected this offer
  counterOffer, // Rider sent a counter-offer
  expired,      // Offer timed out
  cancelled,    // Driver cancelled the offer
}

@JsonSerializable()
class OfferModel {
  final String id;
  final String rideId;
  final String driverId;
  final double offeredFare;
  final int estimatedArrivalMinutes;
  final double driverRating;
  final int driverTotalRides;
  final String? vehicleInfo;
  final String? vehiclePlate;
  final OfferStatus status;
  final DateTime createdAt;
  final DateTime? respondedAt;
  final String? responseMessage;
  
  OfferModel({
    required this.id,
    required this.rideId,
    required this.driverId,
    required this.offeredFare,
    required this.estimatedArrivalMinutes,
    required this.driverRating,
    required this.driverTotalRides,
    this.vehicleInfo,
    this.vehiclePlate,
    required this.status,
    required this.createdAt,
    this.respondedAt,
    this.responseMessage,
  });
  
  factory OfferModel.fromJson(Map<String, dynamic> json) => _$OfferModelFromJson(json);
  Map<String, dynamic> toJson() => _$OfferModelToJson(this);
  
  bool get isPending => status == OfferStatus.pending;
  bool get isAccepted => status == OfferStatus.accepted;
  
  OfferModel copyWith({
    String? id,
    String? rideId,
    String? driverId,
    double? offeredFare,
    int? estimatedArrivalMinutes,
    double? driverRating,
    int? driverTotalRides,
    String? vehicleInfo,
    String? vehiclePlate,
    OfferStatus? status,
    DateTime? createdAt,
    DateTime? respondedAt,
    String? responseMessage,
  }) {
    return OfferModel(
      id: id ?? this.id,
      rideId: rideId ?? this.rideId,
      driverId: driverId ?? this.driverId,
      offeredFare: offeredFare ?? this.offeredFare,
      estimatedArrivalMinutes: estimatedArrivalMinutes ?? this.estimatedArrivalMinutes,
      driverRating: driverRating ?? this.driverRating,
      driverTotalRides: driverTotalRides ?? this.driverTotalRides,
      vehicleInfo: vehicleInfo ?? this.vehicleInfo,
      vehiclePlate: vehiclePlate ?? this.vehiclePlate,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      respondedAt: respondedAt ?? this.respondedAt,
      responseMessage: responseMessage ?? this.responseMessage,
    );
  }
}
