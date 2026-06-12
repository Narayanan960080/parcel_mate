import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/widgets/custom_button.dart';
import 'package:parcel_mate/core/widgets/shimmer_card.dart';
import 'package:parcel_mate/features/auth/presentation/blocs/auth_cubit.dart';
import 'package:parcel_mate/features/trip/domain/entities/trip_entity.dart';
import 'package:parcel_mate/features/trip/presentation/blocs/trip_cubit.dart';
import 'package:parcel_mate/features/trip/presentation/screens/post_trip_screen.dart';
import 'package:parcel_mate/features/trip/presentation/screens/trip_detail_screen.dart';

class MyTripsScreen extends StatefulWidget {
  const MyTripsScreen({super.key});

  @override
  State<MyTripsScreen> createState() => _MyTripsScreenState();
}

class _MyTripsScreenState extends State<MyTripsScreen> {
  @override
  void initState() {
    super.initState();
    _loadTrips();
  }

  void _loadTrips() {
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticated) {
      context.read<TripCubit>().watchTravellerTrips(authState.user.id);
    }
  }

  void _navigateToPostTrip() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const PostTripScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Posted Trips'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppTheme.accentGold),
            onPressed: _loadTrips,
          )
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            _loadTrips();
          },
          color: AppTheme.accentGold,
          backgroundColor: AppTheme.cardBg,
          child: BlocBuilder<TripCubit, TripState>(
            builder: (context, state) {
              if (state is TripLoading) {
                return Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: ShimmerCard.tripListLoader(),
                );
              } else if (state is TripsLoaded) {
                final trips = state.trips;
                if (trips.isEmpty) {
                  return _buildEmptyState();
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(24.0),
                  itemCount: trips.length,
                  itemBuilder: (context, index) {
                    final trip = trips[index];
                    return _buildTripCard(trip);
                  },
                );
              } else if (state is TripError) {
                return Center(
                  child: Text(
                    'Error: ${state.message}',
                    style: AppTheme.bodyStyle.copyWith(color: AppTheme.errorRed),
                  ),
                );
              }
              return _buildEmptyState();
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToPostTrip,
        backgroundColor: AppTheme.accentGold,
        child: const Icon(Icons.add, color: AppTheme.primaryBg, size: 28),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.cardBg,
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.borderColor),
              ),
              child: const Icon(
                Icons.directions_bus_outlined,
                size: 64,
                color: AppTheme.mutedText,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No Trips Posted Yet',
              style: AppTheme.titleStyle.copyWith(color: AppTheme.accentGold),
            ),
            const SizedBox(height: 8),
            Text(
              'Post your upcoming travel routes and start earning by carrying parcels.',
              style: AppTheme.captionStyle,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            CustomButton(
              text: 'Post My First Trip',
              width: 200,
              onPressed: _navigateToPostTrip,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTripCard(TripEntity trip) {
    // Mode icon selector
    IconData modeIcon = Icons.directions_bus;
    if (trip.travelMode == 'train') {
      modeIcon = Icons.train;
    } else if (trip.travelMode == 'car') {
      modeIcon = Icons.directions_car;
    }

    Color statusColor = AppTheme.accentGold;
    if (trip.status == 'in_transit') {
      statusColor = AppTheme.accentBlue;
    } else if (trip.status == 'completed') {
      statusColor = AppTheme.accentGreen;
    } else if (trip.status == 'cancelled') {
      statusColor = AppTheme.errorRed;
    }

    final totalSlots = trip.slotsAvailable + trip.slotsBooked;

    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => TripDetailScreen(tripId: trip.id),
          ),
        );
      },
      child: Container(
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
                Row(
                  children: [
                    Icon(modeIcon, color: AppTheme.accentGold, size: 20),
                    const SizedBox(width: 8),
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
                Text(
                  '₹${trip.pricePerParcel.toStringAsFixed(0)} / parcel',
                  style: AppTheme.titleStyle.copyWith(fontSize: 16, color: AppTheme.accentGreen),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '${trip.fromCity} ➔ ${trip.toCity}',
              style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 14, color: AppTheme.mutedText),
                const SizedBox(width: 6),
                Text(
                  DateFormat('dd MMM yyyy').format(trip.travelDate),
                  style: AppTheme.captionStyle,
                ),
                const SizedBox(width: 16),
                const Icon(Icons.access_time, size: 14, color: AppTheme.mutedText),
                const SizedBox(width: 6),
                Text(
                  trip.departureTime,
                  style: AppTheme.captionStyle,
                ),
              ],
            ),
            const Divider(color: AppTheme.borderColor, height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.card_travel, size: 16, color: AppTheme.accentBlue),
                    const SizedBox(width: 6),
                    Text(
                      'Slots Booked: ${trip.slotsBooked} / $totalSlots',
                      style: AppTheme.captionStyle.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Text(
                      'Manage Bookings',
                      style: AppTheme.captionStyle.copyWith(
                        color: AppTheme.accentGold,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Icon(Icons.chevron_right, size: 16, color: AppTheme.accentGold),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
