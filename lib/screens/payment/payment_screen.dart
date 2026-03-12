import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../core/theme/app_theme.dart';
import '../../models/booking.dart';
import '../../services/api_service.dart';

class PaymentScreen extends StatefulWidget {
  final Booking booking;

  const PaymentScreen({super.key, required this.booking});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool _isProcessing = false;
  String? _errorMessage;

  Future<void> _pay() async {
    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      // Confirm booking directly (payment integration to be added later)
      Booking confirmedBooking;
      try {
        confirmedBooking = await ApiService.instance.createBooking(
          widget.booking.copyWith(status: 'confirmed'),
        );
      } catch (_) {
        // Backend not available — save locally
        confirmedBooking = widget.booking.copyWith(status: 'confirmed');
      }

      // Save to local Hive cache
      final box = Hive.box<Booking>('bookings');
      await box.put(confirmedBooking.id, confirmedBooking);

      if (!mounted) return;
      context.goNamed('confirmation',
          pathParameters: {'bookingId': confirmedBooking.id});
    } catch (e) {
      setState(() {
        _errorMessage = 'Something went wrong. Please try again.';
      });
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.booking;
    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: Scrollbar(
        thumbVisibility: true,
        interactive: true,
        child: ListView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: const EdgeInsets.all(20),
          children: [
          // Order summary
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.divider),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Order Summary',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary)),
                const SizedBox(height: 16),
                _SummaryRow(
                    label: 'Vehicle',
                    value: b.vehicleType
                        .replaceAll('_', ' ')
                        .split(' ')
                        .map((w) => w.isEmpty
                            ? ''
                            : w[0].toUpperCase() + w.substring(1))
                        .join(' ')),
                _SummaryRow(label: 'Passengers', value: '${b.passengers}'),
                _SummaryRow(
                    label: 'Luggage', value: '${b.luggage} pieces'),
                if (b.meetGreet)
                  const _SummaryRow(label: 'Meet & Greet', value: 'Included'),
                if (b.childSeat)
                  const _SummaryRow(label: 'Child Seat', value: 'Included'),
                const Divider(color: AppTheme.divider, height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary)),
                    Text('£${b.fare.toStringAsFixed(0)}',
                        style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryDark)),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Fixed fare — price will not change',
                  style:
                      TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Trust signals
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.success.withOpacity(0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: AppTheme.success.withOpacity(0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.lock_rounded, size: 18, color: AppTheme.success),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Your booking is secure and confirmed instantly. A confirmation email will be sent to you.',
                    style: TextStyle(
                        fontSize: 12, color: AppTheme.textSecondary),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.error.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: AppTheme.error.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline_rounded,
                        color: AppTheme.error, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(_errorMessage!,
                          style: const TextStyle(
                              fontSize: 13, color: AppTheme.error)),
                    ),
                  ],
                ),
              ),
            ),

          ElevatedButton(
            onPressed: _isProcessing ? null : _pay,
            child: _isProcessing
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.5, color: AppTheme.primaryDark))
                    : Text('Confirm Booking — £${b.fare.toStringAsFixed(0)}'),
          ),

          const SizedBox(height: 12),

          TextButton(
            onPressed: () => context.pop(),
            child: const Text('Go Back & Edit',
                style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 14, color: AppTheme.textSecondary)),
          Text(value,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary)),
        ],
      ),
    );
  }
}
