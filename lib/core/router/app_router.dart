import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/booking.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/vehicle_selection/vehicle_selection_screen.dart';
import '../../screens/passenger_details/passenger_details_screen.dart';
import '../../screens/payment/payment_screen.dart';
import '../../screens/confirmation/confirmation_screen.dart';
import '../../screens/my_rides/my_rides_screen.dart';
import '../../screens/tracking/tracking_screen.dart';
import '../../screens/splash/splash_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/vehicles',
        name: 'vehicles',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return VehicleSelectionScreen(
            pickupAddress: extra['pickupAddress'] as String,
            destinationAddress: extra['destinationAddress'] as String,
            pickupLat: extra['pickupLat'] as double,
            pickupLng: extra['pickupLng'] as double,
            destinationLat: extra['destinationLat'] as double,
            destinationLng: extra['destinationLng'] as double,
            pickupDate: extra['pickupDate'] as DateTime,
            passengers: extra['passengers'] as int,
          );
        },
      ),
      GoRoute(
        path: '/passenger-details',
        name: 'passenger-details',
        builder: (context, state) {
          final booking = state.extra as Booking;
          return PassengerDetailsScreen(booking: booking);
        },
      ),
      GoRoute(
        path: '/payment',
        name: 'payment',
        builder: (context, state) {
          final booking = state.extra as Booking;
          return PaymentScreen(booking: booking);
        },
      ),
      GoRoute(
        path: '/confirmation/:bookingId',
        name: 'confirmation',
        builder: (context, state) {
          final bookingId = state.pathParameters['bookingId']!;
          return ConfirmationScreen(bookingId: bookingId);
        },
      ),
      GoRoute(
        path: '/my-rides',
        name: 'my-rides',
        builder: (context, state) => const MyRidesScreen(),
      ),
      GoRoute(
        path: '/tracking/:bookingId',
        name: 'tracking',
        builder: (context, state) {
          final bookingId = state.pathParameters['bookingId']!;
          return TrackingScreen(bookingId: bookingId);
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Page not found: ${state.error}')),
    ),
  );
});
