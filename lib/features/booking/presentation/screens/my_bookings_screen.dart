import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/widgets/custom_button.dart';
import 'package:parcel_mate/core/widgets/shimmer_card.dart';
import 'package:parcel_mate/features/auth/presentation/blocs/auth_cubit.dart';
import 'package:parcel_mate/features/booking/domain/entities/booking_entity.dart';
import 'package:parcel_mate/features/booking/presentation/blocs/booking_cubit.dart';
import 'package:parcel_mate/features/booking/presentation/screens/tracking_screen.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  String _activeFilter = 'active'; // 'active' | 'completed' | 'cancelled'
  String _roleFilter = 'sender'; // 'sender' | 'traveller'

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  void _loadBookings() {
    final auth = context.read<AuthCubit>().state;
    if (auth is AuthAuthenticated) {
      if (_roleFilter == 'traveller') {
        context.read<BookingCubit>().watchBookingsForTraveller(auth.user.id);
      } else {
        context.read<BookingCubit>().watchBookingsForSender(auth.user.id);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bookings'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppTheme.accentGold),
            onPressed: _loadBookings,
          )
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildRoleToggle(),
            _buildFilterTabs(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  _loadBookings();
                },
                color: AppTheme.accentGold,
                backgroundColor: AppTheme.cardBg,
                child: BlocBuilder<BookingCubit, BookingState>(
                  builder: (context, state) {
                    if (state is BookingLoading) {
                      return Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: ShimmerCard.tripListLoader(),
                      );
                    } else if (state is BookingsLoaded) {
                      final filtered = _filterBookings(state.bookings);
                      if (filtered.isEmpty) {
                        return _buildEmptyState();
                      }
                      return ListView.builder(
                        padding: const EdgeInsets.all(24.0),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final booking = filtered[index];
                          return _buildBookingCard(booking);
                        },
                      );
                    } else if (state is BookingError) {
                      return Center(child: Text('Error: ${state.message}', style: AppTheme.bodyStyle.copyWith(color: AppTheme.errorRed)));
                    }
                    return _buildEmptyState();
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleToggle() {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTheme.inputBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: _roleToggleButton('Sent Parcels 📦', 'sender'),
          ),
          Expanded(
            child: _roleToggleButton('Carry Tasks 🚌', 'traveller'),
          ),
        ],
      ),
    );
  }

  Widget _roleToggleButton(String label, String role) {
    final isSelected = _roleFilter == role;
    return GestureDetector(
      onTap: () {
        if (_roleFilter != role) {
          setState(() {
            _roleFilter = role;
          });
          _loadBookings();
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.accentGold.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: isSelected ? Border.all(color: AppTheme.accentGold.withOpacity(0.3)) : null,
        ),
        child: Center(
          child: Text(
            label,
            style: AppTheme.bodyStyle.copyWith(
              fontWeight: FontWeight.bold,
              color: isSelected ? AppTheme.accentGold : AppTheme.mutedText,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _filterTab('Active', 'active'),
          _filterTab('Completed', 'completed'),
          _filterTab('Cancelled', 'cancelled'),
        ],
      ),
    );
  }

  Widget _filterTab(String label, String code) {
    final isSelected = _activeFilter == code;
    return GestureDetector(
      onTap: () => setState(() => _activeFilter = code),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.accentGold : AppTheme.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppTheme.accentGold : AppTheme.borderColor),
        ),
        child: Text(
          label,
          style: AppTheme.captionStyle.copyWith(
            fontWeight: FontWeight.bold,
            color: isSelected ? AppTheme.primaryBg : Colors.white,
          ),
        ),
      ),
    );
  }

  List<BookingEntity> _filterBookings(List<BookingEntity> list) {
    if (_activeFilter == 'active') {
      return list.where((b) => b.status != 'delivered' && b.status != 'cancelled').toList();
    } else if (_activeFilter == 'completed') {
      return list.where((b) => b.status == 'delivered').toList();
    } else {
      return list.where((b) => b.status == 'cancelled').toList();
    }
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
                Icons.backpack_outlined,
                size: 64,
                color: AppTheme.mutedText,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No Bookings Found',
              style: AppTheme.titleStyle.copyWith(color: AppTheme.accentGold),
            ),
            const SizedBox(height: 8),
            Text(
              'You do not have any $_activeFilter bookings at the moment.',
              style: AppTheme.captionStyle,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingCard(BookingEntity booking) {
    Color badgeColor = AppTheme.accentGold;
    if (booking.status == 'picked_up' || booking.status == 'in_transit') {
      badgeColor = AppTheme.accentBlue;
    } else if (booking.status == 'delivered') {
      badgeColor = AppTheme.accentGreen;
    } else if (booking.status == 'cancelled') {
      badgeColor = AppTheme.errorRed;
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
              Text(
                'BOOKING ID: ${booking.id.substring(0, 10).toUpperCase()}',
                style: AppTheme.labelStyle,
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: badgeColor.withOpacity(0.3)),
                ),
                child: Text(
                  booking.status.replaceAll('_', ' ').toUpperCase(),
                  style: AppTheme.labelStyle.copyWith(color: badgeColor, fontSize: 10),
                ),
              ),
            ],
          ),
          const Divider(color: AppTheme.borderColor, height: 24),
          Text(
            booking.parcelDescription,
            style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text(
            'Size: ${booking.parcelSize.toUpperCase()} | Weight: ${booking.parcelWeight}',
            style: AppTheme.captionStyle,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.pin_drop, size: 14, color: AppTheme.mutedText),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'To: ${booking.deliveryAddress}',
                  style: AppTheme.captionStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const Divider(color: AppTheme.borderColor, height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '₹${booking.totalAmount.toStringAsFixed(2)}',
                style: AppTheme.titleStyle.copyWith(fontSize: 18, color: AppTheme.accentGreen),
              ),
              CustomButton(
                text: 'Track Parcel 📍',
                width: 130,
                height: 40,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => TrackingScreen(bookingId: booking.id),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
