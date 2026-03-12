import 'dart:math' as math;

/// Vehicle configuration — matches airporttaxihub.com pricing model
/// Formula: fare = (base + distance_miles × perMile) × multiplier
class VehicleConfig {
  final String key;
  final String name;
  final double base;
  final double perMile;
  final double multiplier;
  final int maxPassengers;
  final int maxLuggage;
  final String description;
  final List<String> features;

  const VehicleConfig({
    required this.key,
    required this.name,
    required this.base,
    required this.perMile,
    required this.multiplier,
    required this.maxPassengers,
    required this.maxLuggage,
    required this.description,
    required this.features,
  });

  double calculateFare(double distanceMiles) {
    final rawFare = (base + (distanceMiles * perMile)) * multiplier;
    return (rawFare).ceilToDouble(); // always round up
  }
}

class FareCalculatorService {
  FareCalculatorService._();
  static final FareCalculatorService instance = FareCalculatorService._();

  static const _basePerMile = 2.80;

  /// Vehicle catalogue — reverse-engineered from airporttaxihub.com
  static const List<VehicleConfig> vehicles = [
    VehicleConfig(
      key: 'saloon',
      name: 'Saloon',
      base: 34.0,
      perMile: _basePerMile,
      multiplier: 1.00,
      maxPassengers: 4,
      maxLuggage: 2,
      description: 'Comfortable standard car',
      features: ['Up to 4 passengers', '2 large bags', 'Free WiFi', 'Bottled water'],
    ),
    VehicleConfig(
      key: 'estate',
      name: 'Estate',
      base: 39.0,
      perMile: _basePerMile,
      multiplier: 1.14,
      maxPassengers: 4,
      maxLuggage: 4,
      description: 'Extra luggage capacity',
      features: ['Up to 4 passengers', '4 large bags', 'Free WiFi', 'Bottled water'],
    ),
    VehicleConfig(
      key: 'executive',
      name: 'Executive',
      base: 45.0,
      perMile: _basePerMile,
      multiplier: 1.33,
      maxPassengers: 4,
      maxLuggage: 2,
      description: 'Premium luxury vehicle',
      features: ['Up to 4 passengers', '2 large bags', 'Premium leather', 'Newspapers', 'Free WiFi'],
    ),
    VehicleConfig(
      key: 'people_carrier',
      name: 'People Carrier',
      base: 45.0,
      perMile: _basePerMile,
      multiplier: 1.33,
      maxPassengers: 6,
      maxLuggage: 5,
      description: 'Spacious family vehicle',
      features: ['Up to 6 passengers', '5 large bags', 'Free WiFi', 'Bottled water'],
    ),
    VehicleConfig(
      key: 'exec_people_carrier',
      name: 'Exec People Carrier',
      base: 64.0,
      perMile: _basePerMile,
      multiplier: 1.82,
      maxPassengers: 6,
      maxLuggage: 5,
      description: 'Premium large group vehicle',
      features: ['Up to 6 passengers', '5 large bags', 'Premium leather', 'Newspapers', 'Free WiFi'],
    ),
    VehicleConfig(
      key: 'minibus_8',
      name: 'Minibus (8 Pax)',
      base: 67.0,
      perMile: _basePerMile,
      multiplier: 1.87,
      maxPassengers: 8,
      maxLuggage: 8,
      description: 'Ideal for larger groups',
      features: ['Up to 8 passengers', '8 large bags', 'Air conditioning', 'Free WiFi'],
    ),
    VehicleConfig(
      key: 'minibus_16',
      name: 'Minibus (16 Pax)',
      base: 155.0,
      perMile: _basePerMile,
      multiplier: 4.06,
      maxPassengers: 16,
      maxLuggage: 16,
      description: 'Large group transfers',
      features: ['Up to 16 passengers', '16 large bags', 'Air conditioning', 'Professional driver'],
    ),
  ];

  /// Get all vehicles with their calculated fares for a given distance
  List<VehicleFareResult> getFaresForDistance(double distanceMiles, int passengers) {
    return vehicles
        .where((v) => v.maxPassengers >= passengers)
        .map((v) => VehicleFareResult(
              vehicle: v,
              fare: v.calculateFare(distanceMiles),
              distanceMiles: distanceMiles,
            ))
        .toList();
  }

  /// Calculate fare for a specific vehicle
  double calculateFare(String vehicleKey, double distanceMiles) {
    final vehicle = vehicles.firstWhere(
      (v) => v.key == vehicleKey,
      orElse: () => vehicles.first,
    );
    return vehicle.calculateFare(distanceMiles);
  }

  /// Get vehicle config by key
  VehicleConfig? getVehicle(String key) {
    try {
      return vehicles.firstWhere((v) => v.key == key);
    } catch (_) {
      return null;
    }
  }

  /// Calculate straight-line distance in miles between two lat/lng points
  /// Used as fallback when Google Distance Matrix is unavailable
  static double haversineDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const R = 3958.8; // Earth radius in miles
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRad(lat1)) *
            math.cos(_toRad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return R * c;
  }

  static double _toRad(double deg) => deg * (math.pi / 180);
}

class VehicleFareResult {
  final VehicleConfig vehicle;
  final double fare;
  final double distanceMiles;

  const VehicleFareResult({
    required this.vehicle,
    required this.fare,
    required this.distanceMiles,
  });
}
