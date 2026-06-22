import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/widgets/custom_button.dart';
import 'package:parcel_mate/core/widgets/shimmer_card.dart';
import 'package:parcel_mate/features/auth/presentation/blocs/auth_cubit.dart';
import 'package:parcel_mate/features/booking/domain/entities/booking_entity.dart';
import 'package:parcel_mate/features/booking/domain/repositories/booking_repository.dart';
import 'package:parcel_mate/features/booking/presentation/blocs/booking_cubit.dart';
import 'package:parcel_mate/features/booking/presentation/screens/tracking_screen.dart';
import 'package:parcel_mate/features/booking/presentation/widgets/upi_payment_sheet.dart';

class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<BookingCubit>(
      create: (context) => BookingCubit(context.read<BookingRepository>()),
      child: const _MyBookingsScreenContent(),
    );
  }
}

class _MyBookingsScreenContent extends StatefulWidget {
  const _MyBookingsScreenContent();

  @override
  State<_MyBookingsScreenContent> createState() => _MyBookingsScreenContentState();
}

class _MyBookingsScreenContentState extends State<_MyBookingsScreenContent> {
  String _activeFilter = 'active';   // 'active' | 'completed' | 'cancelled'
  String _roleFilter   = 'sender';   // 'sender'  | 'traveller'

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
    final isDark  = Theme.of(context).brightness == Brightness.dark;
    final cardBg  = isDark ? AppTheme.cardBg      : AppTheme.lightCardBg;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bookings'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppTheme.accentGold),
            onPressed: _loadBookings,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildRoleToggle(context),
            _buildFilterTabs(context),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async => _loadBookings(),
                color: AppTheme.accentGold,
                backgroundColor: cardBg,
                child: BlocBuilder<BookingCubit, BookingState>(
                  builder: (context, state) {
                    if (state is BookingLoading) {
                      return Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: ShimmerCard.tripListLoader(),
                      );
                    } else if (state is BookingsLoaded) {
                      final filtered = _filterBookings(state.bookings);
                      if (filtered.isEmpty) return _buildEmptyState(context);
                      return ListView.builder(
                        padding: const EdgeInsets.all(24.0),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) =>
                            _buildBookingCard(context, filtered[index]),
                      );
                    } else if (state is BookingError) {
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
          ],
        ),
      ),
    );
  }

  // ── Role toggle (Sent Parcels / Carry Tasks) ───────────────────────────────
  Widget _buildRoleToggle(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg     = isDark ? AppTheme.inputBg      : AppTheme.lightCardBg;
    final border = isDark ? AppTheme.borderColor  : AppTheme.lightBorderColor;

    return Container(
      margin: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border, width: 0.5),
      ),
      child: Row(
        children: [
          Expanded(child: _roleToggleButton(context, 'Sent Parcels', 'sender')),
          Expanded(child: _roleToggleButton(context, 'Carry Tasks', 'traveller')),
        ],
      ),
    );
  }

  Widget _roleToggleButton(BuildContext context, String label, String role) {
    final isDark     = Theme.of(context).brightness == Brightness.dark;
    final isSelected = _roleFilter == role;
    final muted      = isDark ? AppTheme.mutedText : AppTheme.lightMutedText;
    final textColor   = isDark ? AppTheme.accentGold       : AppTheme.lightOnSurface;

    return GestureDetector(
      onTap: () {
        if (_roleFilter != role) {
          setState(() => _roleFilter = role);
          _loadBookings();
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.accentGold.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: isSelected
              ? Border.all(color: AppTheme.accentGold.withValues(alpha: 0.4))
              : null,
        ),
        child: Center(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge!.copyWith(
              fontWeight: FontWeight.bold,
              color: isSelected ? textColor: muted,
            ),
          ),
        ),
      ),
    );
  }

  // ── Filter tabs (Active / Completed / Cancelled) ───────────────────────────
  Widget _buildFilterTabs(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _filterTab(context, 'Active', 'active'),
          _filterTab(context, 'Completed', 'completed'),
          _filterTab(context, 'Cancelled', 'cancelled'),
        ],
      ),
    );
  }

  Widget _filterTab(BuildContext context, String label, String code) {
    final isDark      = Theme.of(context).brightness == Brightness.dark;
    final isSelected  = _activeFilter == code;
    final inactiveBg  = isDark ? AppTheme.cardBg      : AppTheme.lightCardBg;
    final inactiveBdr = isDark ? AppTheme.borderColor : AppTheme.lightBorderColor;
    final inactiveTxt = isDark ? Colors.white         : AppTheme.lightOnSurface;

    return GestureDetector(
      onTap: () => setState(() => _activeFilter = code),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.accentGold : inactiveBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.accentGold : inactiveBdr,
            width: 0.5,
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall!.copyWith(
            fontWeight: FontWeight.bold,
            color: isSelected ? AppTheme.lightOnSurface : inactiveTxt,
          ),
        ),
      ),
    );
  }

  List<BookingEntity> _filterBookings(List<BookingEntity> list) {
    if (_activeFilter == 'active') {
      return list
          .where((b) => b.status != 'delivered' && b.status != 'payment_requested' && b.status != 'cancelled')
          .toList();
    } else if (_activeFilter == 'completed') {
      return list.where((b) => b.status == 'delivered' || b.status == 'payment_requested').toList();
    } else {
      return list.where((b) => b.status == 'cancelled').toList();
    }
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
              child: Icon(Icons.backpack_outlined, size: 64, color: iconClr),
            ),
            const SizedBox(height: 24),
            Text(
              'No Bookings Found',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge!
                  .copyWith(color: AppTheme.accentGold),
            ),
            const SizedBox(height: 8),
            Text(
              'You do not have any $_activeFilter bookings at the moment.',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showUpiPaymentSheet(BuildContext context, BookingEntity booking) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppTheme.cardBg
          : AppTheme.lightCardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return UpiPaymentSheet(
          amount: booking.totalAmount,
          onPaymentSuccess: () {
            context.read<BookingCubit>().updateBookingStatus(booking.id, 'confirmed');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Payment of ₹${booking.totalAmount.toStringAsFixed(2)} successful! Booking Confirmed.'),
                backgroundColor: AppTheme.accentGreen,
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
          onPaymentError: (error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Payment failed: $error'),
                backgroundColor: AppTheme.errorRed,
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildRoleActions(BuildContext context, BookingEntity booking, Color muted) {
    if (_roleFilter == 'sender') {
      if (booking.status == 'pending') {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.accentGold.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Text(
            'Waiting for traveller acceptance',
            style: TextStyle(color: AppTheme.accentGold, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        );
      } else if (booking.status == 'accepted') {
        return CustomButton(
          text: 'Pay via UPI 💳',
          width: 140,
          height: 40,
          onPressed: () => _showUpiPaymentSheet(context, booking),
        );
      } else if (booking.status == 'payment_requested') {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.accentBlue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Text(
            'Payment Requested (Pending Release)',
            style: TextStyle(color: AppTheme.accentBlue, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        );
      } else if (booking.status == 'cancelled') {
        return const SizedBox.shrink();
      } else {
        // confirmed, picked_up, in_transit, reached_destination, delivered
        return CustomButton(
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
        );
      }
    } else {
      // Traveller view
      if (booking.status == 'pending') {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorRed,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                minimumSize: Size.zero,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () => context.read<BookingCubit>().updateBookingStatus(booking.id, 'cancelled'),
              child: const Text('Decline', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentGold,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                minimumSize: Size.zero,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () => context.read<BookingCubit>().updateBookingStatus(booking.id, 'accepted'),
              child: const Text('Accept', style: TextStyle(color: Colors.black, fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      } else if (booking.status == 'delivered') {
        return CustomButton(
          text: 'Request Payment Release 💰',
          width: 180,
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
        );
      } else if (booking.status == 'payment_requested') {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.accentBlue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Text(
            'Payment Release Requested',
            style: TextStyle(color: AppTheme.accentBlue, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        );
      } else if (booking.status == 'cancelled') {
        return const SizedBox.shrink();
      } else {
        // accepted (waiting for sender payment), confirmed, picked_up, in_transit, reached_destination
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (booking.status == 'accepted')
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.accentGold.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Waiting for payment',
                  style: TextStyle(color: AppTheme.accentGold, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            CustomButton(
              text: 'Track Parcel 📍',
              width: 120,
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
        );
      }
    }
  }

  // ── Booking card ───────────────────────────────────────────────────────────
  Widget _buildBookingCard(BuildContext context, BookingEntity booking) {
    final isDark   = Theme.of(context).brightness == Brightness.dark;
    final cardBg   = isDark ? AppTheme.cardBg      : AppTheme.lightCardBg;
    final border   = isDark ? AppTheme.borderColor : AppTheme.lightBorderColor;
    final muted    = isDark ? AppTheme.mutedText   : AppTheme.lightMutedText;
    final onSurf   = isDark ? Colors.white         : AppTheme.lightOnSurface;
    final priceClr = isDark ? AppTheme.accentGreen : AppTheme.lightAccentGreen;

    // ── Status badge — light-mode semantic colours ─────────────────────────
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
        border: Border.all(color: border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row: booking ID + status badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'BOOKING ID: ${booking.id.substring(0, 10).toUpperCase()}',
                style: Theme.of(context).textTheme.labelLarge!.copyWith(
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
                  booking.status.replaceAll('_', ' ').toUpperCase(),
                  style: Theme.of(context).textTheme.labelLarge!.copyWith(
                    color: badgeText,
                    fontSize: 10,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          Divider(color: border, height: 24),
          // Parcel description
          Text(
            booking.parcelDescription,
            style: Theme.of(context).textTheme.bodyLarge!.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: onSurf,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Size: ${booking.parcelSize.toUpperCase()} | Weight: ${booking.parcelWeight}',
            style: Theme.of(context).textTheme.bodySmall!.copyWith(color: muted),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.pin_drop, size: 14, color: muted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'To: ${booking.deliveryAddress}',
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(color: muted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          Divider(color: border, height: 24),
          // Price + Actions
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '₹${booking.totalAmount.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.titleLarge!.copyWith(
                  fontSize: 18,
                  color: priceClr,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _buildRoleActions(context, booking, muted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
