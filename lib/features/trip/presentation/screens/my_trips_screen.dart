import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/widgets/custom_button.dart';
import 'package:parcel_mate/core/widgets/shimmer_card.dart';
import 'package:parcel_mate/features/auth/presentation/blocs/auth_cubit.dart';
import 'package:parcel_mate/features/trip/domain/entities/trip_entity.dart';
import 'package:parcel_mate/features/trip/domain/repositories/trip_repository.dart';
import 'package:parcel_mate/features/trip/presentation/blocs/trip_cubit.dart';
import 'package:parcel_mate/features/trip/presentation/screens/post_trip_screen.dart';
import 'package:parcel_mate/features/trip/presentation/screens/trip_detail_screen.dart';

class MyTripsScreen extends StatelessWidget {
  const MyTripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TripCubit>(
      create: (context) => TripCubit(context.read<TripRepository>()),
      child: const _MyTripsScreenContent(),
    );
  }
}

class _MyTripsScreenContent extends StatefulWidget {
  const _MyTripsScreenContent();

  @override
  State<_MyTripsScreenContent> createState() => _MyTripsScreenContentState();
}

class _MyTripsScreenContentState extends State<_MyTripsScreenContent> {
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
      MaterialPageRoute(builder: (context) => const PostTripScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppTheme.cardBg : AppTheme.lightCardBg;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Posted Trips'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppTheme.accentGold),
            onPressed: _loadTrips,
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => _loadTrips(),
          color: AppTheme.accentGold,
          backgroundColor: cardBg,
          child: BlocBuilder<TripCubit, TripState>(
            builder: (context, state) {
              if (state is TripLoading) {
                return Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: ShimmerCard.tripListLoader(),
                );
              } else if (state is TripsLoaded) {
                final trips = state.trips;
                if (trips.isEmpty) return _buildEmptyState(context);
                return ListView.builder(
                  padding: const EdgeInsets.all(24.0),
                  itemCount: trips.length,
                  itemBuilder: (context, index) =>
                      _buildTripCard(context, trips[index]),
                );
              } else if (state is TripError) {
                return Center(
                  child: Text(
                    'Error: ${state.message}',
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge!
                        .copyWith(color: AppTheme.errorRed),
                  ),
                );
              }
              return _buildEmptyState(context);
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToPostTrip,
        backgroundColor: AppTheme.accentGold,
        child: Icon(
          Icons.add,
          color: Theme.of(context).brightness == Brightness.dark
              ? AppTheme.primaryBg
              : Colors.white,
          size: 28,
        ),
      ),
    );
  }

  // ── Empty state ────────────────────────────────────────────────────────────
  Widget _buildEmptyState(BuildContext context) {
    final isDark  = Theme.of(context).brightness == Brightness.dark;
    final iconBg  = isDark ? AppTheme.cardBg      : AppTheme.lightEmptyIconBg;
    final border  = isDark ? AppTheme.borderColor : AppTheme.lightBorderColor;
    final iconClr = isDark ? AppTheme.mutedText   : AppTheme.lightEmptyIconColor;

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
                color: iconBg,
                shape: BoxShape.circle,
                border: Border.all(color: border, width: 0.5),
              ),
              child: Icon(Icons.directions_bus_outlined,
                  size: 64, color: iconClr),
            ),
            const SizedBox(height: 24),
            Text(
              'No Trips Posted Yet',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge!
                  .copyWith(color: AppTheme.accentGold),
            ),
            const SizedBox(height: 8),
            Text(
              'Post your upcoming travel routes and start earning by carrying parcels.',
              style: Theme.of(context).textTheme.bodySmall,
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

  // ── Trip card ──────────────────────────────────────────────────────────────
  Widget _buildTripCard(BuildContext context, TripEntity trip) {
    final isDark  = Theme.of(context).brightness == Brightness.dark;
    final cardBg  = isDark ? AppTheme.cardBg      : AppTheme.lightCardBg;
    final border  = isDark ? AppTheme.borderColor : AppTheme.lightBorderColor;
    final muted   = isDark ? AppTheme.mutedText   : AppTheme.lightMutedText;
    final onSurf  = isDark ? Colors.white         : AppTheme.lightOnSurface;
    final priceClr= isDark ? AppTheme.accentGreen : AppTheme.lightAccentGreen;

    // ── Status badge colours ─────────────────────────────────────────────────
    // Reference: IN TRANSIT = gold bg / dark-gold text; COMPLETED = green bg / dark-green text
    Color badgeBg, badgeText, badgeBorder;
    switch (trip.status) {
      case 'in_transit':
        badgeBg     = isDark ? AppTheme.accentGold.withValues(alpha: 0.15)  : AppTheme.lightBadgeTransitBg;
        badgeText   = isDark ? AppTheme.accentGold                           : AppTheme.lightBadgeTransitText;
        badgeBorder = isDark ? AppTheme.accentGold.withValues(alpha: 0.3)   : AppTheme.lightBadgeTransitBg;
        break;
      case 'completed':
        badgeBg     = isDark ? AppTheme.accentGreen.withValues(alpha: 0.15) : AppTheme.lightBadgeDoneBg;
        badgeText   = isDark ? AppTheme.accentGreen                          : AppTheme.lightBadgeDoneText;
        badgeBorder = isDark ? AppTheme.accentGreen.withValues(alpha: 0.3)  : AppTheme.lightBadgeDoneBg;
        break;
      case 'cancelled':
        badgeBg     = AppTheme.errorRed.withValues(alpha: isDark ? 0.15 : 0.1);
        badgeText   = AppTheme.errorRed;
        badgeBorder = AppTheme.errorRed.withValues(alpha: 0.3);
        break;
      default: // active / open
        badgeBg     = isDark ? AppTheme.accentGold.withValues(alpha: 0.1)   : AppTheme.lightBadgeTransitBg;
        badgeText   = isDark ? AppTheme.accentGold                           : AppTheme.lightBadgeTransitText;
        badgeBorder = isDark ? AppTheme.accentGold.withValues(alpha: 0.2)   : AppTheme.lightBadgeTransitBg;
    }

    IconData modeIcon = Icons.directions_bus;
    if (trip.travelMode == 'train') modeIcon = Icons.train;
    if (trip.travelMode == 'car')   modeIcon = Icons.directions_car;

    final totalSlots = trip.slotsAvailable + trip.slotsBooked;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => TripDetailScreen(tripId: trip.id),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header: mode icon + status badge + price ──────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(modeIcon, color: AppTheme.accentGold, size: 20),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: badgeBorder),
                      ),
                      child: Text(
                        trip.status.replaceAll('_', ' ').toUpperCase(),
                        style: Theme.of(context).textTheme.labelLarge!.copyWith(
                          color: badgeText,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  '₹${trip.pricePerParcel.toStringAsFixed(0)} / parcel',
                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                    fontSize: 16,
                    color: priceClr,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // ── Route ─────────────────────────────────────────────────────
            Text(
              '${trip.fromCity} ➔ ${trip.toCity}',
              style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: onSurf,
              ),
            ),
            const SizedBox(height: 8),
            // ── Date + time ───────────────────────────────────────────────
            Row(
              children: [
                Icon(Icons.calendar_today, size: 14, color: muted),
                const SizedBox(width: 6),
                Text(
                  DateFormat('dd MMM yyyy').format(trip.travelDate),
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall!
                      .copyWith(color: muted),
                ),
                const SizedBox(width: 16),
                Icon(Icons.access_time, size: 14, color: muted),
                const SizedBox(width: 6),
                Text(
                  trip.departureTime,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall!
                      .copyWith(color: muted),
                ),
              ],
            ),
            Divider(color: border, height: 24),
            // ── Slots + manage ────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.card_travel, size: 16,
                        color: isDark ? AppTheme.accentBlue : AppTheme.lightLabelCaps),
                    const SizedBox(width: 6),
                    Text(
                      'Slots Booked: ${trip.slotsBooked} / $totalSlots',
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        fontWeight: FontWeight.bold,
                        color: muted,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Text(
                      'Manage Bookings',
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        color: Theme.of(context).primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Icon(Icons.chevron_right,
                        size: 16, color: Theme.of(context).primaryColor),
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
