import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../models/booking.dart';

class ConfirmationScreen extends StatelessWidget {
  final String bookingId;

  const ConfirmationScreen({super.key, required this.bookingId});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<Booking>('bookings');
    final booking = box.get(bookingId);

    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),

              // Success icon
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppTheme.success.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_rounded,
                    size: 56, color: AppTheme.success),
              ),
              const SizedBox(height: 24),

              const Text(
                'Booking Confirmed!',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),

              Text(
                'Booking ref: ${bookingId.substring(0, 8).toUpperCase()}',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white54,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 32),

              // Details card
              if (booking != null)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(16),
                    border:
                        Border.all(color: Colors.white.withOpacity(0.1)),
                  ),
                  child: Column(
                    children: [
                      _ConfirmRow(
                        icon: Icons.radio_button_checked_rounded,
                        iconColor: AppTheme.success,
                        label: 'Pickup',
                        value: booking.pickupAddress,
                      ),
                      const SizedBox(height: 12),
                      _ConfirmRow(
                        icon: Icons.location_on_rounded,
                        iconColor: AppTheme.error,
                        label: 'Destination',
                        value: booking.destinationAddress,
                      ),
                      const SizedBox(height: 12),
                      _ConfirmRow(
                        icon: Icons.calendar_today_rounded,
                        iconColor: AppTheme.primaryYellow,
                        label: 'Date & Time',
                        value: DateFormat('EEEE d MMMM yyyy, HH:mm')
                            .format(booking.pickupDate),
                      ),
                      const SizedBox(height: 12),
                      _ConfirmRow(
                        icon: Icons.payments_rounded,
                        iconColor: AppTheme.primaryYellow,
                        label: 'Fare Paid',
                        value: '£${booking.fare.toStringAsFixed(0)} (fixed)',
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 16),

              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryYellow.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.email_rounded,
                        color: AppTheme.primaryYellow, size: 18),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'A confirmation email has been sent to you with all details.',
                        style: TextStyle(
                            fontSize: 12, color: Colors.white70),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Actions
              if (booking != null) ...[
                ElevatedButton.icon(
                  onPressed: () => context.pushNamed('tracking',
                      pathParameters: {'bookingId': bookingId}),
                  icon: const Icon(Icons.map_rounded),
                  label: const Text('Track My Ride'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryYellow,
                    foregroundColor: AppTheme.primaryDark,
                    minimumSize: const Size(double.infinity, 54),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              OutlinedButton(
                onPressed: () => context.go('/home'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white24),
                  minimumSize: const Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Back to Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConfirmRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _ConfirmRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      fontSize: 11, color: Colors.white38)),
              const SizedBox(height: 2),
              Text(value,
                  style: const TextStyle(
                      fontSize: 13,
                      color: Colors.white,
                      fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ],
    );
  }
}
