import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/config/theme.dart';
import '../../../core/widgets/armada_sidebar_nav.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/theme_provider.dart';

class OwnerProfileView extends StatelessWidget {
  const OwnerProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final themeProvider = context.watch<ThemeProvider>();
    final isDark = AppTheme.isDark(context);
    final bottomPad = 128 + MediaQuery.of(context).padding.bottom;

    final displayName = user?.displayName ?? 'Owner Armada';
    final initial = displayName.trim().isNotEmpty
        ? displayName.trim()[0].toUpperCase()
        : 'O';

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBg(context),
      appBar: AppBar(
        backgroundColor: AppTheme.cardBg(context),
        elevation: 0,
        leading: ArmadaSidebarScope.shouldShowMenuButton(context)
            ? const ArmadaDrawerMenuButton()
            : null,
        title: Text(
          'Profil',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800,
            fontSize: 18,
            color: AppTheme.textMain(context),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: AppTheme.borderColor(context)),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, 24, 20, bottomPad),
        children: [
          // Centered Minimalist Avatar & Identity Header
          Center(
            child: Column(
              children: [
                Container(
                  width: 76,
                  height: 76,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppTheme.softTint(context, AppTheme.primaryBlue),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppTheme.primaryBlue,
                      width: 2.2,
                    ),
                  ),
                  child: Text(
                    initial,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  displayName,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textMain(context),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user?.email ?? 'owner@armada.local',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: AppTheme.textSub(context),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.softTint(context, AppTheme.primaryBlue),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    user?.role ?? 'OWNER',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // Segmented Theme Mode Selector
          Text(
            'Tampilan Aplikasi',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppTheme.textSub(context),
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppTheme.cardBg(context),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.borderColor(context)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildThemeOption(
                    context: context,
                    label: 'Mode Cerah',
                    isSelected: !isDark,
                    accentColor: AppTheme.primaryBlue,
                    onTap: () {
                      if (isDark) themeProvider.toggleTheme();
                    },
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: _buildThemeOption(
                    context: context,
                    label: 'Mode Gelap',
                    isSelected: isDark,
                    accentColor: AppTheme.primaryBlue,
                    onTap: () {
                      if (!isDark) themeProvider.toggleTheme();
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // Unified Clean Info List (Box-free Divider Rows)
          Text(
            'DETAIL AKUN & OPERASIONAL',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppTheme.textSub(context),
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 6),
          _buildInfoRow(context, 'Organisasi', 'Armada Distribution Corp'),
          Divider(height: 1, color: AppTheme.borderColor(context)),
          _buildInfoRow(context, 'Username', user?.username ?? '-'),
          Divider(height: 1, color: AppTheme.borderColor(context)),
          _buildInfoRow(context, 'Email', user?.email ?? 'owner@armada.local'),
          Divider(height: 1, color: AppTheme.borderColor(context)),
          _buildInfoRow(context, 'Nomor Telepon', user?.phone ?? '+628222222222'),
          Divider(height: 1, color: AppTheme.borderColor(context)),
          _buildInfoRow(context, 'Pusat Distribusi', 'Hub Cakung & Sudirman HQ'),
          Divider(height: 1, color: AppTheme.borderColor(context)),
          _buildInfoRow(context, 'Hotline Darurat', '(021) 5088-7200'),

          const SizedBox(height: 24),

          // Logout Button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () => _confirmLogout(context, auth),
              style: OutlinedButton.styleFrom(
                backgroundColor: AppTheme.softTint(context, AppTheme.accentRose),
                side: BorderSide(color: AppTheme.accentBorder(context, AppTheme.accentRose)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Keluar dari Sesi Owner',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.accentRose,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeOption({
    required BuildContext context,
    required String label,
    required bool isSelected,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? accentColor : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: isSelected ? Colors.white : AppTheme.textSub(context),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              color: AppTheme.textSub(context),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppTheme.textMain(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardBg(context),
        title: Text(
          'Keluar dari Sesi Owner?',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            color: AppTheme.textMain(context),
          ),
        ),
        content: Text(
          'Anda akan keluar dari dashboard Owner Hub.',
          style: GoogleFonts.plusJakartaSans(color: AppTheme.textSub(context)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              auth.logout();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.statusDanger),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}
