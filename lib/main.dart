import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'core/config/app_config.dart';
import 'core/config/theme.dart';
import 'core/network/dio_client.dart';
import 'core/services/location_service.dart';
import 'core/services/socket_realtime_service.dart';
import 'core/services/local_outbox_service.dart';
import 'core/storage/secure_storage_service.dart';
import 'data/repositories/armada_api_service.dart';
import 'features/auth/login_screen.dart';
import 'features/driver/driver_shell.dart';
import 'features/owner/owner_shell.dart';
import 'providers/auth_provider.dart';
import 'providers/driver_tracking_provider.dart';
import 'providers/fleet_provider.dart';
import 'providers/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Core singletons
  final storageService = SecureStorageService();
  final dioClient = DioClient(storageService: storageService);
  final apiService = ArmadaApiService(client: dioClient);
  final locationService = LocationService();
  final socketService = SocketRealtimeService(storageService: storageService);
  final outboxService = LocalOutboxService();

  runApp(
    MultiProvider(
      providers: [
        Provider<ArmadaApiService>.value(value: apiService),
        Provider<SocketRealtimeService>.value(value: socketService),
        Provider<LocalOutboxService>.value(value: outboxService),
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => ThemeProvider(
            storageService: storageService,
          ),
        ),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(
            apiService: apiService,
            storageService: storageService,
          )..checkSession(),
        ),
        ChangeNotifierProvider<FleetProvider>(
          create: (_) => FleetProvider(
            apiService: apiService,
            socketService: socketService,
          ),
        ),
        ChangeNotifierProvider<DriverTrackingProvider>(
          create: (_) => DriverTrackingProvider(
            apiService: apiService,
            locationService: locationService,
            socketService: socketService,
            outboxService: outboxService,
          ),
        ),
      ],
      child: const ArmadaMobileApp(),
    ),
  );
}

class ArmadaMobileApp extends StatelessWidget {
  const ArmadaMobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      home: const AuthGate(),
    );
  }
}

/// Dynamic Role-Based Routing Gateway
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.status == AuthStatus.initial ||
        (auth.status == AuthStatus.authenticating && auth.user == null)) {
      return const SplashScreen();
    }

    if (auth.isAuthenticated && auth.user != null) {
      if (auth.isDriver) {
        return const DriverShell();
      } else {
        // OWNER or ADMIN enters the Owner Hub
        return const OwnerShell();
      }
    }

    return const LoginScreen();
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBg(context),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.local_shipping_rounded,
                size: 44,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'ARMADA MOBILE',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppTheme.textMain(context),
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Memuat Sesi Pengguna...',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: AppTheme.textSub(context),
              ),
            ),
            const SizedBox(height: 32),
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                color: AppTheme.primaryBlue,
                strokeWidth: 2.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
