import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../models/booking.dart';

class MyRidesScreen extends StatelessWidget {
  const MyRidesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Rides')),
      body: ValueListenableBuilder<Box<Booking>>(
        valueListenable: Hive.box<Booking>('bookings').listenable(),
        builder: (context, box, _) {
          final bookings = box.values.toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

          if (bookings.isEmpty) {
            return const _EmptyState();
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: bookings.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) =>
                _BookingCard(booking: bookings[i]),
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppTheme.primaryYellow.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.local_taxi_rounded,
                size: 40, color: AppTheme.primaryYellow),
          ),
          const SizedBox(height: 16),
          const Text('No rides yet',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary)),
          const SizedBox(height: 8),
          const Text(
            'Your upcoming and past bookings will appear here.',
            style: TextStyle(color: AppTheme.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final Booking booking;

  const _BookingCard({required this.booking});

  Color _statusColor(String status) {
    switch (status) {
      case 'confirmed':
        return AppTheme.success;
      case 'inProgress':
        return AppTheme.warning;
      case 'completed':
        return AppTheme.textSecondary;
      case 'cancelled':
        return AppTheme.error;
      default:
        return AppTheme.textSecondary;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'confirmed':
        return 'Confirmed';
      case 'inProgress':
        return 'In Progress';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return 'Pending';
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (booking.status == 'confirmed' ||
            booking.status == 'inProgress') {
          context.pushNamed('tracking',
              pathParameters: {'bookingId': booking.id});
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Expanded(
                  child: Text(
                    booking.vehicleType
                        .replaceAll('_', ' ')
                        .split(' ')
                        .map((w) => w.isEmpty
                            ? ''
                            : w[0].toUpperCase() + w.substring(1))
                        .join(' '),
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color:
                        _statusColor(booking.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _statusLabel(booking.status),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _statusColor(booking.status),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Route
            _MiniRoute(
                icon: Icons.radio_button_checked_rounded,
                color: AppTheme.success,
                text: booking.pickupAddress),
            const SizedBox(height: 4),
            _MiniRoute(
                icon: Icons.location_on_rounded,
                color: AppTheme.error,
                text: booking.destinationAddress),

            const SizedBox(height: 10),
            const Divider(color: AppTheme.divider, height: 1),
            const SizedBox(height: 10),

            // Footer
            Row(
              children: [
                const Icon(Icons.calendar_today_rounded,
                    size: 14, color: AppTheme.textSecondary),
                const SizedBox(width: 6),
                Text(
                  DateFormat('d MMM yyyy, HH:mm').format(booking.pickupDate),
                  style: const TextStyle(
                      fontSize: 13, color: AppTheme.textSecondary),
                ),
                const Spacer(),
                Text(
                  '£${booking.fare.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryDark,
                  ),
                ),
              ],
            ),

            if (booking.status == 'confirmed' ||
                booking.status == 'inProgress') ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => context.pushNamed('tracking',
                      pathParameters: {'bookingId': booking.id}),
                  icon: const Icon(Icons.map_rounded, size: 18),
                  label: const Text('Track Driver'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MiniRoute extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _MiniRoute(
      {required this.icon, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 8),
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
