import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/widgets/custom_button.dart';
import 'package:parcel_mate/core/widgets/custom_input.dart';
import 'package:parcel_mate/features/auth/presentation/blocs/auth_cubit.dart';
import 'package:parcel_mate/features/trip/domain/entities/trip_entity.dart';
import 'package:parcel_mate/features/trip/domain/repositories/trip_repository.dart';
import 'package:parcel_mate/features/trip/presentation/blocs/trip_cubit.dart';
import 'package:parcel_mate/core/widgets/snackbar_utils.dart';
import 'package:parcel_mate/core/services/cities_service.dart';

class PostTripScreen extends StatelessWidget {
  final bool isTab; // Whether it is displayed as a primary tab
  const PostTripScreen({super.key, this.isTab = false});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TripCubit>(
      create: (context) => TripCubit(context.read<TripRepository>()),
      child: _PostTripScreenContent(isTab: isTab),
    );
  }
}

class _PostTripScreenContent extends StatefulWidget {
  final bool isTab;
  const _PostTripScreenContent({required this.isTab});

  @override
  State<_PostTripScreenContent> createState() => _PostTripScreenContentState();
}

class _PostTripScreenContentState extends State<_PostTripScreenContent> {
  final _formKey = GlobalKey<FormState>();
  final _departurePointController = TextEditingController();
  final _priceController = TextEditingController();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();

  String? _fromCity;
  String? _toCity;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  String _travelMode = 'bus'; // 'bus' | 'train' | 'car'
  int _slotsAvailable = 2;
  double _pricePerParcel = 150.0;

  List<String> get _cities => CitiesService().cities;

  @override
  void initState() {
    super.initState();
    _priceController.text = _pricePerParcel.toStringAsFixed(0);
  }

