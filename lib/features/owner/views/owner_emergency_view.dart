import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/config/theme.dart';
import '../../../core/widgets/armada_sidebar_nav.dart';
import '../../../data/models/emergency_model.dart';
import '../../../providers/fleet_provider.dart';

class OwnerEmergencyView extends StatelessWidget {
  const OwnerEmergencyView({super.key});

  @override
  Widget build(BuildContext context) {
    final fleet = context.watch<FleetProvider>();

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBg(context),
      appBar: AppBar(
        backgroundColor: AppTheme.cardBg(context),
        elevation: 0,
        leading: ArmadaSidebarScope.shouldShowMenuButton(context)
            ? const ArmadaDrawerMenuButton()
            : null,
        title: Text(
          'Pusat Peringatan Darurat (SOS)',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 17,
            color: AppTheme.textMain(context),
          ),
        ),
      ),
      body: fleet.emergencies.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                  decoration: BoxDecoration(
                    color: AppTheme.cardBg(context),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.accentBorder(context, AppTheme.accentTeal)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: const BoxDecoration(
                          color: AppTheme.accentTeal,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Semua Armada Dalam Kondisi Aman',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textMain(context),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Tidak ada sinyal SOS darurat aktif saat ini.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: AppTheme.textSub(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 108),
              itemCount: fleet.emergencies.length,
              itemBuilder: (context, idx) {
                final em = fleet.emergencies[idx];
                return _buildEmergencyCard(context, em, fleet);
              },
            ),
    );
  }

  Widget _buildEmergencyCard(BuildContext context, EmergencyModel em, FleetProvider fleet) {
    final isTriggered = em.status == 'TRIGGERED';
    final statusColor = isTriggered ? AppTheme.accentRose : AppTheme.accentTeal;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 3.5,
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              em.emergencyType,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: isTriggered ? AppTheme.accentRose : AppTheme.textMain(context),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppTheme.softTint(context, statusColor),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              em.status,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: statusColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        em.note ?? 'Peringatan darurat otomatis dari aplikasi driver.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: AppTheme.textMain(context),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Driver: ${em.driver?.displayName ?? "Driver #"} (${em.driver?.employeeCode ?? ""})'
                        '${em.driver?.phone != null && em.driver!.phone!.isNotEmpty ? " • ${em.driver!.phone!}" : ""}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSub(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Koordinat GPS: ${em.latitude}, ${em.longitude}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          color: AppTheme.primaryBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (isTriggered) ...[
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () async {
                              final ok = await fleet.resolveEmergency(em.id);
                              if (ok && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Status darurat telah diselesaikan (RESOLVED).'),
                                    backgroundColor: AppTheme.statusSuccess,
                                  ),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.accentTeal,
                              padding: const EdgeInsets.symmetric(vertical: 11),
                            ),
                            child: const Text('Tandai Sebagai Selesai (Resolve)'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Divider(height: 1, color: AppTheme.borderColor(context)),
      ],
    );
  }
}
