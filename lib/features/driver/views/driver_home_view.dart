import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/config/theme.dart';
import '../../../core/widgets/armada_sidebar_nav.dart';
import '../../../data/models/delivery_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/driver_tracking_provider.dart';
import '../../../core/services/navigation_service.dart';
import '../../chat/conversation_inbox_view.dart';
import '../../notifications/notification_center_view.dart';
import '../widgets/pod_capture_sheet.dart';
import '../widgets/stop_failure_dialog.dart';

class DriverHomeView extends StatelessWidget {
  const DriverHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final driver = auth.user;
    final tracking = context.watch<DriverTrackingProvider>();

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
                color: AppTheme.accentTeal,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ARMADA DRIVER',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textMain(context),
                      letterSpacing: 0.4,
                    ),
                  ),
                  Text(
                    'Halo, ${driver?.displayName ?? 'Driver Operasional'}',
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
            tooltip: 'Pesan & Obrolan E2EE',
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
            tooltip: 'Pusat Notifikasi',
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
        onRefresh: () => tracking.loadDriverDeliveries(driverId: driver?.effectiveDriverId),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 108),
          children: [
            // Driver Profile Card (Solid Teal, Clean & Crisp, No Gradient)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.accentTeal,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: tracking.isTracking
                                    ? AppTheme.statusSuccess
                                    : const Color(0xFFF59E0B),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              tracking.isTracking ? 'GPS Aktif' : 'GPS Jeda',
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'ID: ${driver?.effectiveDriverId.isNotEmpty == true ? driver!.effectiveDriverId.substring(0, 8) : "EMP-001"}',
                        style: GoogleFonts.plusJakartaSans(
                          color: const Color(0xFFD1FAE5),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    driver?.displayName ?? 'Driver Utama',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Kode Pegawai: ${driver?.driver?.employeeCode ?? "EMP-DEFAULT-001"} • ${driver?.phone ?? "+628333333333"}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: const Color(0xFFD1FAE5),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Real-time GPS Tracker Live Banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.cardBg(context),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.borderColor(context)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: tracking.isTracking
                          ? AppTheme.statusSuccess
                          : const Color(0xFFF59E0B),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tracking.trackingStatusText,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textMain(context),
                          ),
                        ),
                        Text(
                          tracking.lastSyncTime != null
                              ? 'Sinkron: ${tracking.lastSyncTime!.hour.toString().padLeft(2, '0')}:${tracking.lastSyncTime!.minute.toString().padLeft(2, '0')}:${tracking.lastSyncTime!.second.toString().padLeft(2, '0')} (Ping #${tracking.syncCount})'
                              : 'Menunggu koordinat GPS...',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            color: AppTheme.textSub(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      if (tracking.isTracking) {
                        tracking.stopTracking();
                      } else {
                        tracking.startTracking();
                      }
                    },
                    child: Text(
                      tracking.isTracking ? 'Jeda' : 'Mulai',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w700,
                        color: tracking.isTracking
                            ? AppTheme.statusWarning
                            : AppTheme.statusSuccess,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Section Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'TUGAS PENGIRIMAN HARI INI',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textSub(context),
                    letterSpacing: 0.8,
                  ),
                ),
                Text(
                  '${tracking.assignedDeliveries.length} Pesanan',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.accentTeal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Deliveries List
            if (tracking.assignedDeliveries.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Column(
                    children: [
                      Text(
                        'Tidak ada tugas pending',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: AppTheme.textMain(context),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Semua pesanan distribusi telah selesai.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: AppTheme.textSub(context),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...tracking.assignedDeliveries.map((item) {
                return _buildTaskCard(context, item, tracking);
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskCard(BuildContext context, DeliveryModel item, DriverTrackingProvider tracking) {
    Color statusColor = AppTheme.primaryBlue;
    if (item.status == 'DELIVERED' || item.status == 'COMPLETED') {
      statusColor = AppTheme.accentTeal;
    } else if (item.status == 'ASSIGNED') {
      statusColor = AppTheme.accentAmber;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 18,
                        decoration: BoxDecoration(
                          color: statusColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        item.orderNumber,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: AppTheme.textMain(context),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.softTint(context, statusColor),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      item.status,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.only(left: 14),
                child: Text(
                  item.clientName,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSub(context),
                  ),
                ),
              ),
              const SizedBox(height: 14),

          // Multi-Stop Granular Section or Fallback Single Destination
          if (item.stops.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Titik Singgah (${item.stops.length} Stop)',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textMain(context),
                  ),
                ),
                Text(
                  '${item.stops.where((s) => s.status == 'DELIVERED').length}/${item.stops.length} Selesai',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.statusSuccess,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...item.stops.map((stop) => _buildStopItem(context, item, stop, tracking)),
          ] else ...[
            // Route Destination Fallback
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.isDark(context) ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.borderColor(context)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_on, size: 18, color: AppTheme.statusDanger),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tujuan Pengantaran:',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            color: AppTheme.textSub(context),
                          ),
                        ),
                        Text(
                          item.destination,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textMain(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 14),

          // Action State Machine Button
          _buildActionButton(context, item, tracking),
            ],
          ),
        ),
        Divider(height: 1, color: AppTheme.borderColor(context)),
      ],
    );
  }

  Widget _buildStopItem(
    BuildContext context,
    DeliveryModel delivery,
    DeliveryStop stop,
    DriverTrackingProvider tracking,
  ) {
    Color stopStatusColor = const Color(0xFF64748B);
    String stopStatusText = 'Menunggu';

    if (stop.status == 'DELIVERED' || stop.status == 'COMPLETED') {
      stopStatusColor = AppTheme.statusSuccess;
      stopStatusText = 'Selesai';
    } else if (stop.status == 'EN_ROUTE' || stop.status == 'DEPARTED') {
      stopStatusColor = AppTheme.statusInfo;
      stopStatusText = 'Menuju Lokasi';
    } else if (stop.status == 'ARRIVED') {
      stopStatusColor = const Color(0xFF8B5CF6);
      stopStatusText = 'Tiba di Toko';
    } else if (stop.status == 'UNLOADED' || stop.status == 'UNLOADING') {
      stopStatusColor = const Color(0xFFD97706);
      stopStatusText = 'Bongkar Muat';
    } else if (stop.status == 'FAILED') {
      stopStatusColor = AppTheme.statusDanger;
      stopStatusText = 'Gagal';
    }

    final isDeliveryActive = delivery.status == 'EN_ROUTE' || delivery.status == 'ACCEPTED';

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: stopStatusColor,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${stop.sequence}',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stop.destinationName,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textMain(context),
                      ),
                    ),
                    if (stop.address.isNotEmpty)
                      Text(
                        stop.address,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: AppTheme.textSub(context),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: stopStatusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  stopStatusText,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: stopStatusColor,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(Icons.navigation_rounded, size: 18, color: AppTheme.primaryBlue),
                tooltip: 'Navigasi ke Toko (Maps)',
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                onPressed: () {
                  final lat = stop.latitude ?? -6.2088;
                  final lng = stop.longitude ?? 106.8456;
                  NavigationService.launchNavigation(
                    latitude: lat,
                    longitude: lng,
                    destinationName: stop.destinationName,
                  );
                },
              ),
            ],
          ),

          if (isDeliveryActive) ...[
            const SizedBox(height: 10),
            _buildStopActionButton(context, delivery, stop, tracking),
          ],
            ],
          ),
        ),
        Divider(height: 1, color: AppTheme.borderColor(context)),
      ],
    );
  }

  Widget _buildStopActionButton(
    BuildContext context,
    DeliveryModel delivery,
    DeliveryStop stop,
    DriverTrackingProvider tracking,
  ) {
    if (stop.status == 'PENDING') {
      return SizedBox(
        width: double.infinity,
        height: 38,
        child: ElevatedButton.icon(
          onPressed: () => tracking.executeDepartStop(delivery.id, stop.id),
          icon: const Icon(Icons.directions_car_rounded, size: 16),
          label: const Text('Berangkat ke Toko (Depart)'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.statusInfo,
            visualDensity: VisualDensity.compact,
            textStyle: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ),
      );
    } else if (stop.status == 'EN_ROUTE' || stop.status == 'DEPARTED') {
      return SizedBox(
        width: double.infinity,
        height: 38,
        child: ElevatedButton.icon(
          onPressed: () => tracking.executeArriveStop(delivery.id, stop.id),
          icon: const Icon(Icons.where_to_vote_rounded, size: 16),
          label: const Text('Tiba di Toko (Arrive)'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF8B5CF6),
            visualDensity: VisualDensity.compact,
            textStyle: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ),
      );
    } else if (stop.status == 'ARRIVED') {
      return SizedBox(
        width: double.infinity,
        height: 38,
        child: ElevatedButton.icon(
          onPressed: () => tracking.executeUnloadStop(delivery.id, stop.id),
          icon: const Icon(Icons.inventory_2_outlined, size: 16),
          label: const Text('Mulai Bongkar Muat (Unload)'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFD97706),
            visualDensity: VisualDensity.compact,
            textStyle: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ),
      );
    } else if (stop.status == 'UNLOADED' || stop.status == 'UNLOADING') {
      return Row(
        children: [
          Expanded(
            flex: 2,
            child: SizedBox(
              height: 40,
              child: ElevatedButton.icon(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => PodCaptureSheet(
                      stopId: stop.id,
                      destinationName: stop.destinationName,
                      onSubmit: ({
                        required String receiverName,
                        required Uint8List photoBytes,
                        required Uint8List signatureBytes,
                        String? notes,
                      }) async {
                        final success = await tracking.executeSubmitPod(
                          delivery.id,
                          stop.id,
                          receiverName: receiverName,
                          photoBytes: photoBytes,
                          signatureBytes: signatureBytes,
                          notes: notes,
                        );
                        if (success && context.mounted) {
                          Navigator.of(context).maybePop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Bukti POD berhasil disubmit dan stop selesai!'),
                              backgroundColor: AppTheme.statusSuccess,
                            ),
                          );
                        }
                      },
                    ),
                  );
                },
                icon: const Icon(Icons.camera_alt_rounded, size: 16),
                label: const Text('Bukti POD (Foto & TTD)'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.statusSuccess,
                  textStyle: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 40,
            child: OutlinedButton.icon(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => StopFailureDialog(
                    stopId: stop.id,
                    destinationName: stop.destinationName,
                    onSubmit: ({required String reason, String? notes}) async {
                      final success = await tracking.executeFailStop(
                        delivery.id,
                        stop.id,
                        reason: reason,
                        notes: notes,
                      );
                      if (success && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Laporan kendala stop berhasil dikirim.'),
                            backgroundColor: AppTheme.statusWarning,
                          ),
                        );
                      }
                    },
                  ),
                );
              },
              icon: const Icon(Icons.warning_amber_rounded, size: 16, color: AppTheme.statusDanger),
              label: Text(
                'Kendala',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.statusDanger,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppTheme.statusDanger),
              ),
            ),
          ),
        ],
      );
    } else if (stop.status == 'DELIVERED') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.statusSuccess.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const Icon(Icons.check_circle_rounded, size: 16, color: AppTheme.statusSuccess),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'POD Diterima: ${stop.pod?.receiverName ?? "Penerima Sah"}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.statusSuccess,
                ),
              ),
            ),
          ],
        ),
      );
    } else if (stop.status == 'FAILED') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppTheme.statusDanger.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline_rounded, size: 16, color: AppTheme.statusDanger),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Kendala: ${stop.failReason ?? "Gagal"}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.statusDanger,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildActionButton(BuildContext context, DeliveryModel item, DriverTrackingProvider tracking) {
    if (item.status == 'ASSIGNED') {
      return SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton.icon(
          onPressed: () => tracking.updateDeliveryState(item.id, 'ACCEPTED'),
          icon: const Icon(Icons.check_circle_outline, size: 20),
          label: const Text('Terima Tugas (Accept)'),
          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryBlue),
        ),
      );
    } else if (item.status == 'ACCEPTED') {
      return SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton.icon(
          onPressed: () => tracking.updateDeliveryState(item.id, 'EN_ROUTE'),
          icon: const Icon(Icons.navigation_rounded, size: 20),
          label: const Text('Mulai Perjalanan (En Route)'),
          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.statusInfo),
        ),
      );
    } else if (item.status == 'EN_ROUTE' && item.stops.isEmpty) {
      // Fallback for single delivery with no stops defined
      return SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton.icon(
          onPressed: () => tracking.updateDeliveryState(item.id, 'DELIVERED'),
          icon: const Icon(Icons.task_alt_rounded, size: 20),
          label: const Text('Serah Terima & Selesai (POD)'),
          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.statusSuccess),
        ),
      );
    } else if (item.status == 'DELIVERED' || item.status == 'COMPLETED') {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.statusSuccess.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle_rounded, color: AppTheme.statusSuccess, size: 18),
            const SizedBox(width: 8),
            Text(
              'Pengiriman Selesai',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                color: AppTheme.statusSuccess,
                fontSize: 13,
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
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
}
