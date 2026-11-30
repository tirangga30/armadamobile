import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/config/theme.dart';
import '../../core/services/socket_realtime_service.dart';
import '../../core/widgets/armada_curved_nav_bar.dart';
import '../../core/widgets/armada_sidebar_nav.dart';
import '../../core/widgets/emergency_alert_banner.dart';
import '../../data/models/realtime_envelope.dart';
import '../../providers/fleet_provider.dart';
import 'views/owner_dashboard_view.dart';
import 'views/owner_fleet_view.dart';
import 'views/owner_deliveries_view.dart';
import 'views/owner_emergency_view.dart';
import 'views/owner_profile_view.dart';

class OwnerShell extends StatefulWidget {
  const OwnerShell({super.key});

  @override
  State<OwnerShell> createState() => _OwnerShellState();
}

class _OwnerShellState extends State<OwnerShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _currentIndex = 0;
  RealtimeEmergencyPayload? _activeEmergencyAlert;
  StreamSubscription? _emergencySub;

  final List<Widget> _views = const [
    OwnerDashboardView(),
    OwnerFleetView(),
    OwnerDeliveriesView(),
    OwnerEmergencyView(),
    OwnerProfileView(),
  ];

  @override
  void initState() {
    super.initState();
    // Initial fetch of fleet metrics and emergency alerts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FleetProvider>().fetchAllData();
      try {
        final socketService = context.read<SocketRealtimeService>();
        socketService.connect();
        _emergencySub = socketService.emergencyStream.listen((alert) {
          if (mounted) {
            setState(() {
              _activeEmergencyAlert = alert;
            });
          }
        });
      } catch (e) {
        debugPrint('Socket service connect notice in OwnerShell: $e');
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
    final fleet = context.watch<FleetProvider>();
    final emergencyCount = fleet.activeEmergenciesCount;
    final isDesktop = MediaQuery.of(context).size.width >= 800;

    final sections = [
      ArmadaNavSection(
        title: 'Pemantauan & Operasional',
        items: [
          const ArmadaNavItem(index: 0, label: 'Dashboard'),
          const ArmadaNavItem(index: 2, label: 'Pengiriman & Order'),
          ArmadaNavItem(
            index: 3,
            label: 'Emergency & SOS',
            badgeCount: emergencyCount,
          ),
        ],
      ),
      const ArmadaNavSection(
        title: 'Manajemen Akun & Armada',
        items: [
          ArmadaNavItem(index: 1, label: 'Armada & Peta'),
          ArmadaNavItem(index: 4, label: 'Profil & Pengaturan'),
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
                driverName: _activeEmergencyAlert!.driverName ?? 'Driver Armada',
                emergencyType: _activeEmergencyAlert!.emergencyType,
                onDismiss: () => setState(() => _activeEmergencyAlert = null),
                onViewMap: () {
                  setState(() {
                    _activeEmergencyAlert = null;
                    _currentIndex = 1; // Navigate to fleet map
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
              items: [
                const ArmadaCurvedNavItem(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  label: 'Dashboard',
                ),
                const ArmadaCurvedNavItem(
                  icon: Icons.local_shipping_outlined,
                  activeIcon: Icons.local_shipping_rounded,
                  label: 'Armada',
                ),
                const ArmadaCurvedNavItem(
                  icon: Icons.inventory_2_outlined,
                  activeIcon: Icons.inventory_2_rounded,
                  label: 'Order',
                ),
                ArmadaCurvedNavItem(
                  icon: Icons.warning_amber_rounded,
                  activeIcon: Icons.warning_rounded,
                  label: 'SOS',
                  activeColor: AppTheme.statusDanger,
                  badgeCount: emergencyCount,
                ),
                const ArmadaCurvedNavItem(
                  icon: Icons.person_outline_rounded,
                  activeIcon: Icons.person_rounded,
                  label: 'Profil',
                ),
              ],
            ),
    );
  }
}
