import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../models/booking.dart';
import '../../services/api_service.dart';

class TrackingScreen extends StatefulWidget {
  final String bookingId;

  const TrackingScreen({super.key, required this.bookingId});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  GoogleMapController? _mapController;
  Timer? _pollTimer;

  Booking? _booking;
  DriverLocation? _driverLocation;
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};

  @override
  void initState() {
    super.initState();
    _loadBooking();
    _startPolling();
  }

  void _loadBooking() {
    final box = Hive.box<Booking>('bookings');
    setState(() => _booking = box.get(widget.bookingId));
  }

  void _startPolling() {
    // Poll driver location every 10 seconds
    _pollTimer = Timer.periodic(const Duration(seconds: 10), (_) async {
      await _fetchDriverLocation();
    });
    _fetchDriverLocation(); // immediate first call
  }

  Future<void> _fetchDriverLocation() async {
    try {
      final location =
          await ApiService.instance.getDriverLocation(widget.bookingId);
      if (!mounted) return;
      setState(() {
        _driverLocation = location;
        _updateMapMarkers();
      });
    } catch (_) {
      // Silently fail — driver location is best effort
    }
  }

  void _updateMapMarkers() {
    if (_booking == null) return;
    final markers = <Marker>{};

    // Pickup marker
    markers.add(Marker(
      markerId: const MarkerId('pickup'),
      position: LatLng(_booking!.pickupLat, _booking!.pickupLng),
      icon:
          BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      infoWindow: InfoWindow(
        title: 'Pickup',
        snippet: _booking!.pickupAddress,
      ),
    ));

    // Destination marker
    markers.add(Marker(
      markerId: const MarkerId('destination'),
      position:
          LatLng(_booking!.destinationLat, _booking!.destinationLng),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      infoWindow: InfoWindow(
        title: 'Destination',
        snippet: _booking!.destinationAddress,
      ),
    ));

    // Driver marker
    if (_driverLocation != null) {
      markers.add(Marker(
        markerId: const MarkerId('driver'),
        position: LatLng(_driverLocation!.lat, _driverLocation!.lng),
        icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueYellow),
        infoWindow: InfoWindow(
          title: _driverLocation!.driverName ?? 'Your Driver',
          snippet: _driverLocation!.licensePlate,
        ),
      ));

      // Animate camera to driver
      _mapController?.animateCamera(
        CameraUpdate.newLatLng(
            LatLng(_driverLocation!.lat, _driverLocation!.lng)),
      );
    }

    setState(() => _markers = markers);
  }

  void _callDriver() {
    if (_driverLocation?.driverPhone == null) return;
    launchUrl(Uri.parse('tel:${_driverLocation!.driverPhone!}'));
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_booking == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Track Ride')),
        body: const Center(child: Text('Booking not found')),
      );
    }

    final initialPosition = LatLng(
      (_booking!.pickupLat + _booking!.destinationLat) / 2,
      (_booking!.pickupLng + _booking!.destinationLng) / 2,
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => context.pop(),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.1), blurRadius: 8)
              ],
            ),
            child: const Icon(Icons.arrow_back_rounded,
                color: AppTheme.primaryDark),
          ),
        ),
      ),
      body: Stack(
        children: [
          // Google Map
          GoogleMap(
            onMapCreated: (controller) {
              _mapController = controller;
              _updateMapMarkers();
            },
            initialCameraPosition: CameraPosition(
              target: initialPosition,
              zoom: 12,
            ),
            markers: _markers,
            polylines: _polylines,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
          ),

          // Bottom info panel
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Drag handle
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppTheme.divider,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),

                  if (_driverLocation != null) ...[
                    // Driver info
                    Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryYellow.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.person_rounded,
                              size: 28, color: AppTheme.primaryYellow),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _driverLocation!.driverName ??
                                    'Your Driver',
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textPrimary),
                              ),
                              if (_driverLocation!.licensePlate != null)
                                Text(
                                  _driverLocation!.licensePlate!,
                                  style: const TextStyle(
                                      fontSize: 13,
                                      color: AppTheme.textSecondary),
                                ),
                              if (_driverLocation!.etaMinutes != null)
                                Text(
                                  'ETA: ${_driverLocation!.etaMinutes} minutes',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.success,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (_driverLocation?.driverPhone != null)
                          GestureDetector(
                            onTap: _callDriver,
                            child: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppTheme.success,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.phone_rounded,
                                  color: Colors.white, size: 22),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(color: AppTheme.divider),
                    const SizedBox(height: 12),
                  ] else ...[
                    // Waiting for driver
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryYellow.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppTheme.primaryYellow,
                            ),
                          ),
                          SizedBox(width: 12),
                          Text(
                            'Waiting for driver to be assigned...',
                            style: TextStyle(
                                fontSize: 13,
                                color: AppTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Route summary
                  _MiniRouteRow(
                    icon: Icons.radio_button_checked_rounded,
                    color: AppTheme.success,
                    text: _booking!.pickupAddress,
                  ),
                  const SizedBox(height: 6),
                  _MiniRouteRow(
                    icon: Icons.location_on_rounded,
                    color: AppTheme.error,
                    text: _booking!.destinationAddress,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniRouteRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _MiniRouteRow(
      {required this.icon, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                fontSize: 13, color: AppTheme.textSecondary),
          ),
        ),
      ],
    );
  }
}
