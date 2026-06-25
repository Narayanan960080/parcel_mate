import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/widgets/custom_button.dart';
import 'package:parcel_mate/features/booking/domain/entities/booking_entity.dart';
import 'package:parcel_mate/features/booking/domain/repositories/booking_repository.dart';
import 'package:parcel_mate/features/booking/presentation/blocs/booking_cubit.dart';
import 'package:parcel_mate/features/trip/domain/entities/trip_entity.dart';
import 'package:parcel_mate/features/trip/domain/repositories/trip_repository.dart';
import 'package:parcel_mate/features/trip/presentation/blocs/trip_cubit.dart';
import 'package:parcel_mate/features/chat/presentation/screens/chat_screen.dart';
import 'package:parcel_mate/features/auth/presentation/blocs/auth_cubit.dart';
import 'package:parcel_mate/core/services/deep_link_service.dart';

class TripDetailScreen extends StatelessWidget {
  final String tripId;
  const TripDetailScreen({super.key, required this.tripId});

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

    return MultiBlocProvider(
      providers: [
        BlocProvider<TripCubit>(
          create: (context) => TripCubit(context.read<TripRepository>())..watchTripById(tripId),
        ),
        BlocProvider<BookingCubit>(
          create: (context) => BookingCubit(context.read<BookingRepository>())..watchBookingsForTrip(tripId),
        ),
      ],
      child: _TripDetailScreenContent(tripId: tripId),
    );
  }
}

class _TripDetailScreenContent extends StatefulWidget {
  final String tripId;
  const _TripDetailScreenContent({required this.tripId});

  @override
  State<_TripDetailScreenContent> createState() => _TripDetailScreenContentState();
}

