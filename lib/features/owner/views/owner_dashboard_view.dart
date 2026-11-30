import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/config/theme.dart';
import '../../../core/widgets/armada_sidebar_nav.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/fleet_provider.dart';
import '../../chat/conversation_inbox_view.dart';
import '../../notifications/notification_center_view.dart';

class OwnerDashboardView extends StatelessWidget {
  const OwnerDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final fleet = context.watch<FleetProvider>();

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBg(context),
      appBar: AppBar(
        backgroundColor: AppTheme.cardBg(context),
        elevation: 0,
        toolbarHeight: 68,
        leading: ArmadaSidebarScope.shouldShowMenuButton(context)
            ? const ArmadaDrawerMenuButton()
            : null,
        title: Row(
          children: [
            Container(
              width: 4,
              height: 30,
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ARMADA OWNER',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textMain(context),
                      letterSpacing: 0.4,
                    ),
                  ),
                  Text(
                    'Halo, ${auth.user?.displayName ?? 'Pusat Distribusi'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: AppTheme.textSub(context),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          _buildHeaderAction(
            context: context,
            icon: Icons.chat_bubble_outline_rounded,
            tooltip: 'Obrolan E2EE',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ConversationInboxView()),
              );
            },
          ),
          const SizedBox(width: 8),
          _buildHeaderAction(
            context: context,
            icon: Icons.notifications_outlined,
            tooltip: 'Notifikasi',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationCenterView()),
              );
            },
          ),
          const SizedBox(width: 16),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: AppTheme.borderColor(context)),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => fleet.fetchAllData(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 112),
          children: [
            // Hero Summary Banner (Clean Solid Indigo, Borderless)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFF34D399),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Sistem Aktif & Terhubung',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white.withValues(alpha: 0.92),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${fleet.onlineDrivers}/${fleet.totalDrivers} Online',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Ringkasan Operasional',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${fleet.activeDeliveriesCount} pengiriman aktif • ${fleet.availableDrivers} driver siap bertugas',
                    style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFFE0E7FF),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // Emergency Warning Strip if active (No heavy box)
            if (fleet.activeEmergenciesCount > 0) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppTheme.softTint(context, AppTheme.accentRose),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppTheme.accentRose,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Ada ${fleet.activeEmergenciesCount} sinyal darurat SOS aktif!',
                        style: GoogleFonts.plusJakartaSans(
                          color: AppTheme.accentRose,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Box-free Open Typographic Metrics (Hairline Crosshair Grid)
            Text(
              'RINGKASAN ARMADA',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.textSub(context),
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildOpenMetric(
                    context: context,
                    title: 'Total Driver',
                    value: '${fleet.totalDrivers}',
                    subtitle: '${fleet.onlineDrivers} Online',
                    accentColor: AppTheme.primaryBlue,
                  ),
                ),
                Container(
                  width: 1,
                  height: 62,
                  color: AppTheme.borderColor(context),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 18),
                    child: _buildOpenMetric(
                      context: context,
                      title: 'Driver Siap',
                      value: '${fleet.availableDrivers}',
                      subtitle: 'Tersedia tugas',
                      accentColor: AppTheme.accentTeal,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Divider(height: 1, color: AppTheme.borderColor(context)),
            ),
            Row(
              children: [
                Expanded(
                  child: _buildOpenMetric(
                    context: context,
                    title: 'Pengiriman',
                    value: '${fleet.activeDeliveriesCount}',
                    subtitle: '${fleet.deliveringDrivers} Dalam rute',
                    accentColor: AppTheme.accentViolet,
                  ),
                ),
                Container(
                  width: 1,
                  height: 62,
                  color: AppTheme.borderColor(context),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 18),
                    child: _buildOpenMetric(
                      context: context,
                      title: 'Sinyal SOS',
                      value: '${fleet.activeEmergenciesCount}',
                      subtitle: fleet.activeEmergenciesCount == 0
                          ? 'Semua aman'
                          : 'Tindakan diperlukan',
                      accentColor: fleet.activeEmergenciesCount == 0
                          ? AppTheme.accentSky
                          : AppTheme.accentRose,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // Driver List Section (Clean Divider-Separated Rows, No Boxes)
            Text(
              'DAFTAR DRIVER (${fleet.drivers.length})',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.textSub(context),
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 10),

            if (fleet.drivers.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Center(
                  child: Text(
                    'Belum ada driver terdaftar.',
                    style: GoogleFonts.plusJakartaSans(
                      color: AppTheme.textSub(context),
                      fontSize: 13,
                    ),
                  ),
                ),
              )
            else
              ...List.generate(fleet.drivers.length, (index) {
                final drv = fleet.drivers[index];
                final isAvailable = drv.operationalStatus == 'AVAILABLE';
                final isDelivering = drv.operationalStatus == 'ON_DELIVERY' ||
                    drv.operationalStatus == 'IN_TRANSIT';
                final badgeColor = isAvailable
                    ? AppTheme.accentTeal
                    : (isDelivering ? AppTheme.primaryBlue : AppTheme.textSub(context));
                final initial = drv.driverName.trim().isNotEmpty
                    ? drv.driverName.trim()[0].toUpperCase()
                    : 'D';

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppTheme.softTint(context, badgeColor),
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              initial,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: badgeColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  drv.driverName,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14.5,
                                    color: AppTheme.textMain(context),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Kode: ${drv.employeeCode}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    color: AppTheme.textSub(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.softTint(context, badgeColor),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              isAvailable ? 'Tersedia' : drv.operationalStatus,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: badgeColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (index < fleet.drivers.length - 1)
                      Divider(height: 1, color: AppTheme.borderColor(context)),
                  ],
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderAction({
    required BuildContext context,
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppTheme.scaffoldBg(context),
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(11),
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: AppTheme.borderColor(context)),
            ),
            child: Icon(
              icon,
              size: 19,
              color: AppTheme.textMain(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOpenMetric({
    required BuildContext context,
    required String title,
    required String value,
    required String subtitle,
    required Color accentColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: accentColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 7),
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSub(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            color: AppTheme.textMain(context),
            height: 1.05,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: accentColor,
          ),
        ),
      ],
    );
  }
}
