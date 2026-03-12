import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:intl/intl.dart';
import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../services/api_service.dart';
import '../../services/fare_calculator_service.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _pickupController = TextEditingController();
  final _destinationController = TextEditingController();
  final _pickupFocusNode = FocusNode();
  final _destinationFocusNode = FocusNode();

  double? _pickupLat, _pickupLng;
  double? _destLat, _destLng;
  DateTime _pickupDate = DateTime.now().add(const Duration(hours: 2));
  int _passengers = 1;
  bool _isLoading = false;

  @override
  void dispose() {
    _pickupController.dispose();
    _destinationController.dispose();
    _pickupFocusNode.dispose();
    _destinationFocusNode.dispose();
    super.dispose();
  }

  void _swapLocations() {
    setState(() {
      final tmpText = _pickupController.text;
      _pickupController.text = _destinationController.text;
      _destinationController.text = tmpText;

      final tmpLat = _pickupLat;
      final tmpLng = _pickupLng;
      _pickupLat = _destLat;
      _pickupLng = _destLng;
      _destLat = tmpLat;
      _destLng = tmpLng;
    });
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _pickupDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppTheme.primaryYellow,
            onPrimary: AppTheme.primaryDark,
          ),
        ),
        child: child!,
      ),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_pickupDate),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppTheme.primaryYellow,
            onPrimary: AppTheme.primaryDark,
          ),
        ),
        child: child!,
      ),
    );
    if (time == null) return;

    setState(() {
      _pickupDate = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _checkPrices() async {
    if (_pickupController.text.isEmpty) {
      _showError('Please enter a pickup location');
      return;
    }
    if (_destinationController.text.isEmpty) {
      _showError('Please enter a destination');
      return;
    }
    if (_pickupLat == null || _destLat == null) {
      _showError('Please select locations from the suggestions');
      return;
    }

    setState(() => _isLoading = true);

    try {
      DistanceResult distanceResult;
      try {
        distanceResult = await ApiService.instance.getDistance(
          originLat: _pickupLat!,
          originLng: _pickupLng!,
          destLat: _destLat!,
          destLng: _destLng!,
        );
      } catch (_) {
        // Fallback to haversine if API unavailable
        final miles = FareCalculatorService.haversineDistance(
          _pickupLat!, _pickupLng!, _destLat!, _destLng!,
        );
        distanceResult = DistanceResult(
          distanceMiles: miles,
          durationMinutes: (miles * 2).round(),
          distanceText: '${miles.toStringAsFixed(1)} mi',
          durationText: '${(miles * 2).round()} mins',
        );
      }

      if (!mounted) return;

      context.pushNamed('vehicles', extra: {
        'pickupAddress': _pickupController.text,
        'destinationAddress': _destinationController.text,
        'pickupLat': _pickupLat!,
        'pickupLng': _pickupLng!,
        'destinationLat': _destLat!,
        'destinationLng': _destLng!,
        'pickupDate': _pickupDate,
        'passengers': _passengers,
        'distanceMiles': distanceResult.distanceMiles,
        'distanceText': distanceResult.distanceText,
        'durationText': distanceResult.durationText,
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: SafeArea(
          child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryYellow,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.local_taxi_rounded,
                        color: AppTheme.primaryDark, size: 22),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Airport Taxi Hub',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => context.pushNamed('my-rides'),
                    icon: const Icon(Icons.receipt_long_rounded,
                        color: Colors.white70),
                    tooltip: 'My Rides',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Hero text
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your airport transfer,\nsorted.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Fixed fares · No surge pricing · Free flight tracking',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      color: Colors.white54,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Booking card
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: Scrollbar(
                  thumbVisibility: true,
                  interactive: true,
                  child: SingleChildScrollView(
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Pickup & destination
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.divider),
                        ),
                        child: Column(
                          children: [
                            _PlacesField(
                              controller: _pickupController,
                              focusNode: _pickupFocusNode,
                              hint: 'Pickup location or airport',
                              icon: Icons.radio_button_checked_rounded,
                              iconColor: AppTheme.success,
                              onPlaceSelected: (lat, lng) {
                                _pickupLat = lat;
                                _pickupLng = lng;
                              },
                            ),
                            const Divider(
                                height: 1, color: AppTheme.divider, indent: 16),
                            _PlacesField(
                              controller: _destinationController,
                              focusNode: _destinationFocusNode,
                              hint: 'Destination or airport',
                              icon: Icons.location_on_rounded,
                              iconColor: AppTheme.error,
                              onPlaceSelected: (lat, lng) {
                                _destLat = lat;
                                _destLng = lng;
                              },
                            ),
                          ],
                        ),
                      ),

                      // Swap button
                      Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8, right: 8),
                          child: GestureDetector(
                            onTap: _swapLocations,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryYellow.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.swap_vert_rounded,
                                      size: 18, color: AppTheme.primaryDark),
                                  SizedBox(width: 4),
                                  Text(
                                    'Swap',
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.primaryDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Date/time row
                      Row(
                        children: [
                          Expanded(
                            child: _InfoTile(
                              icon: Icons.calendar_today_rounded,
                              label: 'Date & Time',
                              value: DateFormat('EEE d MMM, HH:mm')
                                  .format(_pickupDate),
                              onTap: _selectDate,
                            ),
                          ),
                          const SizedBox(width: 12),
                          _PassengerTile(
                            count: _passengers,
                            onChanged: (val) =>
                                setState(() => _passengers = val),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Features row
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _FeatureBadge(
                              icon: Icons.verified_rounded,
                              label: 'Fixed Fares'),
                          _FeatureBadge(
                              icon: Icons.flight_rounded,
                              label: 'Flight Track'),
                          _FeatureBadge(
                              icon: Icons.child_friendly_rounded,
                              label: 'Child Seats'),
                          _FeatureBadge(
                              icon: Icons.star_rounded, label: '5-Star'),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // CTA button
                      ElevatedButton(
                        onPressed: _isLoading
                            ? null
                            : () {
                                FocusManager.instance.primaryFocus?.unfocus();
                                _checkPrices();
                              },
                        child: _isLoading
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: AppTheme.primaryDark,
                                ),
                              )
                            : const Text('Check Prices & Book'),
                      ),

                      const SizedBox(height: 16),

                      // Trust bar
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color:
                              AppTheme.primaryYellow.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.shield_moon_rounded,
                                size: 20, color: AppTheme.primaryDark),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'All rides are fully insured. Free cancellation up to 24 hours before pickup.',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  ),
                ),
              ),
            ),
          ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sub-widgets
// ---------------------------------------------------------------------------

class _PlacesField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final IconData icon;
  final Color iconColor;
  final void Function(double lat, double lng) onPlaceSelected;

  const _PlacesField({
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.icon,
    required this.iconColor,
    required this.onPlaceSelected,
  });

  @override
  Widget build(BuildContext context) {
    return GooglePlaceAutoCompleteTextField(
      textEditingController: controller,
      focusNode: focusNode,
      googleAPIKey: AppConfig.googleApiKey,
      textInputAction: TextInputAction.done,
      inputDecoration: InputDecoration(
        hintText: hint,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        prefixIcon: Icon(icon, color: iconColor, size: 20),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      debounceTime: 300,
      countries: const ['gb'],
      isLatLngRequired: true,
      getPlaceDetailWithLatLng: (Prediction prediction) {
        if (prediction.lat != null && prediction.lng != null) {
          onPlaceSelected(
            double.parse(prediction.lat!),
            double.parse(prediction.lng!),
          );
        }
      },
      itemClick: (Prediction prediction) {
        controller.text = prediction.description ?? '';
        controller.selection = TextSelection.fromPosition(
          TextPosition(offset: controller.text.length),
        );
        focusNode.unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.divider),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppTheme.primaryYellow),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                          fontSize: 11, color: AppTheme.textSecondary)),
                  const SizedBox(height: 2),
                  Text(value,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                size: 18, color: AppTheme.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _PassengerTile extends StatelessWidget {
  final int count;
  final ValueChanged<int> onChanged;

  const _PassengerTile({required this.count, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Column(
        children: [
          const Text('Passengers',
              style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
          const SizedBox(height: 6),
          Row(
            children: [
              _CounterBtn(
                icon: Icons.remove,
                onTap: () => onChanged((count - 1).clamp(1, 16)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  '$count',
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary),
                ),
              ),
              _CounterBtn(
                icon: Icons.add,
                onTap: () => onChanged((count + 1).clamp(1, 16)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CounterBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CounterBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: AppTheme.primaryYellow.withOpacity(0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: AppTheme.primaryDark),
      ),
    );
  }
}

class _FeatureBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FeatureBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppTheme.primaryYellow.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 22, color: AppTheme.primaryYellow),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}