class _ProfileHeader extends StatelessWidget {
  final String name;
  const _ProfileHeader({required this.name});
  
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: AppTheme.accentGold,
          child: Text(
            name.isNotEmpty ? name[0].toUpperCase() : 'S',
            style: Theme.of(context).textTheme.bodyLarge!.copyWith(
              color: isDark ? AppTheme.primaryBg : Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          name,
          style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class _TripDetailScreenContentState extends State<_TripDetailScreenContent> {
  final _otpController = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  void _loadDetails() {
    context.read<TripCubit>().watchTripById(widget.tripId);
    context.read<BookingCubit>().watchBookingsForTrip(widget.tripId);
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  void _showOtpVerificationDialog(BookingEntity booking) {
    _otpController.clear();
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final cardBg = isDark ? AppTheme.cardBg : AppTheme.lightCardBg;
        final inputBg = isDark ? AppTheme.inputBg : AppTheme.lightCardBg;
        final border = isDark ? AppTheme.borderColor : AppTheme.lightBorderColor;
        final textTheme = Theme.of(ctx).textTheme;
        final cancelColor = isDark ? Colors.white70 : AppTheme.lightMutedText;
        final verifyTextColor = isDark ? AppTheme.primaryBg : Colors.white;

        return AlertDialog(
          backgroundColor: cardBg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'Enter Delivery OTP',
            style: textTheme.titleLarge!.copyWith(color: AppTheme.accentGold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Enter the 6-digit code provided by the receiver to confirm delivery.',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _otpController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                style: textTheme.titleLarge!.copyWith(color: AppTheme.accentGold, letterSpacing: 8),
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  counterText: '',
                  filled: true,
                  fillColor: inputBg,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: border, width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppTheme.accentGold, width: 1.5),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text('Cancel', style: textTheme.bodyMedium!.copyWith(color: cancelColor)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentGold,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final navigator = Navigator.of(ctx);
                final success = await context.read<BookingCubit>().verifyDeliveryOtp(booking.id, _otpController.text);
                if (success) {
                  navigator.pop();
                  debugPrint('🟢 [SUCCESS_SNACKBAR] Delivery confirmed! Payment released.');
                  messenger.hideCurrentSnackBar();
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Delivery confirmed! Payment released.'),
                      backgroundColor: AppTheme.accentGreen,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                } else {
                  debugPrint('🔴 [ERROR_SNACKBAR] Incorrect OTP code. Use 123456.');
                  messenger.hideCurrentSnackBar();
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Incorrect OTP code. Use 123456.'),
                      backgroundColor: AppTheme.errorRed,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              child: Text('Verify', style: textTheme.bodyLarge!.copyWith(color: verifyTextColor, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _showPickupOtpVerificationDialog(BookingEntity booking) {
    _otpController.clear();
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final cardBg = isDark ? AppTheme.cardBg : AppTheme.lightCardBg;
        final inputBg = isDark ? AppTheme.inputBg : AppTheme.lightCardBg;
        final border = isDark ? AppTheme.borderColor : AppTheme.lightBorderColor;
        final textTheme = Theme.of(ctx).textTheme;
        final cancelColor = isDark ? Colors.white70 : AppTheme.lightMutedText;
        final verifyTextColor = isDark ? AppTheme.primaryBg : Colors.white;

        return AlertDialog(
          backgroundColor: cardBg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'Enter Pickup OTP',
            style: textTheme.titleLarge!.copyWith(color: AppTheme.accentGold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Enter the 6-digit code provided by the sender to confirm pickup.',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _otpController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                style: textTheme.titleLarge!.copyWith(color: AppTheme.accentGold, letterSpacing: 8),
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  counterText: '',
                  filled: true,
                  fillColor: inputBg,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: border, width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppTheme.accentGold, width: 1.5),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text('Cancel', style: textTheme.bodyMedium!.copyWith(color: cancelColor)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentGold,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final navigator = Navigator.of(ctx);
                final success = await context.read<BookingCubit>().verifyPickupOtp(booking.id, _otpController.text);
                if (success) {
                  navigator.pop();
                  debugPrint('🟢 [SUCCESS_SNACKBAR] Pickup confirmed!');
                  messenger.hideCurrentSnackBar();
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Pickup confirmed! Parcel is collected.'),
                      backgroundColor: AppTheme.accentGreen,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                } else {
                  debugPrint('🔴 [ERROR_SNACKBAR] Incorrect OTP code.');
                  messenger.hideCurrentSnackBar();
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Incorrect OTP code.'),
                      backgroundColor: AppTheme.errorRed,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              child: Text('Verify', style: textTheme.bodyLarge!.copyWith(color: verifyTextColor, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<BookingCubit, BookingState>(
          listener: (context, state) {
            if (state is BookingOtpVerified || state is BookingPickupOtpVerified) {
              // Reload details
              _loadDetails();
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Trip Details'),
        ),
        body: SafeArea(
          child: BlocBuilder<TripCubit, TripState>(
            builder: (context, tripState) {
              if (tripState is TripLoading) {
                return const Center(child: CircularProgressIndicator(color: AppTheme.accentGold));
              } else if (tripState is TripDetailLoaded) {
                final trip = tripState.trip;
                if (trip == null) {
                  return const Center(child: Text('Trip not found.'));
                }
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildRouteCard(trip),
                      const SizedBox(height: 24),
                      Text(
                        'PARCEL BOOKINGS',
                        style: Theme.of(context).textTheme.labelLarge!.copyWith(
                          fontSize: 12,
                          color: Theme.of(context).brightness == Brightness.dark ? AppTheme.accentBlue : AppTheme.lightLabelCaps,
                        ),
                      ),
                      const SizedBox(height: 12),
                      BlocBuilder<BookingCubit, BookingState>(
                        builder: (context, bookingState) {
                          if (bookingState is BookingLoading) {
                            return const Center(child: CircularProgressIndicator(color: AppTheme.accentGold));
                          } else if (bookingState is BookingsLoaded) {
                            final bookings = bookingState.bookings;
                            if (bookings.isEmpty) {
                              return _buildEmptyBookingsState();
                            }
                            return ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: bookings.length,
                              itemBuilder: (context, index) {
                                final booking = bookings[index];
                                return _buildBookingCard(booking);
                              },
                            );
                          }
                          return _buildEmptyBookingsState();
                        },
                      ),
                    ],
                  ),
                );
              }
              return const Center(child: Text('Failed to load trip details.'));
            },
          ),
        ),
      ),
    );
  }

  Widget _buildRouteCard(TripEntity trip) {
    final isDark   = Theme.of(context).brightness == Brightness.dark;
    final cardBg   = isDark ? AppTheme.cardBg      : AppTheme.lightCardBg;
    final border   = isDark ? AppTheme.borderColor : AppTheme.lightBorderColor;
    final textTheme = Theme.of(context).textTheme;
    final onSurf   = isDark ? Colors.white         : AppTheme.lightOnSurface;
    final muted    = isDark ? AppTheme.mutedText   : AppTheme.lightMutedText;
    final iconClr  = isDark ? AppTheme.accentBlue  : AppTheme.lightMutedText;
    final priceClr = isDark ? AppTheme.accentGreen : AppTheme.lightAccentGreen;

    Color badgeBg, badgeText, badgeBorder;
    if (trip.status == 'in_transit') {
      badgeBg     = isDark ? AppTheme.accentBlue.withValues(alpha: 0.15) : AppTheme.lightBadgeTransitBg;
      badgeText   = isDark ? AppTheme.accentBlue                         : AppTheme.lightBadgeTransitText;
      badgeBorder = isDark ? AppTheme.accentBlue.withValues(alpha: 0.3)  : AppTheme.lightBadgeTransitBg;
    } else if (trip.status == 'completed') {
      badgeBg     = isDark ? AppTheme.accentGreen.withValues(alpha: 0.15) : AppTheme.lightBadgeDoneBg;
      badgeText   = isDark ? AppTheme.accentGreen                         : AppTheme.lightBadgeDoneText;
      badgeBorder = isDark ? AppTheme.accentGreen.withValues(alpha: 0.3)  : AppTheme.lightBadgeDoneBg;
    } else {
      badgeBg     = isDark ? AppTheme.accentGold.withValues(alpha: 0.1)  : AppTheme.lightBadgeTransitBg;
      badgeText   = isDark ? AppTheme.accentGold                         : AppTheme.lightBadgeTransitText;
      badgeBorder = isDark ? AppTheme.accentGold.withValues(alpha: 0.2)  : AppTheme.lightBadgeTransitBg;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: isDark ? 1.0 : 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'TRIP SUMMARY',
                style: textTheme.labelLarge!.copyWith(
                  fontSize: 10,
                  letterSpacing: 0.8,
                  color: isDark ? AppTheme.accentBlue : AppTheme.lightLabelCaps,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: badgeBorder),
                ),
                child: Text(
                  trip.status.replaceAll('_', ' ').toUpperCase(),
                  style: textTheme.labelLarge!.copyWith(color: badgeText, fontSize: 10, letterSpacing: 0.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '${trip.fromCity} ➔ ${trip.toCity}',
            style: textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.bold, fontSize: 20, color: onSurf),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.calendar_today, size: 16, color: iconClr),
              const SizedBox(width: 8),
              Text(
                DateFormat('dd MMM yyyy').format(trip.travelDate),
                style: textTheme.bodyLarge!.copyWith(color: isDark ? Colors.white70 : AppTheme.lightOnSurface),
              ),
              const SizedBox(width: 20),
              Icon(Icons.access_time, size: 16, color: iconClr),
              const SizedBox(width: 8),
              Text(
                trip.departureTime,
                style: textTheme.bodyLarge!.copyWith(color: isDark ? Colors.white70 : AppTheme.lightOnSurface),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.pin_drop, size: 16, color: iconClr),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  trip.departurePoint,
                  style: textTheme.bodySmall!.copyWith(color: muted),
                ),
              ),
            ],
          ),
          Divider(color: border, height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Price Per Parcel',
                style: textTheme.bodySmall!.copyWith(color: muted),
              ),
              Text(
                '₹${trip.pricePerParcel.toStringAsFixed(0)}',
                style: textTheme.titleLarge!.copyWith(fontSize: 18, color: priceClr),
              ),
            ],
          ),
          if (trip.status == 'active') ...[
            const SizedBox(height: 20),
            CustomButton(
              text: 'Start Journey (In Transit)',
              height: 44,
              onPressed: () {
                context.read<TripCubit>().updateTripStatus(trip.id, 'in_transit');
                _loadDetails();
              },
            ),
          ] else if (trip.status == 'in_transit') ...[
            const SizedBox(height: 20),
            CustomButton(
              text: 'Complete Trip',
              height: 44,
              onPressed: () {
                context.read<TripCubit>().updateTripStatus(trip.id, 'completed');
                _loadDetails();
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyBookingsState() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppTheme.cardBg : AppTheme.lightCardBg;
    final border = isDark ? AppTheme.borderColor : AppTheme.lightBorderColor;
    final textTheme = Theme.of(context).textTheme;
    final labelColor = isDark ? AppTheme.accentBlue : AppTheme.lightLabelCaps;
    final mutedText = isDark ? AppTheme.mutedText : AppTheme.lightMutedText;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: isDark ? 1.0 : 0.5),
      ),
      child: Column(
        children: [
          Icon(Icons.card_travel, size: 48, color: mutedText),
          const SizedBox(height: 16),
          Text(
            'No Bookings Yet',
            style: textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.bold, color: labelColor),
          ),
          const SizedBox(height: 6),
          Text(
            'Active bookings from senders will show up here.',
            style: textTheme.bodySmall!.copyWith(color: mutedText),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(BookingEntity booking) {
    final isDark   = Theme.of(context).brightness == Brightness.dark;
    final cardBg   = isDark ? AppTheme.cardBg      : AppTheme.lightCardBg;
    final border   = isDark ? AppTheme.borderColor : AppTheme.lightBorderColor;
    final textTheme = Theme.of(context).textTheme;
    final onSurf   = isDark ? Colors.white         : AppTheme.lightOnSurface;
    final muted    = isDark ? AppTheme.mutedText   : AppTheme.lightMutedText;
    final priceClr = isDark ? AppTheme.accentGreen : AppTheme.lightAccentGreen;

    Color badgeBg, badgeText, badgeBorder;
    switch (booking.status) {
      case 'accepted':
      case 'pending':
        badgeBg     = isDark ? AppTheme.accentGold.withValues(alpha: 0.1)    : AppTheme.lightBadgeTransitBg;
        badgeText   = isDark ? AppTheme.accentGold                            : AppTheme.lightBadgeTransitText;
        badgeBorder = isDark ? AppTheme.accentGold.withValues(alpha: 0.2)    : AppTheme.lightBadgeTransitBg;
        break;
      case 'picked_up':
      case 'in_transit':
      case 'reached_destination':
        badgeBg     = isDark ? AppTheme.accentGold.withValues(alpha: 0.15)   : AppTheme.lightBadgeTransitBg;
        badgeText   = isDark ? AppTheme.accentGold                            : AppTheme.lightBadgeTransitText;
        badgeBorder = isDark ? AppTheme.accentGold.withValues(alpha: 0.3)    : AppTheme.lightBadgeTransitBg;
        break;
      case 'delivered':
        badgeBg     = isDark ? AppTheme.accentGreen.withValues(alpha: 0.15)  : AppTheme.lightBadgeDoneBg;
        badgeText   = isDark ? AppTheme.accentGreen                           : AppTheme.lightBadgeDoneText;
        badgeBorder = isDark ? AppTheme.accentGreen.withValues(alpha: 0.3)   : AppTheme.lightBadgeDoneBg;
        break;
      case 'payment_requested':
        badgeBg     = isDark ? AppTheme.accentBlue.withValues(alpha: 0.15)   : AppTheme.lightBadgeTransitBg;
        badgeText   = isDark ? AppTheme.accentBlue                            : AppTheme.lightBadgeTransitText;
        badgeBorder = isDark ? AppTheme.accentBlue.withValues(alpha: 0.3)    : AppTheme.lightBadgeTransitBg;
        break;
      case 'cancelled':
        badgeBg     = AppTheme.errorRed.withValues(alpha: isDark ? 0.15 : 0.1);
        badgeText   = AppTheme.errorRed;
        badgeBorder = AppTheme.errorRed.withValues(alpha: 0.3);
        break;
      default: // confirmed / other
        badgeBg     = isDark ? AppTheme.accentGold.withValues(alpha: 0.15)   : AppTheme.lightBadgeTransitBg;
        badgeText   = isDark ? AppTheme.accentGold                            : AppTheme.lightBadgeTransitText;
        badgeBorder = isDark ? AppTheme.accentGold.withValues(alpha: 0.3)    : AppTheme.lightBadgeTransitBg;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border, width: isDark ? 1.0 : 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _ProfileHeader(name: booking.receiverName),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: badgeBorder),
                ),
                child: Text(
                  booking.status.replaceAll('_', ' ').toUpperCase(),
                  style: textTheme.labelLarge!.copyWith(color: badgeText, fontSize: 9, letterSpacing: 0.5),
                ),
              ),
            ],
          ),
          Divider(color: border, height: 24),
          Text(
            'Parcel: ${booking.parcelDescription}',
            style: textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.bold, color: onSurf),
          ),
          const SizedBox(height: 6),
          Text(
            'Size: ${booking.parcelSize.toUpperCase()} (${booking.parcelWeight})',
            style: textTheme.bodySmall!.copyWith(color: muted),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.my_location, size: 14, color: muted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Pickup: ${booking.pickupPoint}',
                  style: textTheme.bodySmall!.copyWith(color: muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.location_on, size: 14, color: muted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Delivery: ${booking.deliveryAddress}',
                  style: textTheme.bodySmall!.copyWith(color: muted),
                ),
              ),
            ],
          ),
          Divider(color: border, height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Earning to collect: ₹${booking.price.toStringAsFixed(0)}',
                style: textTheme.bodyLarge!.copyWith(color: priceClr, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.chat_bubble_outline, color: AppTheme.accentGold, size: 20),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ChatScreen(bookingId: booking.id, recipientName: 'Sender'),
                    ),
                  );
                },
              ),
            ],
          ),
          
          // Operational Action Buttons
          if (booking.status == 'pending') ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Decline Request ❌',
                    height: 40,
                    isPrimary: false,
                    onPressed: () => context.read<BookingCubit>().updateBookingStatus(booking.id, 'cancelled'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    text: 'Accept Request ✅',
                    height: 40,
                    onPressed: () => context.read<BookingCubit>().updateBookingStatus(booking.id, 'accepted'),
                  ),
                ),
              ],
            ),
          ] else if (booking.status == 'accepted') ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.accentGold.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Text(
                  'Waiting for sender payment...',
                  style: TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ] else if (booking.status == 'confirmed') ...[
            const SizedBox(height: 12),
            CustomButton(
              text: 'Confirm Pickup via OTP 🔑',
              height: 40,
              onPressed: () => _showPickupOtpVerificationDialog(booking),
            ),
          ] else if (booking.status == 'picked_up') ...[
            const SizedBox(height: 12),
            CustomButton(
              text: 'Mark as In Transit 🚌',
              height: 40,
              onPressed: () => context.read<BookingCubit>().updateBookingStatus(booking.id, 'in_transit'),
            ),
          ] else if (booking.status == 'in_transit') ...[
            const SizedBox(height: 12),
            CustomButton(
              text: 'Mark as Reached Destination 📍',
              height: 40,
              onPressed: () => context.read<BookingCubit>().updateBookingStatus(booking.id, 'reached_destination'),
            ),
          ] else if (booking.status == 'reached_destination') ...[
            const SizedBox(height: 12),
            CustomButton(
              text: 'Confirm Delivery via OTP 🔑',
              height: 40,
              onPressed: () => _showOtpVerificationDialog(booking),
            ),
          ] else if (booking.status == 'delivered') ...[
            const SizedBox(height: 12),
            CustomButton(
              text: 'Request Payment Release 💰',
              height: 40,
              onPressed: () {
                context.read<BookingCubit>().updateBookingStatus(booking.id, 'payment_requested');
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Payment release requested from admin.'),
                    backgroundColor: AppTheme.accentGreen,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
          ] else if (booking.status == 'payment_requested') ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.accentBlue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Text(
                  'Payment Release Requested (Pending Release)',
                  style: TextStyle(color: AppTheme.accentBlue, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
