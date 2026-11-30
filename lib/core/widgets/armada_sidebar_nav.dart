import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme.dart';

class ArmadaNavItem {
  final int index;
  final String label;
  final int badgeCount;

  const ArmadaNavItem({
    required this.index,
    required this.label,
    this.badgeCount = 0,
  });
}

class ArmadaNavSection {
  final String title;
  final List<ArmadaNavItem> items;

  const ArmadaNavSection({
    required this.title,
    required this.items,
  });
}

/// Provides drawer-opening access to nested Scaffold AppBars inside OwnerShell / DriverShell.
class ArmadaSidebarScope extends InheritedWidget {
  final VoidCallback openDrawer;
  final bool showMenuButton;

  const ArmadaSidebarScope({
    super.key,
    required this.openDrawer,
    required this.showMenuButton,
    required super.child,
  });

  static ArmadaSidebarScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ArmadaSidebarScope>();
  }

  static bool shouldShowMenuButton(BuildContext context) {
    return maybeOf(context)?.showMenuButton ?? false;
  }

  @override
  bool updateShouldNotify(ArmadaSidebarScope oldWidget) {
    return showMenuButton != oldWidget.showMenuButton;
  }
}

/// Leading menu button for child AppBars when hosted in mobile Drawer mode.
class ArmadaDrawerMenuButton extends StatelessWidget {
  const ArmadaDrawerMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = ArmadaSidebarScope.maybeOf(context);
    if (scope == null || !scope.showMenuButton) {
      return const SizedBox.shrink();
    }
    return IconButton(
      icon: Icon(
        Icons.menu_rounded,
        color: AppTheme.textMain(context),
        size: 22,
      ),
      tooltip: 'Menu Navigasi',
      onPressed: scope.openDrawer,
    );
  }
}

/// Minimalist grouped vertical sidebar/drawer navigation without icon clutter.
class ArmadaSidebarNav extends StatelessWidget {
  final List<ArmadaNavSection> sections;
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;
  final Color accentColor;

  const ArmadaSidebarNav({
    super.key,
    required this.sections,
    required this.selectedIndex,
    required this.onItemSelected,
    this.accentColor = AppTheme.primaryBlue,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = AppTheme.borderColor(context);

    return Container(
      color: AppTheme.cardBg(context),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 20),
        itemCount: sections.length,
        separatorBuilder: (_, _) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Divider(height: 1, thickness: 1, color: borderColor),
        ),
        itemBuilder: (context, sectionIndex) {
          final section = sections[sectionIndex];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
                child: Text(
                  section.title.toUpperCase(),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                    color: AppTheme.textSub(context),
                  ),
                ),
              ),
              ...section.items.map((item) {
                final isSelected = item.index == selectedIndex;
                return InkWell(
                  onTap: () => onItemSelected(item.index),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    child: Row(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          width: 3.5,
                          height: 22,
                          decoration: BoxDecoration(
                            color: isSelected ? accentColor : Colors.transparent,
                            borderRadius: const BorderRadius.horizontal(
                              right: Radius.circular(4),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16.5),
                        Expanded(
                          child: Text(
                            item.label,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14.5,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected
                                  ? accentColor
                                  : AppTheme.textMain(context),
                            ),
                          ),
                        ),
                        if (item.badgeCount > 0) ...[
                          Container(
                            margin: const EdgeInsets.only(right: 18),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.statusDanger,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${item.badgeCount}',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
