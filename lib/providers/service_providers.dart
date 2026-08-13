import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/services.dart';

/// Supabase service provider
final supabaseServiceProvider = Provider<SupabaseService>((ref) {
  return SupabaseService();
});

/// User service provider
final userServiceProvider = Provider<UserService>((ref) {
  return UserService();
});

/// Ride service provider
final rideServiceProvider = Provider<RideService>((ref) {
  return RideService();
});

/// Offer service provider
final offerServiceProvider = Provider<OfferService>((ref) {
  return OfferService();
});

/// Location service provider
final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});

/// Agora service provider
final agoraServiceProvider = Provider<AgoraService>((ref) {
  return AgoraService();
});

/// Payment service provider
final paymentServiceProvider = Provider<PaymentService>((ref) {
  return PaymentService();
});
