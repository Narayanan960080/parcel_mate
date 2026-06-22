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
    final selectedColor  = AppTheme.accentGold; // #F5B922 same in both themes
    final unselectedColor= isDark ? AppTheme.mutedText    : AppTheme.lightOnSurface;

    return Container(
      decoration: BoxDecoration(
        color: navBg,
        border: Border(
          top: BorderSide(color: border, width: 0.5),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _AnimatedNavItem(
                icon: Icons.search,
                activeIcon: Icons.search,
                label: 'Find',
                isSelected: currentIndex == 0,
                onTap: () => onTap(0),
                selectedColor: selectedColor,
                unselectedColor: unselectedColor,
              ),
              _AnimatedNavItem(
                icon: Icons.directions_bus_outlined,
                activeIcon: Icons.directions_bus,
                label: 'Trips',
                isSelected: currentIndex == 1,
                onTap: () => onTap(1),
                selectedColor: selectedColor,
                unselectedColor: unselectedColor,
              ),
              _AnimatedNavItem(
                icon: Icons.add_circle_outline,
                activeIcon: Icons.add_circle,
                label: 'Post Trip',
                isSelected: currentIndex == 2,
                onTap: () => onTap(2),
                selectedColor: selectedColor,
                unselectedColor: unselectedColor,
              ),
              _AnimatedNavItem(
                icon: Icons.card_travel_outlined,
                activeIcon: Icons.card_travel,
                label: 'Bookings',
                isSelected: currentIndex == 3,
                onTap: () => onTap(3),
                selectedColor: selectedColor,
                unselectedColor: unselectedColor,
              ),
              _AnimatedNavItem(
                icon: Icons.person_outline,
                activeIcon: Icons.person,
                label: 'Profile',
                isSelected: currentIndex == 4,
                onTap: () => onTap(4),
                selectedColor: selectedColor,
                unselectedColor: unselectedColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimatedNavItem extends StatefulWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color selectedColor;
  final Color unselectedColor;

  const _AnimatedNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.selectedColor,
    required this.unselectedColor,
  });

  @override
  State<_AnimatedNavItem> createState() => _AnimatedNavItemState();
}

class _AnimatedNavItemState extends State<_AnimatedNavItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _yOffsetAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );
    _yOffsetAnimation = Tween<double>(begin: 0.0, end: -2.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOut,
      ),
    );

    if (widget.isSelected) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant _AnimatedNavItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected != oldWidget.isSelected) {
      if (widget.isSelected) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentColor = widget.isSelected
        ? widget.selectedColor
        : widget.unselectedColor;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, _yOffsetAnimation.value),
              child: Transform.scale(
                scale: _scaleAnimation.value,
                child: child,
              ),
            );
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                widget.isSelected ? widget.activeIcon : widget.icon,
                color: currentColor,
                size: 24,
              ),
              const SizedBox(height: 2),
              Text(
                widget.label,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 10,
                  fontWeight: widget.isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: currentColor,
                ),
              ),
              const SizedBox(height: 4),
              // Beautiful indicator line under the selected label
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                width: widget.isSelected ? 16 : 0,
                height: 2.5,
                decoration: BoxDecoration(
                  color: widget.isSelected ? widget.selectedColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(1.25),
                  boxShadow: widget.isSelected
                      ? [
                          BoxShadow(
                            color: widget.selectedColor.withValues(alpha: 0.3),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          )
                        ]
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
