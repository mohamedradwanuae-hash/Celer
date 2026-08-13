import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';
import 'supabase_service.dart';

/// User service for managing user data and profiles
class UserService {
  static final UserService _instance = UserService._internal();
  factory UserService() => _instance;
  UserService._internal();
  
  final SupabaseService _supabase = SupabaseService();
  
  /// Get current user's profile from database
  Future<UserModel?> getCurrentUserProfile() async {
    final userId = _supabase.currentUser?.id;
    if (userId == null) return null;
    
    try {
      final response = await _supabase.client
          .from('users')
          .select('''
            id, email, phone_number, full_name, photo_url, role, rating, 
            total_rides, created_at, updated_at, verification_status, 
            wallet_balance, total_earnings,
            vehicles (id, make, model, year, color, license_plate, photo_url, created_at),
            license_document_url, verified_at
          ''')
          .eq('id', userId)
          .single();
      
      if (response == null) return null;
      
      VehicleModel? vehicle;
      if (response['vehicles'] != null && response['vehicles'] is List) {
        final vehicleData = response['vehicles'].first;
        vehicle = VehicleModel(
          id: vehicleData['id'],
          userId: userId,
          make: vehicleData['make'],
          model: vehicleData['model'],
          year: vehicleData['year'],
          color: vehicleData['color'],
          licensePlate: vehicleData['license_plate'],
          photoUrl: vehicleData['photo_url'],
          createdAt: DateTime.parse(vehicleData['created_at']),
        );
      }
      
      return UserModel(
        id: response['id'],
        email: response['email'],
        phoneNumber: response['phone_number'],
        fullName: response['full_name'],
        photoUrl: response['photo_url'],
        role: UserRole.values.firstWhere(
          (r) => r.name == response['role'],
          orElse: () => UserRole.rider,
        ),
        rating: (response['rating'] ?? 0.0).toDouble(),
        totalRides: response['total_rides'] ?? 0,
        createdAt: DateTime.parse(response['created_at']),
        updatedAt: response['updated_at'] != null 
            ? DateTime.parse(response['updated_at']) 
            : null,
        verificationStatus: response['verification_status'] != null
            ? VerificationStatus.values.firstWhere(
                (s) => s.name == response['verification_status'],
              )
            : null,
        vehicle: vehicle,
        licenseDocumentUrl: response['license_document_url'],
        verifiedAt: response['verified_at'] != null 
            ? DateTime.parse(response['verified_at']) 
            : null,
        walletBalance: (response['wallet_balance'] ?? 0.0).toDouble(),
        totalEarnings: (response['total_earnings'] ?? 0.0).toDouble(),
      );
    } catch (e) {
      throw Exception('Failed to fetch user profile: $e');
    }
  }
  
  /// Create or update user profile
  Future<void> createUserProfile({
    required String fullName,
    required UserRole role,
    String? phoneNumber,
    String? photoUrl,
  }) async {
    final userId = _supabase.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');
    
    try {
      await _supabase.client.from('users').upsert({
        'id': userId,
        'full_name': fullName,
        'role': role.name,
        'phone_number': phoneNumber,
        'photo_url': photoUrl,
        'rating': 0.0,
        'total_rides': 0,
        'wallet_balance': 0.0,
        'total_earnings': 0.0,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to create user profile: $e');
    }
  }
  
  /// Update user profile
  Future<void> updateUserProfile({
    String? fullName,
    String? phoneNumber,
    String? photoUrl,
    UserRole? role,
  }) async {
    final userId = _supabase.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');
    
    try {
      final Map<String, dynamic> updates = {};
      if (fullName != null) updates['full_name'] = fullName;
      if (phoneNumber != null) updates['phone_number'] = phoneNumber;
      if (photoUrl != null) updates['photo_url'] = photoUrl;
      if (role != null) updates['role'] = role.name;
      updates['updated_at'] = DateTime.now().toIso8601String();
      
      await _supabase.client
          .from('users')
          .update(updates)
          .eq('id', userId);
    } catch (e) {
      throw Exception('Failed to update user profile: $e');
    }
  }
  
  /// Submit driver vehicle information
  Future<void> submitVehicleInfo({
    required String make,
    required String model,
    required String year,
    required String color,
    required String licensePlate,
    String? photoUrl,
  }) async {
    final userId = _supabase.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');
    
    try {
      // Delete existing vehicle if any
      await _supabase.client
          .from('vehicles')
          .delete()
          .eq('user_id', userId);
      
      // Insert new vehicle
      await _supabase.client.from('vehicles').insert({
        'user_id': userId,
        'make': make,
        'model': model,
        'year': year,
        'color': color,
        'license_plate': licensePlate,
        'photo_url': photoUrl,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to submit vehicle info: $e');
    }
  }
  
  /// Upload driver license document
  Future<String> uploadLicenseDocument(String filePath) async {
    final userId = _supabase.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');
    
    try {
      final file = await _supabase.client.storage
          .from('driver-documents')
          .uploadBinary(
            '$userId/license_${DateTime.now().millisecondsSinceEpoch}',
            filePath,
          );
      
      final publicUrl = _supabase.client.storage
          .from('driver-documents')
          .getPublicUrl(file.path);
      
      // Update user record with license URL
      await _supabase.client
          .from('users')
          .update({
            'license_document_url': publicUrl,
            'verification_status': VerificationStatus.pending.name,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', userId);
      
      return publicUrl;
    } catch (e) {
      throw Exception('Failed to upload license document: $e');
    }
  }
  
  /// Get all drivers for display on map (riders only)
  Future<List<Map<String, dynamic>>> getNearbyDrivers({
    required double lat,
    required double lng,
    double radiusKm = 5.0,
  }) async {
    try {
      // This would typically use a PostGIS query in production
      final response = await _supabase.client
          .from('drivers_online')
          .select('user_id, latitude, longitude, vehicle_info')
          .gte('last_updated', DateTime.now().subtract(const Duration(minutes: 5)).toIso8601String());
      
      return response as List<Map<String, dynamic>>;
    } catch (e) {
      throw Exception('Failed to fetch nearby drivers: $e');
    }
  }
}
