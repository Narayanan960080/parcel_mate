import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/widgets/custom_button.dart';
import 'package:parcel_mate/core/widgets/glass_container.dart';
import 'package:parcel_mate/core/widgets/shimmer_card.dart';
import 'package:parcel_mate/features/auth/presentation/blocs/auth_cubit.dart';
import 'package:parcel_mate/features/trip/domain/entities/trip_entity.dart';
import 'package:parcel_mate/features/trip/domain/repositories/trip_repository.dart';
import 'package:parcel_mate/features/trip/presentation/blocs/trip_cubit.dart';
import 'package:parcel_mate/features/booking/presentation/screens/booking_screen.dart';
import 'package:parcel_mate/core/services/cities_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TripCubit>(
      create: (context) => TripCubit(context.read<TripRepository>()),
      child: const _HomeScreenContent(),
    );
  }
}

class _HomeScreenContent extends StatefulWidget {
  const _HomeScreenContent();

  @override
  State<_HomeScreenContent> createState() => _HomeScreenContentState();
}

class _HomeScreenContentState extends State<_HomeScreenContent> {
  final _fromSearchController = TextEditingController();
  final _toSearchController = TextEditingController();

  String _dateFilter = 'all'; // 'all' | 'today' | 'tomorrow' | 'week'
  DateTime? _selectedDate;

  List<String> get _cities => CitiesService().cities;

  @override
  void initState() {
    super.initState();
    _searchTrips();
  }

  @override
  void dispose() {
    _fromSearchController.dispose();
    _toSearchController.dispose();
    super.dispose();
  }

  void _searchTrips() {
    DateTime? filterDate;
    if (_dateFilter == 'today') {
      filterDate = DateTime.now();
    } else if (_dateFilter == 'tomorrow') {
      filterDate = DateTime.now().add(const Duration(days: 1));
    }
    context.read<TripCubit>().watchTrips(
      fromCity: _fromSearchController.text,
      toCity: _toSearchController.text,
      date: filterDate ?? _selectedDate,
    );
  }

