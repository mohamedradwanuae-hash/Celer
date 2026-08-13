import 'package:geolocator/geolocator.dart';
import 'package:location/location.dart' as loc;
import '../config/env.dart';

/// Location service for GPS and geocoding
class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();
  
  final loc.Location _location = loc.Location();
  bool _isInitialized = false;
  
  /// Initialize location services
  Future<bool> initialize() async {
    if (_isInitialized) return true;
    
    try {
      // Check if location services are enabled
      bool serviceEnabled = await _location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await _location.requestService();
        if (!serviceEnabled) return false;
      }
      
      // Request permissions
      loc.PermissionStatus permission = await _location.hasPermission();
      if (permission == loc.PermissionStatus.denied) {
        permission = await _location.requestPermission();
        if (permission != loc.PermissionStatus.granted) return false;
      }
      
      _isInitialized = true;
      return true;
    } catch (e) {
      return false;
    }
  }
  
  /// Get current location
  Future<Position?> getCurrentLocation() async {
    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      throw Exception('Failed to get current location: $e');
    }
  }
  
  /// Get last known location
  Future<Position?> getLastKnownLocation() async {
    try {
      return await Geolocator.getLastKnownPosition();
    } catch (e) {
      return null;
    }
  }
  
  /// Stream location updates
  Stream<Position> streamLocation() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // Update every 10 meters
      ),
    );
  }
  
  /// Calculate distance between two points (in kilometers)
  double calculateDistance(double lat1, double lng1, double lat2, double lng2) {
    return Geolocator.distanceBetween(lat1, lng1, lat2, lng2) / 1000;
  }
  
  /// Get address from coordinates (reverse geocoding)
  Future<String> getAddressFromCoordinates(double latitude, double longitude) async {
    try {
      // In production, use Google Geocoding API or similar
      // For now, return coordinates as fallback
      return '$latitude, $longitude';
    } catch (e) {
      throw Exception('Failed to get address: $e');
    }
  }
  
  /// Get coordinates from address (geocoding)
  Future<Map<String, double>> getCoordinatesFromAddress(String address) async {
    try {
      // In production, use Google Geocoding API
      // For now, return a placeholder
      return {'lat': 0.0, 'lng': 0.0};
    } catch (e) {
      throw Exception('Failed to get coordinates: $e');
    }
  }
  
  /// Check if location permission is granted
  Future<bool> hasPermission() async {
    final permission = await Geolocator.checkPermission();
    return permission == LocationPermission.always ||
           permission == LocationPermission.whileInUse;
  }
  
  /// Request location permission
  Future<LocationPermission> requestPermission() async {
    return await Geolocator.requestPermission();
  }
}
