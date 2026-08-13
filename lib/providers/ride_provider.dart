import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/services.dart';

/// Current ride state notifier
class RideStateNotifier extends StateNotifier<RideModel?> {
  final RideService _rideService;
  final OfferService _offerService;
  
  RideStateNotifier(this._rideService, this._offerService) : super(null);
  
  /// Create a new ride request
  Future<RideModel> createRideRequest({
    required double pickupLat,
    required double pickupLng,
    required String pickupAddress,
    required double dropoffLat,
    required double dropoffLng,
    required String dropoffAddress,
    required double distanceKm,
    required int estimatedDurationMinutes,
    required RideTier tier,
    required double proposedFare,
    required PaymentMethod paymentMethod,
  }) async {
    final ride = await _rideService.createRideRequest(
      pickupLat: pickupLat,
      pickupLng: pickupLng,
      pickupAddress: pickupAddress,
      dropoffLat: dropoffLat,
      dropoffLng: dropoffLng,
      dropoffAddress: dropoffAddress,
      distanceKm: distanceKm,
      estimatedDurationMinutes: estimatedDurationMinutes,
      tier: tier,
      proposedFare: proposedFare,
      paymentMethod: paymentMethod,
    );
    
    state = ride;
    return ride;
  }
  
  /// Load active ride
  Future<void> loadActiveRide() async {
    try {
      final ride = await _rideService.getActiveRide();
      state = ride;
    } catch (e) {
      state = null;
    }
  }
  
  /// Accept an offer
  Future<void> acceptOffer(String offerId, String rideId) async {
    await _offerService.acceptOffer(offerId, rideId);
    await _rideService.assignDriver(rideId, '', offerId);
    await loadActiveRide();
  }
  
  /// Cancel ride
  Future<void> cancelRide(String reason) async {
    if (state == null) return;
    await _rideService.cancelRide(state!.id, reason, 'rider');
    state = null;
  }
  
  /// Update ride status
  Future<void> updateStatus(RideStatus status) async {
    if (state == null) return;
    await _rideService.updateRideStatus(state!.id, status);
    await loadActiveRide();
  }
  
  /// Complete ride
  Future<void> completeRide({
    double? actualDistanceKm,
    int? actualDurationMinutes,
    double? finalFare,
  }) async {
    if (state == null) return;
    await _rideService.completeRide(
      state!.id,
      actualDistanceKm: actualDistanceKm,
      actualDurationMinutes: actualDurationMinutes,
      finalFare: finalFare,
    );
    await loadActiveRide();
  }
  
  /// Clear current ride
  void clearRide() {
    state = null;
  }
}

final rideStateProvider = StateNotifierProvider<RideStateNotifier, RideModel?>((ref) {
  final rideService = ref.read(rideServiceProvider);
  final offerService = ref.read(offerServiceProvider);
  return RideStateNotifier(rideService, offerService);
});

/// Offers stream provider for a specific ride
final offersStreamProvider = StreamProvider<List<OfferModel>>((ref) {
  final rideId = ref.watch(rideStateProvider)?.id;
  if (rideId == null) return Stream.value([]);
  
  final offerService = ref.read(offerServiceProvider);
  return offerService.streamOffersForRide(rideId);
});