  void _clearSearch() {
    _fromSearchController.clear();
    _toSearchController.clear();
    setState(() {
      _dateFilter = 'all';
      _selectedDate = null;
    });
    _searchTrips();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Find a Traveller'),
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [const Color(0xFF0F172A), const Color(0xFF1E293B)]
                    : [const Color(0xFFF1F5F9), const Color(0xFFE2E8F0)],
              ),
            ),
          ),
          // Floating background blobs
          Positioned(
            top: 80,
            left: -30,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.accentBlue.withValues(alpha: isDark ? 0.08 : 0.12),
              ),
            ),
          ),
          Positioned(
            bottom: 120,
            right: -40,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.accentGold.withValues(alpha: isDark ? 0.06 : 0.1),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildSearchSection(context),
                _buildDateFilterSection(context),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async => _searchTrips(),
                    color: AppTheme.accentGold,
                    backgroundColor: Theme.of(context).cardColor,
                    child: BlocBuilder<TripCubit, TripState>(
                      builder: (context, state) {
                        if (state is TripLoading) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24.0),
                            child: ShimmerCard.tripListLoader(),
                          );
                        } else if (state is TripsLoaded) {
                          final trips = state.trips;

                          final authState = context.read<AuthCubit>().state;
                          String? currentUserId;
                          if (authState is AuthAuthenticated) {
                            currentUserId = authState.user.id;
                          }

                          List<TripEntity> filteredTrips = trips;
                          if (currentUserId != null) {
                            filteredTrips = filteredTrips
                                .where((t) => t.travellerId != currentUserId)
                                .toList();
                          }

                          if (_dateFilter == 'week') {
                            final now = DateTime.now();
                            final weekEnd = now.add(const Duration(days: 7));
                            filteredTrips = filteredTrips
                                .where(
                                  (t) =>
                                      t.travelDate.isAfter(
                                        now.subtract(const Duration(days: 1)),
                                      ) &&
                                      t.travelDate.isBefore(weekEnd),
                                )
                                .toList();
                          }

                          if (filteredTrips.isEmpty) {
                            return _buildEmptyState(context);
                          }

                          return ListView.builder(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24.0,
                              vertical: 12.0,
                            ),
                            itemCount: filteredTrips.length,
                            itemBuilder: (context, index) =>
                                _buildTripCard(context, filteredTrips[index]),
                          );
                        } else if (state is TripError) {
                          return Center(
                            child: Text(
                              'Error: ${state.message}',
                              style: Theme.of(context).textTheme.bodyLarge!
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
        ],
      ),
    );
  }

  // ── Search card ────────────────────────────────────────────────────────────
  Widget _buildSearchSection(BuildContext context) {
    return GlassContainer(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildSearchDropdown(
                  context,
                  controller: _fromSearchController,
                  hint: 'From City',
                  icon: Icons.my_location,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppTheme.accentGold.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.compare_arrows,
                    color: AppTheme.accentGold,
                    size: 18,
                  ),
                ),
              ),
              Expanded(
                child: _buildSearchDropdown(
                  context,
                  controller: _toSearchController,
                  hint: 'To City',
                  icon: Icons.location_on,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: 'Search Trips',
                  height: 44,
                  onPressed: _searchTrips,
                ),
              ),
              const SizedBox(width: 12),
              CustomButton(
                text: 'Clear',
                isPrimary: false,
                width: 80,
                height: 44,
                onPressed: _clearSearch,
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showCityPicker(
    BuildContext context, {
    required TextEditingController controller,
    required String title,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppTheme.cardBg
          : AppTheme.lightCardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final currentSelection = controller.text;
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppTheme.borderColor
                        : AppTheme.lightBorderColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: Theme.of(ctx).textTheme.titleLarge!.copyWith(
                  color: AppTheme.accentGold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _cities.length,
                  separatorBuilder: (c, i) => Divider(
                    color: isDark
                        ? AppTheme.borderColor
                        : AppTheme.lightBorderColor,
                    height: 1,
                  ),
                  itemBuilder: (context, index) {
                    final city = _cities[index];
                    final isSelected = currentSelection == city;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        city,
                        style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                          color: isSelected
                              ? AppTheme.accentGold
                              : (isDark
                                    ? Colors.white
                                    : AppTheme.lightOnSurface),
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(
                              Icons.check_circle,
                              color: AppTheme.accentGold,
                            )
                          : null,
                      onTap: () {
                        setState(() {
                          controller.text = city;
                        });
                        Navigator.pop(ctx);
                        _searchTrips();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── City dropdown trigger ──────────────────────────────────────────────────
  Widget _buildSearchDropdown(
    BuildContext context, {
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inputBg = isDark ? AppTheme.inputBg : AppTheme.lightCardBg;
    final border = isDark ? AppTheme.borderColor : AppTheme.lightBorderColor;
    final iconColor = isDark ? AppTheme.accentBlue : AppTheme.lightLabelCaps;
    final textStyle = Theme.of(context).textTheme.bodyLarge;
    final textColor   = isDark ?  Colors.white       : AppTheme.lightOnSurface;
    return InkWell(
      onTap: () => _showCityPicker(
        context,
        controller: controller,
        title: 'Select $hint',
      ),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: inputBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: border, width: 1.0),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                controller.text.isEmpty ? hint : controller.text,
                style: textStyle!.copyWith(
                  color: controller.text.isEmpty
                      ? (isDark ? AppTheme.mutedText : AppTheme.lightHintText)
                      :textColor ,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
             Icon(Icons.arrow_drop_down, color: textColor),
          ],
        ),
      ),
    );
  }

  // ── Date filter pills ──────────────────────────────────────────────────────
  Widget _buildDateFilterSection(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
      child: Row(
        children: [
          _datePill(context, 'All Trips', 'all'),
          _datePill(context, 'Today', 'today'),
          _datePill(context, 'Tomorrow', 'tomorrow'),
          _datePill(context, 'This Week', 'week'),
          _dateCustomPickerPill(context),
        ],
      ),
    );
  }

  Widget _datePill(BuildContext context, String label, String code) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSelected = _dateFilter == code;
    final inactiveBg = isDark ? AppTheme.cardBg : AppTheme.lightCardBg;
    final inactiveBdr = isDark
        ? AppTheme.borderColor
        : AppTheme.lightBorderColor;
    final inactiveText = isDark ? Colors.white : AppTheme.lightOnSurface;

    return GestureDetector(
      onTap: () {
        setState(() {
          _dateFilter = code;
          _selectedDate = null;
        });
        _searchTrips();
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.accentGold : inactiveBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.accentGold : inactiveBdr,
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall!.copyWith(
            fontWeight: FontWeight.bold,
            color: isSelected ? AppTheme.lightOnSurface : inactiveText,
          ),
        ),
      ),
    );
  }

  Widget _dateCustomPickerPill(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSelected = _selectedDate != null;
    final label = isSelected
        ? DateFormat('dd MMM').format(_selectedDate!)
        : 'Select Date 📅';
    final inactiveBg = isDark ? AppTheme.cardBg : AppTheme.lightCardBg;
    final inactiveBdr = isDark
        ? AppTheme.borderColor
        : AppTheme.lightBorderColor;
    final inactiveText = isDark ? Colors.white : AppTheme.lightOnSurface;

    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 60)),
          builder: (context, child) => Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.dark(
                primary: AppTheme.accentGold,
                onPrimary: AppTheme.primaryBg,
                surface: AppTheme.cardBg,
                onSurface: Colors.white,
              ),
            ),
            child: child!,
          ),
        );
        if (picked != null) {
          setState(() {
            _selectedDate = picked;
            _dateFilter = 'custom';
          });
          _searchTrips();
        }
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.accentGold : inactiveBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.accentGold : inactiveBdr,
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall!.copyWith(
            fontWeight: FontWeight.bold,
            color: isSelected ? AppTheme.lightOnSurface : inactiveText,
          ),
        ),
      ),
    );
  }

  // ── Empty state ────────────────────────────────────────────────────────────
  Widget _buildEmptyState(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconBg = isDark ? AppTheme.cardBg : AppTheme.lightEmptyIconBg;
    final border = isDark ? AppTheme.borderColor : AppTheme.lightBorderColor;
    final iconClr = isDark ? AppTheme.mutedText : AppTheme.lightEmptyIconColor;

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
              child: Icon(Icons.search_off_outlined, size: 64, color: iconClr),
            ),
            const SizedBox(height: 24),
            Text(
              'No Trips Found',
              style: Theme.of(
                context,
              ).textTheme.titleLarge!.copyWith(color: AppTheme.accentGold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'No travellers on this route yet. Check tomorrow!',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            CustomButton(
              text: 'Clear All Filters',
              width: 180,
              onPressed: _clearSearch,
            ),
          ],
        ),
      ),
    );
  }

  // ── Trip card ──────────────────────────────────────────────────────────────
  Widget _buildTripCard(BuildContext context, TripEntity trip) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? AppTheme.borderColor : AppTheme.lightBorderColor;
    final muted = isDark ? AppTheme.mutedText : AppTheme.lightMutedText;
    final onSurf = isDark ? Colors.white : AppTheme.lightOnSurface;
    final priceClr = isDark ? AppTheme.accentGreen : AppTheme.lightAccentGreen;

    IconData modeIcon = Icons.directions_bus;
    if (trip.travelMode == 'train') modeIcon = Icons.train;
    if (trip.travelMode == 'car') modeIcon = Icons.directions_car;

    return GlassContainer(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Traveller row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppTheme.accentGold.withValues(
                      alpha: 0.15,
                    ),
                    child: Text(
                      trip.travellerName.isNotEmpty
                          ? trip.travellerName[0].toUpperCase()
                          : 'T',
                      style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                        color: AppTheme.accentGold,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trip.travellerName,
                        style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: onSurf,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: AppTheme.accentGold,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${trip.travellerRating.toStringAsFixed(1)} Rating',
                            style: Theme.of(context).textTheme.bodySmall!
                                .copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              Icon(modeIcon, color: AppTheme.accentGold, size: 24),
            ],
          ),
          Divider(color: border.withValues(alpha: 0.4), height: 24),
          // Route
          Text(
            '${trip.fromCity} ➔ ${trip.toCity}',
            style: Theme.of(context).textTheme.bodyLarge!.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: onSurf,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.calendar_today, size: 14, color: muted),
              const SizedBox(width: 6),
              Text(
                DateFormat('dd MMM yyyy').format(trip.travelDate),
                style: Theme.of(
                  context,
                ).textTheme.bodySmall!.copyWith(color: muted),
              ),
              const SizedBox(width: 16),
              Icon(Icons.access_time, size: 14, color: muted),
              const SizedBox(width: 6),
              Text(
                trip.departureTime,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall!.copyWith(color: muted),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.pin_drop, size: 14, color: muted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  trip.departurePoint,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall!.copyWith(color: muted),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          Divider(color: border.withValues(alpha: 0.4), height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '₹${trip.pricePerParcel.toStringAsFixed(0)} / parcel',
                    style: Theme.of(context).textTheme.titleLarge!.copyWith(
                      fontSize: 18,
                      color: priceClr,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${trip.slotsAvailable} Slots Available',
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                      color: isDark
                          ? AppTheme.accentBlue
                          : AppTheme.lightLabelCaps,
                    ),
                  ),
                ],
              ),
              CustomButton(
                text: 'Book Carrying',
                width: 120,
                height: 40,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => BookingScreen(trip: trip),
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
