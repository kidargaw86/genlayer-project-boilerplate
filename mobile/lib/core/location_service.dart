import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

/// Shared location checks, permission prompts, and reads via Geolocator.
class LocationService {
  LocationService();

  /// Whether OS-level location (GPS / network) is turned on.
  Future<bool> isLocationServiceEnabled() async {
    return Geolocator.isLocationServiceEnabled();
  }

  /// Requests OS permission via [Permission], then aligns Geolocator state.
  Future<LocationPermission> requestPermission() async {
    final status = await Permission.location.request();

    if (status.isGranted || status.isLimited) {
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return permission;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        await openAppSettings();
        return permission;
      }

      return permission;
    }

    if (status.isPermanentlyDenied) {
      await openAppSettings();
    }

    return LocationPermission.denied;
  }

  /// One-shot high-accuracy fix; throws with a short message on failure.
  Future<Position> getCurrentPosition() async {
    final serviceEnabled = await isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    final permission = await requestPermission();
    if (permission == LocationPermission.denied) {
      throw Exception('Location permissions are denied.');
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied.');
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
  }

  /// Continuous updates (e.g. driver tracking).
  Stream<Position> getLocationStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    );
  }

  /// Straight-line distance in meters.
  double calculateDistance(
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) {
    return Geolocator.distanceBetween(
      startLatitude,
      startLongitude,
      endLatitude,
      endLongitude,
    );
  }
}
