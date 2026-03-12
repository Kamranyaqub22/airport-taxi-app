import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'models/booking.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Init Hive local storage
  await Hive.initFlutter();
  Hive.registerAdapter(BookingAdapter());
  await Hive.openBox<Booking>('bookings');

  runApp(const ProviderScope(child: AirportTaxiApp()));
}

class AirportTaxiApp extends ConsumerWidget {
  const AirportTaxiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Airport Taxi Hub',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
