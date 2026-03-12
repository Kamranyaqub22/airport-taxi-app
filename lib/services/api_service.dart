import 'dart:convert';
import 'package:dio/dio.dart';
import '../core/config/app_config.dart';
import '../models/booking.dart';

class ApiService {
  static final ApiService instance = ApiService._();
  late final Dio _dio;

  ApiService._() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
    ));
  }

  /// Get road distance and duration from Google Distance Matrix via backend
  Future<DistanceResult> getDistance({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
  }) async {
    try {
      final response = await _dio.get('/distance', queryParameters: {
        'originLat': originLat,
        'originLng': originLng,
        'destLat': destLat,
        'destLng': destLng,
      });
      return DistanceResult.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException('Failed to get distance: ${e.message}');
    }
  }

  /// Create a Stripe PaymentIntent and return client secret
  Future<String> createPaymentIntent({
    required double amount,
    required String currency,
    required String bookingId,
  }) async {
    try {
      final response = await _dio.post('/payments/create-intent', data: {
        'amount': (amount * 100).round(), // pence
        'currency': currency,
        'bookingId': bookingId,
        'metadata': {'bookingId': bookingId},
      });
      return response.data['clientSecret'] as String;
    } on DioException catch (e) {
      throw ApiException('Payment setup failed: ${e.message}');
    }
  }

  /// Submit a confirmed booking to the backend
  Future<Booking> createBooking(Booking booking) async {
    try {
      final response = await _dio.post('/bookings', data: booking.toJson());
      return Booking.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException('Booking failed: ${e.message}');
    }
  }

  /// Get a single booking by ID
  Future<Booking> getBooking(String bookingId) async {
    try {
      final response = await _dio.get('/bookings/$bookingId');
      return Booking.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException('Failed to fetch booking: ${e.message}');
    }
  }

  /// Fetch all bookings for the current user (by email)
  Future<List<Booking>> getMyBookings(String email) async {
    try {
      final response = await _dio.get('/bookings', queryParameters: {
        'email': email,
      });
      return (response.data as List)
          .map((b) => Booking.fromJson(b))
          .toList();
    } on DioException catch (e) {
      throw ApiException('Failed to fetch bookings: ${e.message}');
    }
  }

  /// Get live driver location for tracking
  Future<DriverLocation?> getDriverLocation(String bookingId) async {
    try {
      final response = await _dio.get('/bookings/$bookingId/driver-location');
      if (response.data == null) return null;
      return DriverLocation.fromJson(response.data);
    } on DioException catch (e) {
      throw ApiException('Failed to get driver location: ${e.message}');
    }
  }
}

class DistanceResult {
  final double distanceMiles;
  final int durationMinutes;
  final String distanceText;
  final String durationText;

  const DistanceResult({
    required this.distanceMiles,
    required this.durationMinutes,
    required this.distanceText,
    required this.durationText,
  });

  factory DistanceResult.fromJson(Map<String, dynamic> json) => DistanceResult(
        distanceMiles: (json['distanceMiles'] as num).toDouble(),
        durationMinutes: json['durationMinutes'] as int,
        distanceText: json['distanceText'] as String,
        durationText: json['durationText'] as String,
      );
}

class DriverLocation {
  final double lat;
  final double lng;
  final String? driverName;
  final String? driverPhone;
  final String? licensePlate;
  final int? etaMinutes;

  const DriverLocation({
    required this.lat,
    required this.lng,
    this.driverName,
    this.driverPhone,
    this.licensePlate,
    this.etaMinutes,
  });

  factory DriverLocation.fromJson(Map<String, dynamic> json) => DriverLocation(
        lat: (json['lat'] as num).toDouble(),
        lng: (json['lng'] as num).toDouble(),
        driverName: json['driverName'],
        driverPhone: json['driverPhone'],
        licensePlate: json['licensePlate'],
        etaMinutes: json['etaMinutes'],
      );
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}
