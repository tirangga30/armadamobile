import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/config/theme.dart';
import '../../core/services/socket_realtime_service.dart';
import '../../core/widgets/armada_curved_nav_bar.dart';
import '../../core/widgets/armada_sidebar_nav.dart';
import '../../core/widgets/emergency_alert_banner.dart';
import '../../data/models/realtime_envelope.dart';
import '../../providers/auth_provider.dart';
import '../../providers/driver_tracking_provider.dart';
import 'views/driver_home_view.dart';
import 'views/driver_tracking_view.dart';
import 'views/driver_sos_view.dart';
import 'views/driver_profile_view.dart';

class DriverShell extends StatefulWidget {
  const DriverShell({super.key});

  @override
  State<DriverShell> createState() => _DriverShellState();
}

class _DriverShellState extends State<DriverShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _currentIndex = 0;
  RealtimeEmergencyPayload? _activeEmergencyAlert;
  StreamSubscription? _emergencySub;

  final List<Widget> _views = const [
    DriverHomeView(),
    DriverTrackingView(),
    DriverSosView(),
    DriverProfileView(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<AuthProvider>().user;
      final driverProvider = context.read<DriverTrackingProvider>();
      driverProvider.loadDriverDeliveries(driverId: user?.effectiveDriverId);
      driverProvider.checkActiveEmergency();
      // Auto-start GPS tracking on driver login as recommended in PRD
      driverProvider.startTracking();

      try {
        final socketService = context.read<SocketRealtimeService>();
        socketService.connect();
        final driverId = user?.effectiveDriverId;
        if (driverId != null && driverId.isNotEmpty) {
          socketService.joinRoom('driver:$driverId');
        }
        _emergencySub = socketService.emergencyStream.listen((alert) {
          if (mounted) {
            setState(() {
              _activeEmergencyAlert = alert;
            });
          }
        });
      } catch (e) {
        debugPrint('Socket service connect notice in DriverShell: $e');
      }
    });
  }

  @override
  void dispose() {
    _emergencySub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 800;

    const sections = [
      ArmadaNavSection(
        title: 'Operasional Driver',
        items: [
          ArmadaNavItem(index: 0, label: 'Daftar Tugas'),
          ArmadaNavItem(index: 1, label: 'Pelacakan GPS'),
          ArmadaNavItem(index: 2, label: 'Laporan SOS'),
        ],
      ),
      ArmadaNavSection(
        title: 'Akun & Pengaturan',
        items: [
          ArmadaNavItem(index: 3, label: 'Profil & Tema'),
        ],
      ),
    ];

    void selectTab(int index, {bool closeDrawer = false}) {
      setState(() => _currentIndex = index);
      if (closeDrawer) {
        Navigator.of(context).pop();
      }
    }

    final mainContent = ArmadaSidebarScope(
      openDrawer: () => _scaffoldKey.currentState?.openDrawer(),
      showMenuButton: false,
      child: Stack(
        children: [
          IndexedStack(
            index: _currentIndex,
            children: _views,
          ),
          if (_activeEmergencyAlert != null)
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              left: 0,
              right: 0,
              child: EmergencyAlertBanner(
                driverName: _activeEmergencyAlert!.driverName ?? 'Pusat Armada',
                emergencyType: _activeEmergencyAlert!.emergencyType,
                onDismiss: () => setState(() => _activeEmergencyAlert = null),
                onViewMap: () {
                  setState(() {
                    _activeEmergencyAlert = null;
                    _currentIndex = 2; // SOS view
                  });
                },
              ),
            ),
        ],
      ),
    );

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppTheme.scaffoldBg(context),
      extendBody: !isDesktop,
      body: isDesktop
          ? Row(
              children: [
                SizedBox(
                  width: 256,
                  child: ArmadaSidebarNav(
                    sections: sections,
                    selectedIndex: _currentIndex,
                    accentColor: AppTheme.primaryBlue,
                    onItemSelected: (index) => selectTab(index),
                  ),
                ),
                VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: AppTheme.borderColor(context),
                ),
                Expanded(child: mainContent),
              ],
            )
          : mainContent,
      bottomNavigationBar: isDesktop
          ? null
          : ArmadaCurvedNavBar(
              currentIndex: _currentIndex,
              onTap: (index) => selectTab(index),
              defaultActiveColor: AppTheme.primaryBlue,
              items: const [
                ArmadaCurvedNavItem(
                  icon: Icons.assignment_outlined,
                  activeIcon: Icons.assignment_rounded,
                  label: 'Tugas',
                ),
                ArmadaCurvedNavItem(
                  icon: Icons.location_on_outlined,
                  activeIcon: Icons.location_on_rounded,
                  label: 'GPS',
                ),
                ArmadaCurvedNavItem(
                  icon: Icons.warning_amber_rounded,
                  activeIcon: Icons.warning_rounded,
                  label: 'SOS',
                  activeColor: AppTheme.statusDanger,
                ),
                ArmadaCurvedNavItem(
                  icon: Icons.person_outline_rounded,
                  activeIcon: Icons.person_rounded,
                  label: 'Profil',
                ),
              ],
            ),
    );
  }
}
