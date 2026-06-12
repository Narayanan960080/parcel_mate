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
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        border: const Border(
          top: BorderSide(color: AppTheme.borderColor, width: 1.5),
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTap,
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppTheme.cardBg,
        selectedItemColor: AppTheme.accentGold,
        unselectedItemColor: AppTheme.mutedText,
        selectedLabelStyle: AppTheme.labelStyle.copyWith(color: AppTheme.accentGold, fontSize: 11),
        unselectedLabelStyle: AppTheme.labelStyle.copyWith(color: AppTheme.mutedText, fontSize: 11),
        elevation: 0,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            activeIcon: Icon(Icons.search, color: AppTheme.accentGold),
            label: 'Find',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_bus_outlined),
            activeIcon: Icon(Icons.directions_bus, color: AppTheme.accentGold),
            label: 'Trips',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            activeIcon: Icon(Icons.add_circle, color: AppTheme.accentGold),
            label: 'Post Trip',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.card_travel_outlined),
            activeIcon: Icon(Icons.card_travel, color: AppTheme.accentGold),
            label: 'Bookings',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person, color: AppTheme.accentGold),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