  @override
  void dispose() {
    _departurePointController.dispose();
    _priceController.dispose();
    _dateController.dispose();
    _timeController.dispose();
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
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('dd MMM yyyy').format(picked);
      });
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
      setState(() {
        _selectedTime = picked;
        _timeController.text = picked.format(context);
      });
    }
  }

  void _submitTrip() {
    if (_formKey.currentState!.validate()) {
      if (_fromCity == null || _toCity == null) {
        SnackBarUtils.showError(context, 'Please select From and To cities');
        return;
      }
      if (_fromCity == _toCity) {
        SnackBarUtils.showError(
          context,
          'Source and Destination cities cannot be the same',
        );
        return;
      }
      if (_selectedDate == null) {
        SnackBarUtils.showError(context, 'Please pick a travel date');
        return;
      }
      if (_selectedTime == null) {
        SnackBarUtils.showError(context, 'Please select departure time');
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
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppTheme.cardBg
          : AppTheme.lightCardBg,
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
                style: AppTheme.bodyStyle.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Date: ${DateFormat('dd MMM yyyy').format(trip.travelDate)} | Time: ${trip.departureTime}',
                style: AppTheme.captionStyle,
              ),
              const SizedBox(height: 8),
              Text(
                'Estimated Max Earnings: ₹${_totalEarnings.toStringAsFixed(0)}',
                style: AppTheme.bodyStyle.copyWith(
                  color: AppTheme.accentGreen,
                  fontWeight: FontWeight.bold,
                ),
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

  void _showCityPicker({required bool isFrom}) {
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
        final currentSelection = isFrom ? _fromCity : _toCity;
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
                isFrom ? 'Select Origin City' : 'Select Destination City',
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
                          if (isFrom) {
                            _fromCity = city;
                          } else {
                            _toCity = city;
                          }
                        });
                        Navigator.pop(ctx);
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor   = isDark ?  Colors.white       : AppTheme.lightOnSurface;

    return BlocListener<TripCubit, TripState>(
      listener: (context, state) {
        if (state is TripPostSuccess) {
          // Clear inputs
          _departurePointController.clear();
          _dateController.clear();
          _timeController.clear();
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
          SnackBarUtils.showError(context, state.message);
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
                            Text(
                              'FROM',
                              style: Theme.of(context).textTheme.labelLarge!
                                  .copyWith(
                                    fontSize: 11,
                                    letterSpacing: 0.8,
                                    color:
                                    isDark
                                        ? AppTheme.accentBlue
                                        : AppTheme.lightLabelCaps,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            InkWell(
                              onTap: () => _showCityPicker(isFrom: true),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                  isDark
                                      ? AppTheme.inputBg
                                      : AppTheme.lightCardBg,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color:
                                    isDark
                                        ? AppTheme.borderColor
                                        : AppTheme.lightBorderColor,
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        _fromCity ?? 'Origin',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyLarge!
                                            .copyWith(
                                              color: _fromCity == null
                                                  ? (Theme.of(
                                                              context,
                                                            ).brightness ==
                                                            Brightness.dark
                                                        ? AppTheme.mutedText
                                                        : AppTheme
                                                              .lightHintText)
                                                  : textColor,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                      ),
                                    ),
                                     Icon(
                                      Icons.keyboard_arrow_down,
                                      color:textColor,
                                      size: 20,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                       Icon(
                        Icons.arrow_forward,
                        color: textColor,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'TO',
                              style: Theme.of(context).textTheme.labelLarge!
                                  .copyWith(
                                    fontSize: 11,
                                    letterSpacing: 0.8,
                                    color:
                                        Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? AppTheme.accentBlue
                                        : AppTheme.lightLabelCaps,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            InkWell(
                              onTap: () => _showCityPicker(isFrom: false),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? AppTheme.inputBg
                                      : AppTheme.lightCardBg,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color:
                                        Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? AppTheme.borderColor
                                        : AppTheme.lightBorderColor,
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        _toCity ?? 'Destination',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyLarge!
                                            .copyWith(
                                              color: _toCity == null
                                                  ? (Theme.of(
                                                              context,
                                                            ).brightness ==
                                                            Brightness.dark
                                                        ? AppTheme.mutedText
                                                        : AppTheme
                                                              .lightHintText)
                                                  : textColor,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                      ),
                                    ),
                                     Icon(
                                      Icons.keyboard_arrow_down,
                                      color: textColor,
                                      size: 20,
                                    ),
                                  ],
                                ),
                              ),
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
                          controller: _dateController,
                          labelText: 'TRAVEL DATE',
                          hintText: 'Pick Date',
                          readOnly: true,
                          prefixIcon: const Icon(
                            Icons.calendar_today,
                            color: AppTheme.accentBlue,
                          ),
                          onTap: _pickDate,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: CustomInput(
                          controller: _timeController,
                          labelText: 'DEPARTURE TIME',
                          hintText: 'Pick Time',
                          readOnly: true,
                          prefixIcon: const Icon(
                            Icons.access_time,
                            color: AppTheme.accentBlue,
                          ),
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
                    prefixIcon: const Icon(
                      Icons.pin_drop,
                      color: AppTheme.accentBlue,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter departure point location';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // Travel Mode toggle buttons
                  Text(
                    'TRAVEL MODE',
                    style: Theme.of(context).textTheme.labelLarge!.copyWith(
                      fontSize: 11,
                      letterSpacing: 0.8,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppTheme.accentBlue
                          : AppTheme.lightLabelCaps,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _modeButton('bus', Icons.directions_bus, 'Bus'),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _modeButton('train', Icons.train, 'Train'),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _modeButton('car', Icons.directions_car, 'Car'),
                      ),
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
                          Text(
                            'SLOTS AVAILABLE',
                            style: Theme.of(context).textTheme.labelLarge!
                                .copyWith(
                                  fontSize: 11,
                                  letterSpacing: 0.8,
                                  color:
                                      Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? AppTheme.accentBlue
                                      : AppTheme.lightLabelCaps,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Number of parcels you can carry',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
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
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                            ),
                            child: Text(
                              '$_slotsAvailable',
                              style: Theme.of(context).textTheme.titleLarge!
                                  .copyWith(
                                    fontSize: 20,
                                    color: textColor,
                                  ),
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
                    prefixIcon: const Icon(
                      Icons.currency_rupee,
                      color: AppTheme.accentBlue,
                    ),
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
                      if (double.tryParse(value) == null ||
                          double.parse(value) <= 0) {
                        return 'Enter a valid price';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 32),

                  // Potential Earnings Highlight Card
                  Builder(
                    builder: (context) {
                      final isDark =
                          Theme.of(context).brightness == Brightness.dark;
                      final cardBg = isDark
                          ? AppTheme.cardBg
                          : AppTheme.lightSuccessBg;
                      final bdrClr = isDark
                          ? AppTheme.accentGreen.withValues(alpha: 0.3)
                          : AppTheme.lightSuccessBorder;
                      final txtClr = isDark
                          ? AppTheme.accentGreen
                          : AppTheme.lightAccentGreen;
                      final lblClr = isDark
                          ? AppTheme.accentBlue
                          : AppTheme.lightLabelCaps;
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: bdrClr, width: 1.5),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'YOUR MAX EARNINGS',
                                  style: Theme.of(context).textTheme.labelLarge!
                                      .copyWith(
                                        fontSize: 11,
                                        letterSpacing: 0.8,
                                        color: txtClr,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Calculated for $_slotsAvailable slots booked',
                                  style: Theme.of(context).textTheme.bodySmall!
                                      .copyWith(color: lblClr),
                                ),
                              ],
                            ),
                            Text(
                              '₹${_totalEarnings.toStringAsFixed(0)}',
                              style: Theme.of(context).textTheme.titleLarge!
                                  .copyWith(fontSize: 24, color: txtClr),
                            ),
                          ],
                        ),
                      );
                    },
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

  InputDecoration _dropdownDecoration(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fillClr = isDark ? AppTheme.inputBg : AppTheme.lightCardBg;
    final bdrClr = isDark ? AppTheme.borderColor : AppTheme.lightBorderColor;
    return InputDecoration(
      filled: true,
      fillColor: fillClr,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: bdrClr, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppTheme.accentGold, width: 1.5),
      ),
    );
  }

  Widget _modeButton(String mode, IconData icon, String label) {
    final isSelected = _travelMode == mode;
    return Builder(
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final inactiveBg = isDark ? AppTheme.inputBg : AppTheme.lightCardBg;
        final inactiveBdr = isDark
            ? AppTheme.borderColor
            : AppTheme.lightBorderColor;
        final inactiveIcn = isDark
            ? AppTheme.accentBlue
            : AppTheme.lightLabelCaps;
        final inactiveTxt = isDark ? Colors.white : AppTheme.lightOnSurface;
        final selectedTxt = isDark
            ? AppTheme.primaryBg
            : AppTheme.lightOnSurface;
        return InkWell(
          onTap: () => setState(() => _travelMode = mode),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.accentGold : inactiveBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected ? AppTheme.accentGold : inactiveBdr,
                width: 1.5,
              ),
            ),
            child: Column(
              children: [
                Icon(
                  icon,
                  color: isSelected ? selectedTxt : inactiveIcn,
                  size: 24,
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isSelected ? selectedTxt : inactiveTxt,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _counterButton(IconData icon, VoidCallback onTap) {
    return Builder(
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final bg = isDark ? AppTheme.inputBg : AppTheme.lightCardBg;
        final bdr = isDark ? AppTheme.borderColor : AppTheme.lightBorderColor;
        final textColor   = isDark ? AppTheme.accentGold       : AppTheme.lightOnSurface;

        return InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: bdr, width: 1.5),
            ),
            child: Icon(icon, color: textColor, size: 20),
          ),
        );
      },
    );
  }
}
