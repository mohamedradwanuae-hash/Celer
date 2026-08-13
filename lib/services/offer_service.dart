import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';
import 'supabase_service.dart';

/// Offer service for managing driver offers and counter-offers
class OfferService {
  static final OfferService _instance = OfferService._internal();
  factory OfferService() => _instance;
  OfferService._internal();
  
  final SupabaseService _supabase = SupabaseService();
  
  /// Submit an offer for a ride
  Future<OfferModel> submitOffer({
    required String rideId,
    required double offeredFare,
    required int estimatedArrivalMinutes,
    String? vehicleInfo,
    String? vehiclePlate,
  }) async {
    final driverId = _supabase.currentUser?.id;
    if (driverId == null) throw Exception('User not authenticated');
    
    try {
      // Get driver info
      final driverProfile = await _supabase.client
          .from('users')
          .select('rating, total_rides')
          .eq('id', driverId)
          .single();
      
      final offerId = DateTime.now().millisecondsSinceEpoch.toString();
      
      await _supabase.client.from('offers').insert({
        'id': offerId,
        'ride_id': rideId,
        'driver_id': driverId,
        'offered_fare': offeredFare,
        'estimated_arrival_minutes': estimatedArrivalMinutes,
        'driver_rating': driverProfile['rating'] ?? 0.0,
        'driver_total_rides': driverProfile['total_rides'] ?? 0,
        'vehicle_info': vehicleInfo,
        'vehicle_plate': vehiclePlate,
        'status': OfferStatus.pending.name,
        'created_at': DateTime.now().toIso8601String(),
      });
      
      // Update ride status to show offers received
      await _supabase.client
          .from('rides')
          .update({
            'status': RideStatus.offersReceived.name,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', rideId);
      
      return OfferModel(
        id: offerId,
        rideId: rideId,
        driverId: driverId,
        offeredFare: offeredFare,
        estimatedArrivalMinutes: estimatedArrivalMinutes,
        driverRating: (driverProfile['rating'] ?? 0.0).toDouble(),
        driverTotalRides: driverProfile['total_rides'] ?? 0,
        vehicleInfo: vehicleInfo,
        vehiclePlate: vehiclePlate,
        status: OfferStatus.pending,
        createdAt: DateTime.now(),
      );
    } catch (e) {
      throw Exception('Failed to submit offer: $e');
    }
  }
  
  /// Get all offers for a ride
  Future<List<OfferModel>> getOffersForRide(String rideId) async {
    try {
      final response = await _supabase.client
          .from('offers')
          .select()
          .eq('ride_id', rideId)
          .eq('status', OfferStatus.pending.name)
          .order('created_at', ascending: false);
      
      return (response as List).map((o) => _parseOfferFromJson(o)).toList();
    } catch (e) {
      throw Exception('Failed to fetch offers: $e');
    }
  }
  
  /// Stream offers for a ride in real-time
  Stream<List<OfferModel>> streamOffersForRide(String rideId) {
    return _supabase.client
        .from('offers:ride_id=eq.$rideId')
        .stream(primaryKey: ['id'])
        .map((data) {
          return data
              .where((o) => o['status'] == OfferStatus.pending.name)
              .map((o) => _parseOfferFromJson(o))
              .toList();
        });
  }
  
  /// Accept an offer (called by rider)
  Future<void> acceptOffer(String offerId, String rideId) async {
    try {
      // Update offer status
      await _supabase.client
          .from('offers')
          .update({
            'status': OfferStatus.accepted.name,
            'responded_at': DateTime.now().toIso8601String(),
          })
          .eq('id', offerId);
      
      // Reject all other pending offers
      await _supabase.client
          .from('offers')
          .update({
            'status': OfferStatus.rejected.name,
            'responded_at': DateTime.now().toIso8601String(),
          })
          .eq('ride_id', rideId)
          .neq('id', offerId);
    } catch (e) {
      throw Exception('Failed to accept offer: $e');
    }
  }
  
  /// Reject an offer
  Future<void> rejectOffer(String offerId, String message) async {
    try {
      await _supabase.client
          .from('offers')
          .update({
            'status': OfferStatus.rejected.name,
            'responded_at': DateTime.now().toIso8601String(),
            'response_message': message,
          })
          .eq('id', offerId);
    } catch (e) {
      throw Exception('Failed to reject offer: $e');
    }
  }
  
  /// Submit counter-offer
  Future<OfferModel> submitCounterOffer({
    required String originalOfferId,
    required String rideId,
    required double counterFare,
  }) async {
    final riderId = _supabase.currentUser?.id;
    if (riderId == null) throw Exception('User not authenticated');
    
    try {
      // Mark original offer as counter-offered
      await _supabase.client
          .from('offers')
          .update({
            'status': OfferStatus.counterOffer.name,
            'responded_at': DateTime.now().toIso8601String(),
          })
          .eq('id', originalOfferId);
      
      // Create new counter-offer
      final counterOfferId = DateTime.now().millisecondsSinceEpoch.toString();
      
      await _supabase.client.from('offers').insert({
        'id': counterOfferId,
        'ride_id': rideId,
        'driver_id': riderId, // Using rider_id as placeholder
        'offered_fare': counterFare,
        'estimated_arrival_minutes': 0,
        'driver_rating': 0.0,
        'driver_total_rides': 0,
        'status': OfferStatus.pending.name,
        'created_at': DateTime.now().toIso8601String(),
        'response_message': 'counter:$originalOfferId',
      });
      
      return OfferModel(
        id: counterOfferId,
        rideId: rideId,
        driverId: riderId,
        offeredFare: counterFare,
        estimatedArrivalMinutes: 0,
        driverRating: 0.0,
        driverTotalRides: 0,
        status: OfferStatus.pending,
        createdAt: DateTime.now(),
        responseMessage: 'counter:$originalOfferId',
      );
    } catch (e) {
      throw Exception('Failed to submit counter-offer: $e');
    }
  }
  
  /// Cancel offer (by driver)
  Future<void> cancelOffer(String offerId) async {
    try {
      await _supabase.client
          .from('offers')
          .update({
            'status': OfferStatus.cancelled.name,
            'responded_at': DateTime.now().toIso8601String(),
          })
          .eq('id', offerId);
    } catch (e) {
      throw Exception('Failed to cancel offer: $e');
    }
  }
  
  /// Get active offer for driver
  Future<OfferModel?> getActiveOfferForDriver() async {
    final driverId = _supabase.currentUser?.id;
    if (driverId == null) throw Exception('User not authenticated');
    
    try {
      final response = await _supabase.client
          .from('offers')
          .select()
          .eq('driver_id', driverId)
          .eq('status', OfferStatus.pending.name)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();
      
      if (response == null) return null;
      
      return _parseOfferFromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch active offer: $e');
    }
  }
  
  /// Parse offer from JSON
  OfferModel _parseOfferFromJson(Map<String, dynamic> json) {
    return OfferModel(
      id: json['id'],
      rideId: json['ride_id'],
      driverId: json['driver_id'],
      offeredFare: (json['offered_fare'] ?? 0.0).toDouble(),
      estimatedArrivalMinutes: json['estimated_arrival_minutes'] ?? 0,
      driverRating: (json['driver_rating'] ?? 0.0).toDouble(),
      driverTotalRides: json['driver_total_rides'] ?? 0,
      vehicleInfo: json['vehicle_info'],
      vehiclePlate: json['vehicle_plate'],
      status: OfferStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => OfferStatus.pending,
      ),
      createdAt: DateTime.parse(json['created_at']),
      respondedAt: json['responded_at'] != null 
          ? DateTime.parse(json['responded_at']) 
          : null,
      responseMessage: json['response_message'],
    );
  }
}
