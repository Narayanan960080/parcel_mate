import 'package:flutter/material.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';

class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final navBg     = isDark ? AppTheme.cardBg       : AppTheme.lightCardBg;
    final border    = isDark ? AppTheme.borderColor  : AppTheme.lightBorderColor;
    final selected  = AppTheme.accentGold; // #F5B922 same in both themes
    final unselected= isDark ? AppTheme.mutedText    : AppTheme.lightHintText;

    return Container(
      decoration: BoxDecoration(
        color: navBg,
        border: Border(
          top: BorderSide(color: border, width: 0.5),
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTap,
        type: BottomNavigationBarType.fixed,
        backgroundColor: navBg,
        selectedItemColor: selected,
        unselectedItemColor: unselected,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 11,
          color: AppTheme.accentGold,
        ),
        unselectedLabelStyle: TextStyle(
          fontWeight: FontWeight.w400,
          fontSize: 11,
          color: unselected,
        ),
        elevation: 0,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.search, color: unselected),
            activeIcon: const Icon(Icons.search, color: AppTheme.accentGold),
            label: 'Find',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_bus_outlined, color: unselected),
            activeIcon: const Icon(Icons.directions_bus, color: AppTheme.accentGold),
            label: 'Trips',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline, color: unselected),
            activeIcon: const Icon(Icons.add_circle, color: AppTheme.accentGold),
            label: 'Post Trip',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.card_travel_outlined, color: unselected),
            activeIcon: const Icon(Icons.card_travel, color: AppTheme.accentGold),
            label: 'Bookings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline, color: unselected),
            activeIcon: const Icon(Icons.person, color: AppTheme.accentGold),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
