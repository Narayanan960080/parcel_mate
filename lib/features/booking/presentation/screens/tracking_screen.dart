import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/widgets/custom_button.dart';
import 'package:parcel_mate/features/booking/domain/entities/booking_entity.dart';
import 'package:parcel_mate/features/booking/domain/repositories/booking_repository.dart';
import 'package:parcel_mate/features/booking/presentation/blocs/booking_cubit.dart';
import 'package:parcel_mate/features/booking/presentation/widgets/tracking_timeline.dart';
import 'package:parcel_mate/features/chat/presentation/screens/chat_screen.dart';
import 'package:parcel_mate/features/auth/presentation/blocs/auth_cubit.dart';
import 'package:parcel_mate/core/services/deep_link_service.dart';

class TrackingScreen extends StatelessWidget {
  final String bookingId;
  const TrackingScreen({super.key, required this.bookingId});

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthCubit>().state;
    if (authState is! AuthAuthenticated) {
      DeepLinkService.setPendingRoute(ModalRoute.of(context)?.settings.name);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacementNamed('/login');
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppTheme.accentGold)),
      );
    }

    return BlocProvider<BookingCubit>(
      create: (context) => BookingCubit(context.read<BookingRepository>())..watchBookingById(bookingId),
      child: _TrackingScreenContent(bookingId: bookingId),
    );
  }
}

class _TrackingScreenContent extends StatefulWidget {
  final String bookingId;
  const _TrackingScreenContent({required this.bookingId});

  @override
  State<_TrackingScreenContent> createState() => _TrackingScreenContentState();
}

