import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';

class ShimmerCard extends StatelessWidget {
  final double height;
  final double width;
  final double borderRadius;

  const ShimmerCard({
    super.key,
    required this.height,
    this.width = double.infinity,
    this.borderRadius = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppTheme.cardBg,
      highlightColor: AppTheme.borderColor.withOpacity(0.5),
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }

  // Pre-made list item loaders
  static Widget tripListLoader() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          children: [
            ShimmerCard(
              height: 150,
              borderRadius: 16,
            ),
          ],
        ),
      ),
    );
  }
}
