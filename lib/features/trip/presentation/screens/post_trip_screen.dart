import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/widgets/custom_button.dart';
import 'package:parcel_mate/core/widgets/custom_input.dart';
import 'package:parcel_mate/features/auth/presentation/blocs/auth_cubit.dart';
import 'package:parcel_mate/features/trip/domain/entities/trip_entity.dart';
import 'package:parcel_mate/features/trip/presentation/blocs/trip_cubit.dart';

class PostTripScreen extends StatefulWidget {
  final bool isTab; // Whether it is displayed as a primary tab
  const PostTripScreen({super.key, this.isTab = false});

  @override
  State<PostTripScreen> createState() => _PostTripScreenState();
}

class _PostTripScreenState extends State<PostTripScreen> {
  final _formKey = GlobalKey<FormState>();
  final _departurePointController = TextEditingController();
  final _priceController = TextEditingController();
  
  String? _fromCity;
  String? _toCity;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  String _travelMode = 'bus'; // 'bus' | 'train' | 'car'
  int _slotsAvailable = 2;
  double _pricePerParcel = 150.0;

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
    _priceController.text = _pricePerParcel.toStringAsFixed(0);
  }

  @override
  void dispose() {
    _departurePointController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  double get _totalEarnings => _pricePerParcel * _slotsAvailable;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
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
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 20, minute: 0),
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
      setState(() => _selectedTime = picked);
    }
  }

  void _submitTrip() {
    if (_formKey.currentState!.validate()) {
      if (_fromCity == null || _toCity == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select From and To cities'), backgroundColor: AppTheme.errorRed),
        );
        return;
      }
      if (_fromCity == _toCity) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Source and Destination cities cannot be the same'), backgroundColor: AppTheme.errorRed),
        );
        return;
      }
      if (_selectedDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please pick a travel date'), backgroundColor: AppTheme.errorRed),
        );
        return;
      }
      if (_selectedTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select departure time'), backgroundColor: AppTheme.errorRed),
        );
        return;
      }

      final authState = context.read<AuthCubit>().state;
      if (authState is AuthAuthenticated) {
        context.read<TripCubit>().postTrip(
              travellerId: authState.user.id,
              travellerName: authState.user.name,
              travellerPhone: authState.user.phone,
              travellerRating: authState.user.rating,
              fromCity: _fromCity!,
              toCity: _toCity!,
              travelDate: _selectedDate!,
              departureTime: _selectedTime!.format(context),
              departurePoint: _departurePointController.text.trim(),
              travelMode: _travelMode,
              slotsAvailable: _slotsAvailable,
              pricePerParcel: _pricePerParcel,
            );
      }
    }
  }

  void _showSuccessBottomSheet(TripEntity trip) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      isDismissible: false,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: AppTheme.borderColor,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 24),
              const CircleAvatar(
                radius: 36,
                backgroundColor: AppTheme.accentGreen,
                child: Icon(Icons.check, size: 40, color: AppTheme.primaryBg),
              ),
              const SizedBox(height: 16),
              Text(
                'Trip Posted Successfully! 🚌',
                style: AppTheme.titleStyle.copyWith(color: AppTheme.accentGold),
              ),
              const SizedBox(height: 12),
              Text(
                '${trip.fromCity} ➔ ${trip.toCity}',
                style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                'Date: ${DateFormat('dd MMM yyyy').format(trip.travelDate)} | Time: ${trip.departureTime}',
                style: AppTheme.captionStyle,
              ),
              const SizedBox(height: 8),
              Text(
                'Estimated Max Earnings: ₹${_totalEarnings.toStringAsFixed(0)}',
                style: AppTheme.bodyStyle.copyWith(color: AppTheme.accentGreen, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 28),
              CustomButton(
                text: 'Done',
                onPressed: () {
                  Navigator.of(ctx).pop(); // Dismiss sheet
                  // Re-fetch traveller trips
                  final auth = context.read<AuthCubit>().state;
                  if (auth is AuthAuthenticated) {
                    context.read<TripCubit>().watchTravellerTrips(auth.user.id);
                  }
                  if (!widget.isTab) {
                    Navigator.of(context).pop();
                  } else {
                    // Switch to Home tab (which shows traveller's posted trips)
                    // We will trigger a state change or navigation routing if needed
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TripCubit, TripState>(
      listener: (context, state) {
        if (state is TripPostSuccess) {
          // Clear inputs
          _departurePointController.clear();
          setState(() {
            _fromCity = null;
            _toCity = null;
            _selectedDate = null;
            _selectedTime = null;
            _slotsAvailable = 2;
            _pricePerParcel = 150.0;
            _priceController.text = '150';
          });
          _showSuccessBottomSheet(state.trip);
        } else if (state is TripError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: AppTheme.errorRed),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Post My Trip'),
          automaticallyImplyLeading: !widget.isTab,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // From & To City select
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('FROM', style: AppTheme.labelStyle),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              value: _fromCity,
                              dropdownColor: AppTheme.cardBg,
                              hint: Text('Origin', style: AppTheme.captionStyle),
                              decoration: _dropdownDecoration(),
                              items: _cities.map((city) {
                                return DropdownMenuItem(value: city, child: Text(city, overflow: TextOverflow.ellipsis));
                              }).toList(),
                              onChanged: (val) => setState(() => _fromCity = val),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(Icons.arrow_forward, color: AppTheme.accentGold, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('TO', style: AppTheme.labelStyle),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              value: _toCity,
                              dropdownColor: AppTheme.cardBg,
                              hint: Text('Destination', style: AppTheme.captionStyle),
                              decoration: _dropdownDecoration(),
                              items: _cities.map((city) {
                                return DropdownMenuItem(value: city, child: Text(city, overflow: TextOverflow.ellipsis));
                              }).toList(),
                              onChanged: (val) => setState(() => _toCity = val),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Date & Time pickers
                  Row(
                    children: [
                      Expanded(
                        child: CustomInput(
                          labelText: 'TRAVEL DATE',
                          hintText: _selectedDate == null 
                              ? 'Pick Date' 
                              : DateFormat('dd MMM yyyy').format(_selectedDate!),
                          readOnly: true,
                          prefixIcon: const Icon(Icons.calendar_today, color: AppTheme.accentBlue),
                          onTap: _pickDate,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: CustomInput(
                          labelText: 'DEPARTURE TIME',
                          hintText: _selectedTime == null 
                              ? 'Pick Time' 
                              : _selectedTime!.format(context),
                          readOnly: true,
                          prefixIcon: const Icon(Icons.access_time, color: AppTheme.accentBlue),
                          onTap: _pickTime,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  CustomInput(
                    controller: _departurePointController,
                    labelText: 'DEPARTURE POINT',
                    hintText: 'e.g. Tenkasi New Bus Stand',
                    prefixIcon: const Icon(Icons.pin_drop, color: AppTheme.accentBlue),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter departure point location';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // Travel Mode toggle buttons
                  Text('TRAVEL MODE', style: AppTheme.labelStyle),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: _modeButton('bus', Icons.directions_bus, 'Bus')),
                      const SizedBox(width: 8),
                      Expanded(child: _modeButton('train', Icons.train, 'Train')),
                      const SizedBox(width: 8),
                      Expanded(child: _modeButton('car', Icons.directions_car, 'Car')),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Slots Selection (1, 2, 3, 4+)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('SLOTS AVAILABLE', style: AppTheme.labelStyle),
                          const SizedBox(height: 4),
                          Text('Number of parcels you can carry', style: AppTheme.captionStyle),
                        ],
                      ),
                      Row(
                        children: [
                          _counterButton(Icons.remove, () {
                            if (_slotsAvailable > 1) {
                              setState(() => _slotsAvailable--);
                            }
                          }),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0),
                            child: Text(
                              '$_slotsAvailable',
                              style: AppTheme.titleStyle.copyWith(fontSize: 20, color: AppTheme.accentGold),
                            ),
                          ),
                          _counterButton(Icons.add, () {
                            if (_slotsAvailable < 10) {
                              setState(() => _slotsAvailable++);
                            }
                          }),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Price per parcel
                  CustomInput(
                    controller: _priceController,
                    labelText: 'PRICE PER PARCEL (₹)',
                    hintText: 'e.g. 150',
                    keyboardType: TextInputType.number,
                    prefixIcon: const Icon(Icons.currency_rupee, color: AppTheme.accentBlue),
                    onChanged: (val) {
                      final p = double.tryParse(val);
                      if (p != null) {
                        setState(() => _pricePerParcel = p);
                      } else {
                        setState(() => _pricePerParcel = 0.0);
                      }
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please set a price';
                      }
                      if (double.tryParse(value) == null || double.parse(value) <= 0) {
                        return 'Enter a valid price';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 32),

                  // Potential Earnings Highlight Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.accentGreen.withOpacity(0.3), width: 1.5),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'YOUR MAX EARNINGS',
                              style: AppTheme.labelStyle.copyWith(color: AppTheme.accentGreen),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Calculated for $_slotsAvailable slots booked',
                              style: AppTheme.captionStyle,
                            ),
                          ],
                        ),
                        Text(
                          '₹${_totalEarnings.toStringAsFixed(0)}',
                          style: AppTheme.titleStyle.copyWith(fontSize: 24, color: AppTheme.accentGreen),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  BlocBuilder<TripCubit, TripState>(
                    builder: (context, state) {
                      return CustomButton(
                        text: 'Post My Trip',
                        isLoading: state is TripLoading,
                        onPressed: _submitTrip,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _dropdownDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: AppTheme.inputBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppTheme.borderColor, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppTheme.accentGold, width: 1.5),
      ),
    );
  }

  Widget _modeButton(String mode, IconData icon, String label) {
    final isSelected = _travelMode == mode;
    return InkWell(
      onTap: () => setState(() => _travelMode = mode),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.accentGold : AppTheme.inputBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppTheme.accentGold : AppTheme.borderColor,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? AppTheme.primaryBg : AppTheme.accentBlue,
              size: 24,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: AppTheme.captionStyle.copyWith(
                fontWeight: FontWeight.bold,
                color: isSelected ? AppTheme.primaryBg : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _counterButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppTheme.inputBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.borderColor, width: 1.5),
        ),
        child: Icon(icon, color: AppTheme.accentGold, size: 20),
      ),
    );
  }
}
