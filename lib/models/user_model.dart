import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

enum UserRole { rider, driver }
enum VerificationStatus { pending, approved, rejected }

@JsonSerializable()
class UserModel {
  final String id;
  final String email;
  final String? phoneNumber;
  final String fullName;
  final String? photoUrl;
  final UserRole role;
  final double rating;
  final int totalRides;
  final DateTime createdAt;
  final DateTime? updatedAt;
  
  // Driver-specific fields
  final VerificationStatus? verificationStatus;
  final VehicleModel? vehicle;
  final String? licenseDocumentUrl;
  final DateTime? verifiedAt;
  
  // Wallet/Earnings
  final double walletBalance;
  final double totalEarnings;
  
  UserModel({
    required this.id,
    required this.email,
    this.phoneNumber,
    required this.fullName,
    this.photoUrl,
    required this.role,
    this.rating = 0.0,
    this.totalRides = 0,
    required this.createdAt,
    this.updatedAt,
    this.verificationStatus,
    this.vehicle,
    this.licenseDocumentUrl,
    this.verifiedAt,
    this.walletBalance = 0.0,
    this.totalEarnings = 0.0,
  });
  
  factory UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);
  Map<String, dynamic> toJson() => _$UserModelToJson(this);
  
  bool get isDriver => role == UserRole.driver;
  bool get isVerified => verificationStatus == VerificationStatus.approved;
  bool get canDrive => isDriver && isVerified;
  
  UserModel copyWith({
    String? id,
    String? email,
    String? phoneNumber,
    String? fullName,
    String? photoUrl,
    UserRole? role,
    double? rating,
    int? totalRides,
    DateTime? createdAt,
    DateTime? updatedAt,
    VerificationStatus? verificationStatus,
    VehicleModel? vehicle,
    String? licenseDocumentUrl,
    DateTime? verifiedAt,
    double? walletBalance,
    double? totalEarnings,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      fullName: fullName ?? this.fullName,
      photoUrl: photoUrl ?? this.photoUrl,
      role: role ?? this.role,
      rating: rating ?? this.rating,
      totalRides: totalRides ?? this.totalRides,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      vehicle: vehicle ?? this.vehicle,
      licenseDocumentUrl: licenseDocumentUrl ?? this.licenseDocumentUrl,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      walletBalance: walletBalance ?? this.walletBalance,
      totalEarnings: totalEarnings ?? this.totalEarnings,
    );
  }
}

@JsonSerializable()
class VehicleModel {
  final String id;
  final String userId;
  final String make;
  final String model;
  final String year;
  final String color;
  final String licensePlate;
  final String? photoUrl;
  final DateTime createdAt;
  
  VehicleModel({
    required this.id,
    required this.userId,
    required this.make,
    required this.model,
    required this.year,
    required this.color,
    required this.licensePlate,
    this.photoUrl,
    required this.createdAt,
  });
  
  factory VehicleModel.fromJson(Map<String, dynamic> json) => _$VehicleModelFromJson(json);
  Map<String, dynamic> toJson() => _$VehicleModelToJson(this);
  
  String get displayName => '$year $make $model';
}
