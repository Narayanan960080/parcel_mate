import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';

class TrackingTimeline extends StatelessWidget {
  final String status;
  final DateTime createdAt;
  final DateTime? deliveredAt;

  const TrackingTimeline({
    super.key,
    required this.status,
    required this.createdAt,
    this.deliveredAt,
  });

  @override
  Widget build(BuildContext context) {
    // Determine completions and active steps based on status
    final steps = _getStepsList();

    return Column(
      children: List.generate(steps.length, (index) {
        final step = steps[index];
        final isLast = index == steps.length - 1;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left Column: Dot and line indicator
            Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: step.isCompleted 
                        ? AppTheme.accentGreen 
                        : (step.isActive ? AppTheme.accentGold : AppTheme.borderColor),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: step.isActive ? AppTheme.accentGold : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      step.isCompleted ? Icons.check : Icons.circle,
                      size: step.isCompleted ? 14 : 8,
                      color: step.isCompleted 
                          ? AppTheme.primaryBg 
                          : (step.isActive ? AppTheme.primaryBg : AppTheme.mutedText),
                    ),
                  ),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 50,
                    color: step.isCompleted ? AppTheme.accentGreen : AppTheme.borderColor,
                  ),
              ],
            ),
            const SizedBox(width: 16),
            // Right Column: Text content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.title,
                      style: AppTheme.bodyStyle.copyWith(
                        fontWeight: FontWeight.bold,
                        color: step.isCompleted 
                            ? AppTheme.accentGreen 
                            : (step.isActive ? AppTheme.accentGold : Colors.white70),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      step.description,
                      style: AppTheme.captionStyle.copyWith(
                        color: step.isActive || step.isCompleted 
                            ? Colors.white54 
                            : AppTheme.mutedText,
                      ),
                    ),
                    if (step.timeText.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        step.timeText,
                        style: AppTheme.captionStyle.copyWith(
                          color: AppTheme.accentBlue,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  List<_TimelineStepData> _getStepsList() {
    final fmtTime = DateFormat('hh:mm a, dd MMM');

    // 1. Confirmed
    final step1Completed = status != 'pending' && status != 'accepted' && status != 'cancelled';
    final step1Active = status == 'confirmed';
    final step1Time = step1Completed ? fmtTime.format(createdAt) : '';

    // 2. Picked up
    final step2Completed = status == 'picked_up' || status == 'in_transit' || status == 'reached_destination' || status == 'delivered' || status == 'payment_requested';
    final step2Active = status == 'picked_up';
    final step2Time = step2Completed ? fmtTime.format(createdAt.add(const Duration(minutes: 15))) : '';

    // 3. In Transit
    final step3Completed = status == 'in_transit' || status == 'reached_destination' || status == 'delivered' || status == 'payment_requested';
    final step3Active = status == 'in_transit';
    final step3Time = step3Completed ? fmtTime.format(createdAt.add(const Duration(hours: 1, minutes: 10))) : '';

    // 4. Reached Destination City
    final step4Completed = status == 'reached_destination' || status == 'delivered' || status == 'payment_requested';
    final step4Active = status == 'reached_destination';
    final step4Time = step4Completed ? fmtTime.format(createdAt.add(const Duration(hours: 3, minutes: 45))) : '';

    // 5. Delivered
    final step5Completed = status == 'delivered' || status == 'payment_requested';
    final step5Active = status == 'delivered' || status == 'payment_requested';
    final step5Time = (step5Completed && deliveredAt != null) ? fmtTime.format(deliveredAt!) : '';

    return [
      _TimelineStepData(
        title: 'Booking Confirmed',
        description: 'Payment held safely in escrow. Waiting for pickup.',
        isCompleted: step1Completed,
        isActive: step1Active,
        timeText: step1Time,
      ),
      _TimelineStepData(
        title: 'Parcel Handed to Traveller',
        description: 'Traveller has verified the parcel description and size.',
        isCompleted: step2Completed,
        isActive: step2Active,
        timeText: step2Time,
      ),
      _TimelineStepData(
        title: 'In Transit',
        description: 'Parcel is travelling along the route.',
        isCompleted: step3Completed,
        isActive: step3Active,
        timeText: step3Time,
      ),
      _TimelineStepData(
        title: 'Reached Destination City',
        description: 'Traveller has arrived at the delivery destination point.',
        isCompleted: step4Completed,
        isActive: step4Active,
        timeText: step4Time,
      ),
      _TimelineStepData(
        title: 'Delivered',
        description: 'Receiver provided the security OTP to confirm receipt.',
        isCompleted: step5Completed,
        isActive: step5Active,
        timeText: step5Time,
      ),
    ];
  }
}

class _TimelineStepData {
  final String title;
  final String description;
  final bool isCompleted;
  final bool isActive;
  final String timeText;

  _TimelineStepData({
    required this.title,
    required this.description,
    required this.isCompleted,
    required this.isActive,
    required this.timeText,
  });
}
