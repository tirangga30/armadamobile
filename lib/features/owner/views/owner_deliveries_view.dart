import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/config/theme.dart';
import '../../../core/widgets/armada_sidebar_nav.dart';
import '../../../data/models/delivery_model.dart';
import '../../../data/models/create_delivery_dto.dart';
import '../../../providers/fleet_provider.dart';
import '../widgets/create_delivery_modal_sheet.dart';
import 'owner_delivery_detail_view.dart';

class OwnerDeliveriesView extends StatefulWidget {
  const OwnerDeliveriesView({super.key});

  @override
  State<OwnerDeliveriesView> createState() => _OwnerDeliveriesViewState();
}

class _OwnerDeliveriesViewState extends State<OwnerDeliveriesView> {
  String _statusFilter = 'ALL';

  @override
  Widget build(BuildContext context) {
    final fleet = context.watch<FleetProvider>();

    final deliveries = fleet.deliveries.where((d) {
      if (_statusFilter == 'ALL') return true;
      return d.status == _statusFilter;
    }).toList();

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBg(context),
      appBar: AppBar(
        backgroundColor: AppTheme.cardBg(context),
        elevation: 0,
        leading: ArmadaSidebarScope.shouldShowMenuButton(context)
            ? const ArmadaDrawerMenuButton()
            : null,
        title: Text(
          'Manajemen Pengiriman',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 17,
            color: AppTheme.textMain(context),
          ),
        ),
      ),
      body: Column(
        children: [
          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                _buildChip('ALL', 'Semua (${fleet.deliveries.length})'),
                _buildChip('ASSIGNED', 'Assigned'),
                _buildChip('EN_ROUTE', 'Dalam Rute'),
                _buildChip('DELIVERED', 'Terkirim'),
                _buildChip('COMPLETED', 'Selesai'),
              ],
            ),
          ),

          Expanded(
            child: deliveries.isEmpty
                ? Center(
                    child: Text(
                      'Tidak ada order pengiriman.',
                      style: GoogleFonts.plusJakartaSans(
                        color: AppTheme.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      8,
                      20,
                      145 + MediaQuery.of(context).padding.bottom,
                    ),
                    itemCount: deliveries.length,
                    itemBuilder: (context, idx) {
                      final item = deliveries[idx];
                      return _buildDeliveryCard(context, item);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: 78 + MediaQuery.of(context).padding.bottom),
        child: FloatingActionButton.extended(
          onPressed: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => CreateDeliveryModalSheet(
                onSubmit: (CreateDeliveryDto dto) async {
                  try {
                    final created = await fleet.createDelivery(dto);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Surat Jalan ${created.orderNumber} berhasil diterbitkan!'),
                          backgroundColor: AppTheme.statusSuccess,
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Gagal menerbitkan Surat Jalan: $e'),
                          backgroundColor: AppTheme.statusDanger,
                        ),
                      );
                    }
                    rethrow;
                  }
                },
              ),
            );
          },
          icon: const Icon(Icons.add_rounded, color: Colors.white),
          label: Text(
            'Buat Pengiriman Baru',
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          backgroundColor: AppTheme.primaryBlue,
        ),
      ),
    );
  }

  Widget _buildChip(String val, String label) {
    final isSelected = _statusFilter == val;
    final isDark = AppTheme.isDark(context);

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        selected: isSelected,
        label: Text(label),
        labelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected
              ? Colors.white
              : (isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondary),
        ),
        backgroundColor: AppTheme.cardBg(context),
        selectedColor: AppTheme.primaryBlue,
        side: BorderSide(
          color: isSelected ? AppTheme.primaryBlue : AppTheme.borderColor(context),
        ),
        showCheckmark: false,
        onSelected: (_) => setState(() => _statusFilter = val),
      ),
    );
  }

  Widget _buildDeliveryCard(BuildContext context, DeliveryModel item) {
    Color statusColor = AppTheme.primaryBlue;
    if (item.status == 'DELIVERED' || item.status == 'COMPLETED') {
      statusColor = AppTheme.accentTeal;
    } else if (item.status == 'ASSIGNED') {
      statusColor = AppTheme.accentAmber;
    }

    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => OwnerDeliveryDetailView(delivery: item),
          ),
        );
      },
      child: Column(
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
                            Text(
                              item.orderNumber,
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                                color: AppTheme.textMain(context),
                              ),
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
                        const SizedBox(height: 3),
                        Text(
                          item.clientName,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textSub(context),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: AppTheme.primaryBlue,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                item.origin,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: AppTheme.textSub(context),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: AppTheme.accentRose,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                item.destination,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textMain(context),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item.assignedDriver ?? 'Belum Ada Driver',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textMain(context),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${item.totalItems} Barang • ${item.totalWeightKg.toInt()} kg',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                color: AppTheme.textSub(context),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 1, color: AppTheme.borderColor(context)),
        ],
      ),
    );
  }
}
