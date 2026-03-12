import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_theme.dart';
import '../../models/booking.dart';
import '../../services/fare_calculator_service.dart';

class VehicleSelectionScreen extends StatefulWidget {
  final String pickupAddress;
  final String destinationAddress;
  final double pickupLat;
  final double pickupLng;
  final double destinationLat;
  final double destinationLng;
  final DateTime pickupDate;
  final int passengers;

  const VehicleSelectionScreen({
    super.key,
    required this.pickupAddress,
    required this.destinationAddress,
    required this.pickupLat,
    required this.pickupLng,
    required this.destinationLat,
    required this.destinationLng,
    required this.pickupDate,
    required this.passengers,
  });

  @override
  State<VehicleSelectionScreen> createState() => _VehicleSelectionScreenState();
}

class _VehicleSelectionScreenState extends State<VehicleSelectionScreen> {
  late double _distanceMiles;
  late List<VehicleFareResult> _results;

  @override
  void initState() {
    super.initState();
    _distanceMiles = FareCalculatorService.haversineDistance(
      widget.pickupLat,
      widget.pickupLng,
      widget.destinationLat,
      widget.destinationLng,
    );
    _results = FareCalculatorService.instance
        .getFaresForDistance(_distanceMiles, widget.passengers);
  }

  void _selectVehicle(VehicleFareResult result) {
    final booking = Booking(
      id: const Uuid().v4(),
      pickupAddress: widget.pickupAddress,
      destinationAddress: widget.destinationAddress,
      pickupLat: widget.pickupLat,
      pickupLng: widget.pickupLng,
      destinationLat: widget.destinationLat,
      destinationLng: widget.destinationLng,
      pickupDate: widget.pickupDate,
      passengers: widget.passengers,
      luggage: 0,
      vehicleType: result.vehicle.key,
      fare: result.fare,
      distanceMiles: _distanceMiles,
    );
    context.pushNamed('passenger-details', extra: booking);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Your Vehicle'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          // Route summary bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _RouteRow(
                  icon: Icons.radio_button_checked_rounded,
                  iconColor: AppTheme.success,
                  text: widget.pickupAddress,
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 11),
                  child: SizedBox(
                    height: 18,
                    child: VerticalDivider(
                        color: AppTheme.divider, thickness: 2, width: 22),
                  ),
                ),
                _RouteRow(
                  icon: Icons.location_on_rounded,
                  iconColor: AppTheme.error,
                  text: widget.destinationAddress,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const SizedBox(width: 22),
                    _Chip(
                      icon: Icons.social_distance_rounded,
                      label: '${_distanceMiles.toStringAsFixed(1)} mi',
                    ),
                    const SizedBox(width: 8),
                    _Chip(
                      icon: Icons.calendar_today_rounded,
                      label: DateFormat('EEE d MMM, HH:mm')
                          .format(widget.pickupDate),
                    ),
                    const SizedBox(width: 8),
                    _Chip(
                      icon: Icons.person_rounded,
                      label: '${widget.passengers} pax',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppTheme.divider),

          // Vehicle list
          Expanded(
            child: Scrollbar(
              thumbVisibility: true,
              interactive: true,
              child: ListView.separated(
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                padding: const EdgeInsets.all(16),
                itemCount: _results.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) =>
                    _VehicleCard(result: _results[i], onTap: _selectVehicle),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RouteRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String text;

  const _RouteRow(
      {required this.icon, required this.iconColor, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppTheme.textPrimary),
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _Chip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppTheme.textSecondary),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _VehicleCard extends StatelessWidget {
  final VehicleFareResult result;
  final void Function(VehicleFareResult) onTap;

  const _VehicleCard({required this.result, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final v = result.vehicle;
    return GestureDetector(
      onTap: () => onTap(result),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.divider),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Vehicle image placeholder
            Container(
              width: 80,
              height: 56,
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.directions_car_rounded,
                  size: 36, color: AppTheme.textSecondary),
            ),
            const SizedBox(width: 14),

            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(v.name,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary)),
                  const SizedBox(height: 4),
                  Text(v.description,
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.textSecondary)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _MiniChip(
                          icon: Icons.person_rounded,
                          label: '${v.maxPassengers}'),
                      const SizedBox(width: 6),
                      _MiniChip(
                          icon: Icons.luggage_rounded,
                          label: '${v.maxLuggage}'),
                      const SizedBox(width: 6),
                      const _MiniChip(
                          icon: Icons.wifi_rounded, label: 'WiFi'),
                    ],
                  ),
                ],
              ),
            ),

            // Price & select
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '£${result.fare.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const Text('fixed fare',
                    style: TextStyle(
                        fontSize: 11, color: AppTheme.textSecondary)),
                const SizedBox(height: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryYellow,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Select',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MiniChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: AppTheme.textSecondary),
        const SizedBox(width: 3),
        Text(label,
            style:
                const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
      ],
    );
  }
}
