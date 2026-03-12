import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../models/booking.dart';

class PassengerDetailsScreen extends StatefulWidget {
  final Booking booking;

  const PassengerDetailsScreen({super.key, required this.booking});

  @override
  State<PassengerDetailsScreen> createState() => _PassengerDetailsScreenState();
}

class _PassengerDetailsScreenState extends State<PassengerDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _flightController;
  final _nameFocusNode = FocusNode();
  final _emailFocusNode = FocusNode();
  final _phoneFocusNode = FocusNode();
  final _flightFocusNode = FocusNode();
  bool _meetGreet = false;
  bool _childSeat = false;
  int _luggage = 0;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.booking.passengerName);
    _emailController =
        TextEditingController(text: widget.booking.passengerEmail);
    _phoneController =
        TextEditingController(text: widget.booking.passengerPhone);
    _flightController =
        TextEditingController(text: widget.booking.flightNumber);
    _meetGreet = widget.booking.meetGreet;
    _childSeat = widget.booking.childSeat;
    _luggage = widget.booking.luggage;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _flightController.dispose();
    _nameFocusNode.dispose();
    _emailFocusNode.dispose();
    _phoneFocusNode.dispose();
    _flightFocusNode.dispose();
    super.dispose();
  }

  void _proceed() {
    if (!_formKey.currentState!.validate()) return;
    final updated = widget.booking.copyWith(
      passengerName: _nameController.text.trim(),
      passengerEmail: _emailController.text.trim(),
      passengerPhone: _phoneController.text.trim(),
      flightNumber: _flightController.text.trim(),
      meetGreet: _meetGreet,
      childSeat: _childSeat,
      luggage: _luggage,
    );
    context.pushNamed('payment', extra: updated);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Passenger Details')),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Form(
          key: _formKey,
          child: Scrollbar(
            thumbVisibility: true,
            interactive: true,
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: const EdgeInsets.all(20),
              children: [
            // Summary card
            _SummaryCard(booking: widget.booking),
            const SizedBox(height: 24),

            // Section — Passenger Info
            _SectionHeader(title: 'Your Details'),
            const SizedBox(height: 12),

            _FormField(
              controller: _nameController,
              focusNode: _nameFocusNode,
              label: 'Full Name',
              icon: Icons.person_rounded,
              validator: (v) =>
                  v == null || v.isEmpty ? 'Please enter your name' : null,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              onFieldSubmitted: (_) =>
                  FocusScope.of(context).requestFocus(_emailFocusNode),
            ),
            const SizedBox(height: 12),
            _FormField(
              controller: _emailController,
              focusNode: _emailFocusNode,
              label: 'Email Address',
              icon: Icons.email_rounded,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              onFieldSubmitted: (_) =>
                  FocusScope.of(context).requestFocus(_phoneFocusNode),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Please enter your email';
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,}$').hasMatch(v)) {
                  return 'Please enter a valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            _FormField(
              controller: _phoneController,
              focusNode: _phoneFocusNode,
              label: 'Mobile Number',
              icon: Icons.phone_rounded,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              onFieldSubmitted: (_) =>
                  FocusScope.of(context).requestFocus(_flightFocusNode),
              validator: (v) =>
                  v == null || v.isEmpty ? 'Please enter your phone' : null,
            ),
            const SizedBox(height: 12),
            _FormField(
              controller: _flightController,
              focusNode: _flightFocusNode,
              label: 'Flight Number (optional)',
              icon: Icons.flight_rounded,
              hint: 'e.g. BA245',
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
            ),

            const SizedBox(height: 24),
            _SectionHeader(title: 'Extras (All Free)'),
            const SizedBox(height: 12),

            // Luggage selector
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.divider),
              ),
              child: Row(
                children: [
                  const Icon(Icons.luggage_rounded,
                      color: AppTheme.primaryYellow),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Luggage Pieces',
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textPrimary)),
                        Text('How many bags?',
                            style: TextStyle(
                                fontSize: 12, color: AppTheme.textSecondary)),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      _SmallBtn(
                          icon: Icons.remove,
                          onTap: () => setState(() =>
                              _luggage = (_luggage - 1).clamp(0, 20))),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text('$_luggage',
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w700)),
                      ),
                      _SmallBtn(
                          icon: Icons.add,
                          onTap: () =>
                              setState(() => _luggage = (_luggage + 1))),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            _ToggleTile(
              icon: Icons.waving_hand_rounded,
              title: 'Meet & Greet',
              subtitle:
                  'Driver waits in arrivals with a name board — FREE',
              value: _meetGreet,
              onChanged: (v) => setState(() => _meetGreet = v),
            ),
            const SizedBox(height: 8),
            _ToggleTile(
              icon: Icons.child_friendly_rounded,
              title: 'Child Seat',
              subtitle: 'Baby/child seat provided — FREE',
              value: _childSeat,
              onChanged: (v) => setState(() => _childSeat = v),
            ),

            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: () {
                FocusManager.instance.primaryFocus?.unfocus();
                _proceed();
              },
              child: const Text('Continue to Payment'),
            ),
            const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sub-widgets
// ---------------------------------------------------------------------------

class _SummaryCard extends StatelessWidget {
  final Booking booking;

  const _SummaryCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primaryDark,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                booking.vehicleType
                    .replaceAll('_', ' ')
                    .split(' ')
                    .map((w) =>
                        w.isEmpty ? '' : w[0].toUpperCase() + w.substring(1))
                    .join(' '),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              Text(
                '£${booking.fare.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryYellow,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _RouteText(
              icon: Icons.radio_button_checked_rounded,
              text: booking.pickupAddress,
              color: AppTheme.success),
          const SizedBox(height: 4),
          _RouteText(
              icon: Icons.location_on_rounded,
              text: booking.destinationAddress,
              color: AppTheme.error),
          const SizedBox(height: 8),
          Text(
            DateFormat('EEEE d MMMM yyyy, HH:mm').format(booking.pickupDate),
            style: const TextStyle(fontSize: 12, color: Colors.white54),
          ),
        ],
      ),
    );
  }
}

class _RouteText extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _RouteText(
      {required this.icon, required this.text, required this.color});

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
            style: const TextStyle(fontSize: 13, color: Colors.white70),
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppTheme.textPrimary,
      ),
    );
  }
}

class _FormField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String label;
  final String? hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;

  const _FormField({
    required this.controller,
    this.focusNode,
    required this.label,
    required this.icon,
    this.hint,
    this.keyboardType,
    this.validator,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.onFieldSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      textInputAction: textInputAction,
      onFieldSubmitted: onFieldSubmitted,
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, size: 20),
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: value
                ? AppTheme.primaryYellow
                : AppTheme.divider,
            width: value ? 2 : 1),
      ),
      child: SwitchListTile(
        secondary: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppTheme.primaryYellow.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppTheme.primaryYellow, size: 20),
        ),
        title: Text(title,
            style: const TextStyle(
                fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
        subtitle: Text(subtitle,
            style: const TextStyle(
                fontSize: 12, color: AppTheme.textSecondary)),
        value: value,
        activeColor: AppTheme.primaryYellow,
        onChanged: onChanged,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14),
      ),
    );
  }
}

class _SmallBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _SmallBtn({required this.icon, required this.onTap});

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
