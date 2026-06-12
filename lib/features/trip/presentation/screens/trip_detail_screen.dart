import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/widgets/custom_button.dart';
import 'package:parcel_mate/features/booking/domain/entities/booking_entity.dart';
import 'package:parcel_mate/features/booking/presentation/blocs/booking_cubit.dart';
import 'package:parcel_mate/features/trip/domain/entities/trip_entity.dart';
import 'package:parcel_mate/features/trip/presentation/blocs/trip_cubit.dart';
import 'package:parcel_mate/features/chat/presentation/screens/chat_screen.dart';

class TripDetailScreen extends StatefulWidget {
  final String tripId;
  const TripDetailScreen({super.key, required this.tripId});

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _ProfileHeader extends StatelessWidget {
  final String name;
  const _ProfileHeader({required this.name});
  
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: AppTheme.accentGold,
          child: Text(
            name.isNotEmpty ? name[0].toUpperCase() : 'S',
            style: AppTheme.bodyStyle.copyWith(
              color: AppTheme.primaryBg,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          name,
          style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  final _otpController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadDetails();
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
        return AlertDialog(
          backgroundColor: AppTheme.cardBg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'Enter Delivery OTP',
            style: AppTheme.titleStyle.copyWith(color: AppTheme.accentGold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Enter the 6-digit code provided by the receiver to confirm delivery.',
                style: AppTheme.captionStyle,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _otpController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                style: AppTheme.titleStyle.copyWith(color: AppTheme.accentGold, letterSpacing: 8),
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  counterText: '',
                  filled: true,
                  fillColor: AppTheme.inputBg,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppTheme.borderColor),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppTheme.accentGold),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text('Cancel', style: AppTheme.bodyStyle.copyWith(color: Colors.white70)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentGold,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                final success = await context.read<BookingCubit>().verifyDeliveryOtp(booking.id, _otpController.text);
                if (success && mounted) {
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Delivery confirmed! Payment released.'), backgroundColor: AppTheme.accentGreen),
                  );
                } else if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Incorrect OTP code. Use 123456.'), backgroundColor: AppTheme.errorRed),
                  );
                }
              },
              child: Text('Verify', style: AppTheme.bodyStyle.copyWith(color: AppTheme.primaryBg, fontWeight: FontWeight.bold)),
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
            if (state is BookingOtpVerified) {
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
                        style: AppTheme.labelStyle.copyWith(fontSize: 12),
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
    Color statusColor = AppTheme.accentGold;
    if (trip.status == 'in_transit') {
      statusColor = AppTheme.accentBlue;
    } else if (trip.status == 'completed') {
      statusColor = AppTheme.accentGreen;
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
                'TRIP SUMMARY',
                style: AppTheme.labelStyle,
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: statusColor.withOpacity(0.3)),
                ),
                child: Text(
                  trip.status.replaceAll('_', ' ').toUpperCase(),
                  style: AppTheme.labelStyle.copyWith(color: statusColor, fontSize: 10),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '${trip.fromCity} ➔ ${trip.toCity}',
            style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold, fontSize: 20),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 16, color: AppTheme.accentBlue),
              const SizedBox(width: 8),
              Text(
                DateFormat('dd MMM yyyy').format(trip.travelDate),
                style: AppTheme.bodyStyle.copyWith(color: Colors.white70),
              ),
              const SizedBox(width: 20),
              const Icon(Icons.access_time, size: 16, color: AppTheme.accentBlue),
              const SizedBox(width: 8),
              Text(
                trip.departureTime,
                style: AppTheme.bodyStyle.copyWith(color: Colors.white70),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.pin_drop, size: 16, color: AppTheme.accentBlue),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  trip.departurePoint,
                  style: AppTheme.captionStyle,
                ),
              ),
            ],
          ),
          const Divider(color: AppTheme.borderColor, height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Price Per Parcel',
                style: AppTheme.captionStyle,
              ),
              Text(
                '₹${trip.pricePerParcel.toStringAsFixed(0)}',
                style: AppTheme.titleStyle.copyWith(fontSize: 18, color: AppTheme.accentGreen),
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        children: [
          const Icon(Icons.card_travel, size: 48, color: AppTheme.mutedText),
          const SizedBox(height: 16),
          Text(
            'No Bookings Yet',
            style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold, color: AppTheme.accentBlue),
          ),
          const SizedBox(height: 6),
          Text(
            'Active bookings from senders will show up here.',
            style: AppTheme.captionStyle,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(BookingEntity booking) {
    Color badgeColor = AppTheme.accentGold;
    if (booking.status == 'picked_up' || booking.status == 'in_transit') {
      badgeColor = AppTheme.accentBlue;
    } else if (booking.status == 'delivered') {
      badgeColor = AppTheme.accentGreen;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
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
              _ProfileHeader(name: booking.receiverName),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: badgeColor.withOpacity(0.3)),
                ),
                child: Text(
                  booking.status.replaceAll('_', ' ').toUpperCase(),
                  style: AppTheme.labelStyle.copyWith(color: badgeColor, fontSize: 9),
                ),
              ),
            ],
          ),
          const Divider(color: AppTheme.borderColor, height: 24),
          Text(
            'Parcel: ${booking.parcelDescription}',
            style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'Size: ${booking.parcelSize.toUpperCase()} (${booking.parcelWeight})',
            style: AppTheme.captionStyle,
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.my_location, size: 14, color: AppTheme.mutedText),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Pickup: ${booking.pickupPoint}',
                  style: AppTheme.captionStyle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on, size: 14, color: AppTheme.mutedText),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Delivery: ${booking.deliveryAddress}',
                  style: AppTheme.captionStyle,
                ),
              ),
            ],
          ),
          const Divider(color: AppTheme.borderColor, height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Earning to collect: ₹${booking.price.toStringAsFixed(0)}',
                style: AppTheme.bodyStyle.copyWith(color: AppTheme.accentGreen, fontWeight: FontWeight.bold),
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
          if (booking.status == 'confirmed') ...[
            const SizedBox(height: 12),
            CustomButton(
              text: 'Mark as Picked Up 🤝',
              height: 40,
              onPressed: () => context.read<BookingCubit>().updateBookingStatus(booking.id, 'picked_up'),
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
          ],
        ],
      ),
    );
  }
}