class _TrackingScreenContentState extends State<_TrackingScreenContent> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Track Parcel'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Check if we can pop, otherwise route to shell
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              Navigator.of(context).pushReplacementNamed('/shell');
            }
          },
        ),
      ),
      body: SafeArea(
        child: BlocBuilder<BookingCubit, BookingState>(
          builder: (context, state) {
            if (state is BookingLoading) {
              return const Center(child: CircularProgressIndicator(color: AppTheme.accentGold));
            } else if (state is BookingDetailLoaded) {
              final booking = state.booking;
              if (booking == null) {
                return const Center(child: Text('Booking details not found.'));
              }
              return SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatusCard(booking),
                    const SizedBox(height: 24),
                    
                    // Secure OTP Area
                    if (booking.status == 'pending' || booking.status == 'accepted' || booking.status == 'confirmed') ...[
                      _buildPickupOtpKeyCard(booking),
                      const SizedBox(height: 24),
                    ] else if (booking.status == 'picked_up' || booking.status == 'in_transit' || booking.status == 'reached_destination') ...[
                      _buildOtpKeyCard(booking),
                      const SizedBox(height: 24),
                    ],

                    Text(
                      'DELIVERY TIMELINE',
                      style: AppTheme.labelStyle.copyWith(fontSize: 12),
                    ),
                    const SizedBox(height: 16),
                    TrackingTimeline(
                      status: booking.status,
                      createdAt: booking.createdAt,
                      deliveredAt: booking.deliveredAt,
                    ),
                    const SizedBox(height: 32),

                    // Chat CTA
                    CustomButton(
                      text: 'Chat with Traveller 💬',
                      isPrimary: false,
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => ChatScreen(
                              bookingId: booking.id,
                              recipientName: 'Traveller',
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              );
            } else if (state is BookingError) {
              return Center(child: Text('Error: ${state.message}', style: AppTheme.bodyStyle.copyWith(color: AppTheme.errorRed)));
            }
            return const Center(child: Text('Failed to load tracking details.'));
          },
        ),
      ),
    );
  }

  Widget _buildStatusCard(BookingEntity booking) {
    Color badgeColor = AppTheme.accentGold;
    String statusTitle = 'Booking Confirmed';
    String statusSubtitle = 'Waiting for traveller to pick up parcel';
    IconData statusIcon = Icons.offline_pin_outlined;

    if (booking.status == 'pending') {
      badgeColor = AppTheme.accentGold;
      statusTitle = 'Booking Pending';
      statusSubtitle = 'Waiting for traveller to accept request';
      statusIcon = Icons.pending_actions_outlined;
    } else if (booking.status == 'accepted') {
      badgeColor = AppTheme.accentGold;
      statusTitle = 'Booking Accepted';
      statusSubtitle = 'Please complete UPI payment to confirm booking';
      statusIcon = Icons.payment_outlined;
    } else if (booking.status == 'picked_up') {
      badgeColor = AppTheme.accentBlue;
      statusTitle = 'Parcel Collected';
      statusSubtitle = 'Traveller has picked up your parcel';
      statusIcon = Icons.front_hand_outlined;
    } else if (booking.status == 'in_transit') {
      badgeColor = AppTheme.accentBlue;
      statusTitle = 'In Transit';
      statusSubtitle = 'Your parcel is moving towards the destination';
      statusIcon = Icons.directions_bus;
    } else if (booking.status == 'reached_destination') {
      badgeColor = AppTheme.accentGold;
      statusTitle = 'Reached Destination';
      statusSubtitle = 'Parcel reached target city, waiting for receiver';
      statusIcon = Icons.pin_drop_outlined;
    } else if (booking.status == 'delivered') {
      badgeColor = AppTheme.accentGreen;
      statusTitle = 'Successfully Delivered';
      statusSubtitle = 'Parcel handed over to receiver';
      statusIcon = Icons.check_circle_outline;
    } else if (booking.status == 'payment_requested') {
      badgeColor = AppTheme.accentGreen;
      statusTitle = 'Payment Requested';
      statusSubtitle = 'Traveller completed delivery; payment release requested';
      statusIcon = Icons.monetization_on_outlined;
    } else if (booking.status == 'cancelled') {
      badgeColor = AppTheme.errorRed;
      statusTitle = 'Cancelled';
      statusSubtitle = 'This booking has been cancelled';
      statusIcon = Icons.cancel_outlined;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'BOOKING ID: ${booking.id.substring(0, 10).toUpperCase()}',
                style: AppTheme.labelStyle,
              ),
              Icon(statusIcon, color: badgeColor, size: 22),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            statusTitle,
            style: AppTheme.titleStyle.copyWith(color: badgeColor, fontSize: 22),
          ),
          const SizedBox(height: 6),
          Text(
            statusSubtitle,
            style: AppTheme.captionStyle,
          ),
          const Divider(color: AppTheme.borderColor, height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Item Description', style: AppTheme.captionStyle),
                  const SizedBox(height: 4),
                  Text(booking.parcelDescription, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Amount Paid', style: AppTheme.captionStyle),
                  const SizedBox(height: 4),
                  Text('₹${booking.totalAmount.toStringAsFixed(2)}', style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold, color: AppTheme.accentGreen)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOtpKeyCard(BookingEntity booking) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.accentGold.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentGold.withValues(alpha: 0.25), width: 1.5),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.key, color: AppTheme.accentGold, size: 20),
              const SizedBox(width: 8),
              Text(
                'DELIVERY CONFIRMATION KEY',
                style: AppTheme.labelStyle.copyWith(color: AppTheme.accentGold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            booking.otp,
            style: AppTheme.titleStyle.copyWith(fontSize: 32, letterSpacing: 8, color: AppTheme.accentGold),
          ),
          const SizedBox(height: 8),
          Text(
            'Share this verification OTP with the receiver. They must give this to the traveller on parcel arrival to confirm delivery.',
            style: AppTheme.captionStyle.copyWith(fontSize: 11),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPickupOtpKeyCard(BookingEntity booking) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.accentBlue.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentBlue.withValues(alpha: 0.25), width: 1.5),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.key, color: AppTheme.accentBlue, size: 20),
              const SizedBox(width: 8),
              Text(
                'PICKUP CONFIRMATION KEY',
                style: AppTheme.labelStyle.copyWith(color: AppTheme.accentBlue),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            booking.pickupOtp,
            style: AppTheme.titleStyle.copyWith(fontSize: 32, letterSpacing: 8, color: AppTheme.accentBlue),
          ),
          const SizedBox(height: 8),
          Text(
            'Share this verification OTP with the traveller when they arrive to pick up the parcel. They must verify this to start the journey.',
            style: AppTheme.captionStyle.copyWith(fontSize: 11),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
