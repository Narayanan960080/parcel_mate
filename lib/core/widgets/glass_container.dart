import 'dart:ui';
import 'package:flutter/material.dart';

class GlassContainer extends StatelessWidget {
  final Widget child;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double borderWidth;
  final double blurX;
  final double blurY;
  final double? width;
  final double? height;
  final List<BoxShadow>? boxShadow;
  final Color? customBgColor;
  final Color? customBorderColor;

  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.borderWidth = 1.2,
    this.blurX = 16.0,
    this.blurY = 16.0,
    this.width,
    this.height,
    this.boxShadow,
    this.customBgColor,
    this.customBorderColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = borderRadius ?? BorderRadius.circular(16);
    
    final bgColor = customBgColor ?? (isDark 
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.white.withValues(alpha: 0.45));
        
    final borderColor = customBorderColor ?? (isDark
        ? Colors.white.withValues(alpha: 0.12)
        : Colors.white.withValues(alpha: 0.65));

    final shadows = boxShadow ?? [
      BoxShadow(
        color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.08),
        blurRadius: 24,
        offset: const Offset(0, 8),
      )
    ];

    return Container(
      margin: margin,
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: shadows,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurX, sigmaY: blurY),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: radius,
              border: Border.all(
                color: borderColor,
                width: borderWidth,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
