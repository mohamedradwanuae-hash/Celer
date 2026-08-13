import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';
import 'supabase_service.dart';

/// Ride service for managing ride requests and trips
class RideService {
  static final RideService _instance = RideService._internal();
  factory RideService() => _instance;
  RideService._internal();
  
  final SupabaseService _supabase = SupabaseService();
  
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
    final riderId = _supabase.currentUser?.id;
    if (riderId == null) throw Exception('User not authenticated');
    
    try {
      final rideId = DateTime.now().millisecondsSinceEpoch.toString();
      
      await _supabase.client.from('rides').insert({
        'id': rideId,
        'rider_id': riderId,
        'pickup_lat': pickupLat,
        'pickup_lng': pickupLng,
        'pickup_address': pickupAddress,
        'dropoff_lat': dropoffLat,
        'dropoff_lng': dropoffLng,
        'dropoff_address': dropoffAddress,
        'distance_km': distanceKm,
        'estimated_duration_minutes': estimatedDurationMinutes,
        'tier': tier.name,
        'proposed_fare': proposedFare,
        'payment_method': paymentMethod.name,
        'status': RideStatus.requested.name,
        'created_at': DateTime.now().toIso8601String(),
      });
      
      return RideModel(
        id: rideId,
        riderId: riderId,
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
        status: RideStatus.requested,
        createdAt: DateTime.now(),
      );
    } catch (e) {
      throw Exception('Failed to create ride request: $e');
    }
  }
  
  /// Get ride by ID
  Future<RideModel?> getRideById(String rideId) async {
    try {
      final response = await _supabase.client
          .from('rides')
          .select()
          .eq('id', rideId)
          .single();
      
      if (response == null) return null;
      
      return _parseRideFromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch ride: $e');
    }
  }
  
  /// Get active ride for current user
  Future<RideModel?> getActiveRide() async {
    final userId = _supabase.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');
    
    try {
      final response = await _supabase.client
          .from('rides')
          .select()
          .or('rider_id.eq.$userId,driver_id.eq.$userId')
          .inFilter('status', [
            RideStatus.requested.name,
            RideStatus.offersReceived.name,
            RideStatus.accepted.name,
            RideStatus.driverEnRoute.name,
            RideStatus.arrived.name,
            RideStatus.inProgress.name,
          ])
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();
      
      if (response == null) return null;
      
      return _parseRideFromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch active ride: $e');
    }
  }
  
  /// Get ride history for current user
  Future<List<RideModel>> getRideHistory({int limit = 20}) async {
    final userId = _supabase.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');
    
    try {
      final response = await _supabase.client
          .from('rides')
          .select()
          .or('rider_id.eq.$userId,driver_id.eq.$userId')
          .inFilter('status', [
            RideStatus.completed.name,
            RideStatus.cancelled.name,
            RideStatus.rated.name,
          ])
          .order('created_at', ascending: false)
          .limit(limit);
      
      return (response as List).map((r) => _parseRideFromJson(r)).toList();
    } catch (e) {
      throw Exception('Failed to fetch ride history: $e');
    }
  }
  
  /// Update ride status
  Future<void> updateRideStatus(String rideId, RideStatus status, {
    String? cancellationReason,
    String? cancelledBy,
    double? finalFare,
  }) async {
    try {
      final Map<String, dynamic> updates = {
        'status': status.name,
        'updated_at': DateTime.now().toIso8601String(),
      };
      
      if (cancellationReason != null) {
        updates['cancellation_reason'] = cancellationReason;
      }
      if (cancelledBy != null) {
        updates['cancelled_by'] = cancelledBy;
      }
      if (finalFare != null) {
        updates['final_fare'] = finalFare;
      }
      
      switch (status) {
        case RideStatus.accepted:
          updates['accepted_at'] = DateTime.now().toIso8601String();
          break;
        case RideStatus.arrived:
          updates['driver_arrived_at'] = DateTime.now().toIso8601String();
          break;
        case RideStatus.inProgress:
          updates['trip_started_at'] = DateTime.now().toIso8601String();
          break;
        case RideStatus.completed:
          updates['trip_completed_at'] = DateTime.now().toIso8601String();
          break;
        case RideStatus.cancelled:
          updates['cancelled_at'] = DateTime.now().toIso8601String();
          break;
        default:
          break;
      }
      
      await _supabase.client
          .from('rides')
          .update(updates)
          .eq('id', rideId);
    } catch (e) {
      throw Exception('Failed to update ride status: $e');
    }
  }
  
  /// Assign driver to ride
  Future<void> assignDriver(String rideId, String driverId, String offerId) async {
    try {
      await _supabase.client
          .from('rides')
          .update({
            'driver_id': driverId,
            'offer_id': offerId,
            'status': RideStatus.accepted.name,
            'accepted_at': DateTime.now().toIso8601String(),
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', rideId);
    } catch (e) {
      throw Exception('Failed to assign driver: $e');
    }
  }
  
  /// Cancel ride
  Future<void> cancelRide(String rideId, String reason, String cancelledBy) async {
    await updateRideStatus(
      rideId,
      RideStatus.cancelled,
      cancellationReason: reason,
      cancelledBy: cancelledBy,
    );
  }
  
  /// Complete ride
  Future<void> completeRide(String rideId, {
    double? actualDistanceKm,
    int? actualDurationMinutes,
    double? finalFare,
  }) async {
    try {
      await _supabase.client
          .from('rides')
          .update({
            'status': RideStatus.completed.name,
            'trip_completed_at': DateTime.now().toIso8601String(),
            'actual_distance_km': actualDistanceKm,
            'actual_duration_minutes': actualDurationMinutes,
            'final_fare': finalFare,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', rideId);
    } catch (e) {
      throw Exception('Failed to complete ride: $e');
    }
  }
  
  /// Stream real-time ride updates
  Stream<RideModel?> streamRideUpdates(String rideId) {
    return _supabase.client
        .from('rides:id=eq.$rideId')
        .stream(primaryKey: ['id'])
        .map((data) {
          if (data.isEmpty) return null;
          return _parseRideFromJson(data.first);
        });
  }
  
  /// Parse ride from JSON response
  RideModel _parseRideFromJson(Map<String, dynamic> json) {
    return RideModel(
      id: json['id'],
      riderId: json['rider_id'],
      driverId: json['driver_id'],
      offerId: json['offer_id'],
      pickupLat: (json['pickup_lat'] ?? 0.0).toDouble(),
      pickupLng: (json['pickup_lng'] ?? 0.0).toDouble(),
      pickupAddress: json['pickup_address'] ?? '',
      dropoffLat: (json['dropoff_lat'] ?? 0.0).toDouble(),
      dropoffLng: (json['dropoff_lng'] ?? 0.0).toDouble(),
      dropoffAddress: json['dropoff_address'] ?? '',
      distanceKm: (json['distance_km'] ?? 0.0).toDouble(),
      estimatedDurationMinutes: json['estimated_duration_minutes'] ?? 0,
      tier: RideTier.values.firstWhere(
        (t) => t.name == json['tier'],
        orElse: () => RideTier.economy,
      ),
      proposedFare: (json['proposed_fare'] ?? 0.0).toDouble(),
      paymentMethod: PaymentMethod.values.firstWhere(
        (p) => p.name == json['payment_method'],
        orElse: () => PaymentMethod.card,
      ),
      status: RideStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => RideStatus.requested,
      ),
      createdAt: DateTime.parse(json['created_at']),
      acceptedAt: json['accepted_at'] != null 
          ? DateTime.parse(json['accepted_at']) 
          : null,
      driverArrivedAt: json['driver_arrived_at'] != null 
          ? DateTime.parse(json['driver_arrived_at']) 
          : null,
      tripStartedAt: json['trip_started_at'] != null 
          ? DateTime.parse(json['trip_started_at']) 
          : null,
      tripCompletedAt: json['trip_completed_at'] != null 
          ? DateTime.parse(json['trip_completed_at']) 
          : null,
      cancelledAt: json['cancelled_at'] != null 
          ? DateTime.parse(json['cancelled_at']) 
          : null,
      cancellationReason: json['cancellation_reason'],
      actualDistanceKm: json['actual_distance_km']?.toDouble(),
      actualDurationMinutes: json['actual_duration_minutes'],
      finalFare: json['final_fare']?.toDouble(),
      cancelledBy: json['cancelled_by'],
    );
  }
}
