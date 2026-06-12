import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/widgets/custom_button.dart';
import 'package:parcel_mate/core/widgets/shimmer_card.dart';
import 'package:parcel_mate/features/auth/presentation/blocs/auth_cubit.dart';
import 'package:parcel_mate/features/trip/domain/entities/trip_entity.dart';
import 'package:parcel_mate/features/trip/presentation/blocs/trip_cubit.dart';
import 'package:parcel_mate/features/booking/presentation/screens/booking_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _fromSearchController = TextEditingController();
  final _toSearchController = TextEditingController();
  
  String _dateFilter = 'all'; // 'all' | 'today' | 'tomorrow' | 'week'
  DateTime? _selectedDate;

  final List<String> _cities = [
    'தேன்காசி (Tenkasi)',
    'திருநெல்வேலி (Tirunelveli)',
    'சென்னை (Chennai)',
    'பெங்களூரு (Bangalore)',
    'கோயம்புத்தூர் (Coimbatore)',
    'சேலம் (Salem)',
    'மதுரை (Madurai)',
    'கடையநல்லூர் (Kadayanallur)',
    'திருச்சி (Trichy)'
  ];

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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Find a Traveller'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchSection(),
            _buildDateFilterSection(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  _searchTrips();
                },
                color: AppTheme.accentGold,
                backgroundColor: AppTheme.cardBg,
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

                      // Exclude the user's own trips from the search results
                      List<TripEntity> filteredTrips = trips;
                      if (currentUserId != null) {
                        filteredTrips = filteredTrips.where((t) => t.travellerId != currentUserId).toList();
                      }

                      // Client side filtering for 'This Week'
                      if (_dateFilter == 'week') {
                        final now = DateTime.now();
                        final weekEnd = now.add(const Duration(days: 7));
                        filteredTrips = filteredTrips.where((t) => 
                          t.travelDate.isAfter(now.subtract(const Duration(days: 1))) &&
                          t.travelDate.isBefore(weekEnd)
                        ).toList();
                      }

                      if (filteredTrips.isEmpty) {
                        return _buildEmptyState();
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
                        itemCount: filteredTrips.length,
                        itemBuilder: (context, index) {
                          final trip = filteredTrips[index];
                          return _buildTripCard(trip);
                        },
                      );
                    } else if (state is TripError) {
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

  Widget _buildSearchSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildSearchDropdown(
                  controller: _fromSearchController,
                  hint: 'From City',
                  icon: Icons.my_location,
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.0),
                child: Icon(Icons.compare_arrows, color: AppTheme.accentGold),
              ),
              Expanded(
                child: _buildSearchDropdown(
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

  Widget _buildSearchDropdown({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppTheme.inputBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.accentBlue, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: controller.text.isEmpty ? null : controller.text,
                hint: Text(hint, style: AppTheme.captionStyle),
                dropdownColor: AppTheme.cardBg,
                icon: const Icon(Icons.arrow_drop_down, color: AppTheme.accentGold),
                style: AppTheme.bodyStyle,
                isExpanded: true,
                items: _cities.map((city) {
                  return DropdownMenuItem<String>(
                    value: city,
                    child: Text(city, overflow: TextOverflow.ellipsis),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() {
                    controller.text = val ?? '';
                  });
                  _searchTrips();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateFilterSection() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
      child: Row(
        children: [
          _datePill('All Trips', 'all'),
          _datePill('Today', 'today'),
          _datePill('Tomorrow', 'tomorrow'),
          _datePill('This Week', 'week'),
          _dateCustomPickerPill(),
        ],
      ),
    );
  }

  Widget _datePill(String label, String code) {
    final isSelected = _dateFilter == code;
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

  Widget _dateCustomPickerPill() {
    final isSelected = _selectedDate != null;
    final label = isSelected 
        ? DateFormat('dd MMM').format(_selectedDate!) 
        : 'Select Date 📅';

    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 60)),
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.dark(
                  primary: AppTheme.accentGold,
                  onPrimary: AppTheme.primaryBg,
                  surface: AppTheme.cardBg,
                  onSurface: Colors.white,
                ),
              ),
              child: child!,
            );
          },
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
                Icons.search_off_outlined,
                size: 64,
                color: AppTheme.mutedText,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No Trips Found',
              style: AppTheme.titleStyle.copyWith(color: AppTheme.accentGold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'No travellers on this route yet. Check tomorrow!',
              style: AppTheme.captionStyle,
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

  Widget _buildTripCard(TripEntity trip) {
    IconData modeIcon = Icons.directions_bus;
    if (trip.travelMode == 'train') {
      modeIcon = Icons.train;
    } else if (trip.travelMode == 'car') {
      modeIcon = Icons.directions_car;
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
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppTheme.accentGold.withOpacity(0.15),
                    child: Text(
                      trip.travellerName.isNotEmpty ? trip.travellerName[0].toUpperCase() : 'T',
                      style: AppTheme.bodyStyle.copyWith(color: AppTheme.accentGold, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(trip.travellerName, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.star, color: AppTheme.accentGold, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            '${trip.travellerRating.toStringAsFixed(1)} Rating',
                            style: AppTheme.captionStyle.copyWith(fontWeight: FontWeight.bold),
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
          const Divider(color: AppTheme.borderColor, height: 24),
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
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.pin_drop, size: 14, color: AppTheme.mutedText),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  trip.departurePoint,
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '₹${trip.pricePerParcel.toStringAsFixed(0)} / parcel',
                    style: AppTheme.titleStyle.copyWith(fontSize: 18, color: AppTheme.accentGreen),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${trip.slotsAvailable} Slots Available',
                    style: AppTheme.captionStyle.copyWith(color: AppTheme.accentBlue),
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
