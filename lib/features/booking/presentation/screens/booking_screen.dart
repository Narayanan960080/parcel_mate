import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/widgets/custom_button.dart';
import 'package:parcel_mate/core/widgets/custom_input.dart';
import 'package:parcel_mate/core/services/storage_service.dart';
import 'package:parcel_mate/features/auth/presentation/blocs/auth_cubit.dart';
import 'package:parcel_mate/features/booking/domain/repositories/booking_repository.dart';
import 'package:parcel_mate/features/booking/presentation/blocs/booking_cubit.dart';
import 'package:parcel_mate/features/booking/presentation/screens/tracking_screen.dart';
import 'package:parcel_mate/features/trip/domain/entities/trip_entity.dart';
import 'package:parcel_mate/core/widgets/snackbar_utils.dart';

class BookingScreen extends StatelessWidget {
  final TripEntity trip;
  const BookingScreen({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<BookingCubit>(
      create: (context) => BookingCubit(context.read<BookingRepository>()),
      child: _BookingScreenContent(trip: trip),
    );
  }
}

class _BookingScreenContent extends StatefulWidget {
  final TripEntity trip;
  const _BookingScreenContent({required this.trip});

  @override
  State<_BookingScreenContent> createState() => _BookingScreenContentState();
}

class _BookingScreenContentState extends State<_BookingScreenContent> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _pickupController = TextEditingController();
  final _receiverNameController = TextEditingController();
  final _receiverPhoneController = TextEditingController();
  final _deliveryAddressController = TextEditingController();

  String _selectedWeight = 'Under 1kg'; // 'Under 1kg' | '1-2kg' | '2-5kg'
  String _selectedSize = 'Small bag'; // 'Small bag' | 'Medium box' | 'Envelope'
  bool _hasInsurance = false;
  File? _parcelImage;
  bool _isUploadingPhoto = false;
  String _photoUrl = '';
  bool _acceptedProhibitedItems = false;

  @override
  void dispose() {
    _descriptionController.dispose();
    _pickupController.dispose();
    _receiverNameController.dispose();
    _receiverPhoneController.dispose();
    _deliveryAddressController.dispose();
    super.dispose();
  }

  double get _deliveryCharge => widget.trip.pricePerParcel;
  double get _platformFee => _deliveryCharge * 0.12;
  double get _insuranceFee => _hasInsurance ? 20.0 : 0.0;
  double get _totalAmount => _deliveryCharge + _platformFee + _insuranceFee;

  Future<void> _pickParcelPhoto() async {
    final picker = ImagePicker();
    try {
      final picked = await picker.pickImage(source: ImageSource.camera, imageQuality: 70);
      if (picked != null) {
        setState(() {
          _parcelImage = File(picked.path);
          _isUploadingPhoto = true;
        });

        final storage = StorageService();
        final url = await storage.uploadParcelPhoto('temp_booking', _parcelImage!);
        
        setState(() {
          _photoUrl = url;
          _isUploadingPhoto = false;
        });
      }
    } catch (e) {
      setState(() => _isUploadingPhoto = false);
      SnackBarUtils.showError(context, 'Failed to snap photo: $e');
    }
  }

  void _confirmBooking() {
    if (!_acceptedProhibitedItems) {
      SnackBarUtils.showError(context, 'Please declare that the parcel does not contain prohibited items.');
      return;
    }
    if (_formKey.currentState!.validate()) {
      final auth = context.read<AuthCubit>().state;
      if (auth is AuthAuthenticated) {
        context.read<BookingCubit>().createBooking(
              senderId: auth.user.id,
              tripId: widget.trip.id,
              travellerId: widget.trip.travellerId,
              parcelDescription: _descriptionController.text.trim(),
              parcelWeight: _selectedWeight,
              parcelSize: _selectedSize,
              pickupPoint: _pickupController.text.trim(),
              receiverName: _receiverNameController.text.trim(),
              receiverPhone: _receiverPhoneController.text.trim(),
              deliveryAddress: _deliveryAddressController.text.trim(),
              price: _deliveryCharge,
              platformFee: _platformFee,
              totalAmount: _totalAmount,
              parcelPhoto: _photoUrl,
            );
      }
    }
  }

  void _showConfirmationSheet(String bookingId) {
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
                'Payment Escrow Initiated! 🎉',
                style: AppTheme.titleStyle.copyWith(color: AppTheme.accentGold),
              ),
              const SizedBox(height: 12),
              Text(
                'Your booking has been created successfully. The amount ₹${_totalAmount.toStringAsFixed(2)} is held securely.',
                style: AppTheme.bodyStyle,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Booking ID: ${bookingId.substring(0, 10).toUpperCase()}...',
                style: AppTheme.captionStyle.copyWith(color: AppTheme.accentBlue),
              ),
              const SizedBox(height: 28),
              CustomButton(
                text: 'Track Parcel Transit',
                onPressed: () {
                  Navigator.of(ctx).pop(); // Dismiss bottom sheet
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => TrackingScreen(bookingId: bookingId),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showProhibitedItemsBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardBg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (_, scrollController) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 50,
                      height: 5,
                      decoration: BoxDecoration(
                        color: AppTheme.borderColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded, color: AppTheme.errorRed, size: 28),
                      const SizedBox(width: 12),
                      Text(
                        'Prohibited Items',
                        style: AppTheme.titleStyle.copyWith(color: AppTheme.errorRed, fontSize: 22),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Please ensure your parcel does not contain any of the following prohibited goods. Carrying these items is illegal and strictly forbidden.',
                    style: AppTheme.captionStyle.copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      children: [
                        _prohibitedItemRow(
                          icon: Icons.no_drinks_outlined,
                          color: Colors.orange,
                          title: 'Tobacco, Alcohol & Drugs',
                          description: 'Tobacco, alcohol, narcotics, and illegal drugs.',
                        ),
                        _prohibitedItemRow(
                          icon: Icons.dangerous_outlined,
                          color: Colors.redAccent,
                          title: 'Firearms & Explosives',
                          description: 'Firearms, ammunition, explosives, and fire extinguishers.',
                        ),
                        _prohibitedItemRow(
                          icon: Icons.local_fire_department_outlined,
                          color: Colors.amber,
                          title: 'Flammable & Hazardous',
                          description: 'Flammable goods, hazardous chemicals, radioactive materials, and dry ice.',
                        ),
                        _prohibitedItemRow(
                          icon: Icons.monetization_on_outlined,
                          color: Colors.green,
                          title: 'Valuables & Cash',
                          description: 'Cash, coins, jewellery, precious metals/stones, and highly sensitive documents.',
                        ),
                        _prohibitedItemRow(
                          icon: Icons.pets_outlined,
                          color: Colors.lightBlue,
                          title: 'Live Animals & Organs',
                          description: 'Human organs, wildlife, pets, and live animals.',
                        ),
                        _prohibitedItemRow(
                          icon: Icons.casino_outlined,
                          color: Colors.purpleAccent,
                          title: 'Gambling & Adult Materials',
                          description: 'Gambling devices, lottery tickets, and adult materials.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.borderColor),
                    ),
                    child: Text(
                      'Note: This is not an exhaustive list. Parcel Mate reserves the right to refuse delivery of any item that is illegal, unsafe, hazardous, or violates applicable laws or policies.',
                      style: AppTheme.captionStyle.copyWith(fontSize: 12, fontStyle: FontStyle.italic),
                    ),
                  ),
                  const SizedBox(height: 16),
                  CustomButton(
                    text: 'I Understand',
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _prohibitedItemRow({
    required IconData icon,
    required Color color,
    required String title,
    required String description,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: color.withOpacity(0.12),
                child: Icon(icon, color: color, size: 24),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(1),
                  decoration: const BoxDecoration(
                    color: AppTheme.primaryBg,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.block,
                    color: AppTheme.errorRed,
                    size: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: AppTheme.captionStyle.copyWith(fontSize: 13, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<BookingCubit, BookingState>(
      listener: (context, state) {
        if (state is BookingSuccess) {
          _showConfirmationSheet(state.bookingId);
        } else if (state is BookingError) {
          SnackBarUtils.showError(context, state.message);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Book Carrying Slot'),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTravellerHeader(),
                  const SizedBox(height: 24),
                  
                  Text('PARCEL DETAILS', style: AppTheme.labelStyle),
                  const SizedBox(height: 12),
                  CustomInput(
                    controller: _descriptionController,
                    labelText: 'PARCEL DESCRIPTION',
                    hintText: 'e.g. Documents, Clothes, Homemade Sweets',
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return 'Enter description';
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  // Weight Selection Toggle
                  Text('PARCEL WEIGHT', style: AppTheme.labelStyle),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: _toggleButton('Under 1kg', _selectedWeight == 'Under 1kg', () => setState(() => _selectedWeight = 'Under 1kg'))),
                      const SizedBox(width: 8),
                      Expanded(child: _toggleButton('1-2kg', _selectedWeight == '1-2kg', () => setState(() => _selectedWeight = '1-2kg'))),
                      const SizedBox(width: 8),
                      Expanded(child: _toggleButton('2-5kg', _selectedWeight == '2-5kg', () => setState(() => _selectedWeight = '2-5kg'))),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Size Selection Toggle
                  Text('PARCEL SIZE', style: AppTheme.labelStyle),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: _toggleButton('Envelope', _selectedSize == 'Envelope', () => setState(() => _selectedSize = 'Envelope'))),
                      const SizedBox(width: 8),
                      Expanded(child: _toggleButton('Small bag', _selectedSize == 'Small bag', () => setState(() => _selectedSize = 'Small bag'))),
                      const SizedBox(width: 8),
                      Expanded(child: _toggleButton('Medium box', _selectedSize == 'Medium box', () => setState(() => _selectedSize = 'Medium box'))),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Camera Snap File Selector
                  Text('PARCEL PHOTO (OPTIONAL)', style: AppTheme.labelStyle),
                  const SizedBox(height: 10),
                  _buildPhotoSelector(),
                  const SizedBox(height: 24),

                  Text('TRANSIT COORDINATES', style: AppTheme.labelStyle),
                  const SizedBox(height: 12),
                  CustomInput(
                    controller: _pickupController,
                    labelText: 'PICKUP POINT',
                    hintText: 'e.g. Tenkasi New Bus Stand',
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return 'Enter pickup point';
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  CustomInput(
                    controller: _receiverNameController,
                    labelText: 'RECEIVER FULL NAME',
                    hintText: 'Enter receiver name',
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return 'Enter receiver name';
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  CustomInput(
                    controller: _receiverPhoneController,
                    labelText: 'RECEIVER PHONE NUMBER',
                    hintText: 'Enter 10-digit number',
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return 'Enter receiver phone';
                      if (val.length != 10 || int.tryParse(val) == null) return 'Enter 10 digit number';
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  CustomInput(
                    controller: _deliveryAddressController,
                    labelText: 'DELIVERY ADDRESS',
                    hintText: 'Enter recipient home address / drop point',
                    maxLines: 2,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return 'Enter delivery address';
                      return null;
                    },
                  ),
                  const SizedBox(height: 32),

                  _buildPaymentSummaryCard(),
                  const SizedBox(height: 20),

                  // Prohibited items disclaimer checkbox
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppTheme.cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _acceptedProhibitedItems ? AppTheme.accentGreen.withOpacity(0.3) : AppTheme.borderColor,
                        width: _acceptedProhibitedItems ? 1.5 : 1.0,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 24,
                          width: 24,
                          child: Checkbox(
                            value: _acceptedProhibitedItems,
                            activeColor: AppTheme.accentGold,
                            checkColor: AppTheme.primaryBg,
                            onChanged: (val) {
                              setState(() {
                                _acceptedProhibitedItems = val ?? false;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _acceptedProhibitedItems = !_acceptedProhibitedItems;
                                  });
                                },
                                child: Text(
                                  'I declare that the parcel does not contain any prohibited items.',
                                  style: AppTheme.bodyStyle.copyWith(fontSize: 13, color: Colors.white70),
                                ),
                              ),
                              const SizedBox(height: 6),
                              GestureDetector(
                                onTap: _showProhibitedItemsBottomSheet,
                                child: Text(
                                  'View prohibited items list',
                                  style: AppTheme.captionStyle.copyWith(
                                    color: AppTheme.accentBlue,
                                    fontSize: 12,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  BlocBuilder<BookingCubit, BookingState>(
                    builder: (context, state) {
                      return CustomButton(
                        text: 'Pay & Confirm Booking',
                        isLoading: state is BookingLoading,
                        onPressed: _confirmBooking,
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

  Widget _buildTravellerHeader() {
    return Container(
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
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppTheme.accentGold.withOpacity(0.2),
                child: Text(
                  widget.trip.travellerName.isNotEmpty ? widget.trip.travellerName[0].toUpperCase() : 'T',
                  style: AppTheme.bodyStyle.copyWith(color: AppTheme.accentGold, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.trip.travellerName,
                      style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.star, color: AppTheme.accentGold, size: 12),
                        const SizedBox(width: 4),
                        Text(
                          '${widget.trip.travellerRating.toStringAsFixed(1)} Rating',
                          style: AppTheme.captionStyle,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(color: AppTheme.borderColor, height: 20),
          Text(
            'Route: ${widget.trip.fromCity} ➔ ${widget.trip.toCity}',
            style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Departure: ${widget.trip.departurePoint}',
            style: AppTheme.captionStyle,
          ),
        ],
      ),
    );
  }

  Widget _toggleButton(String label, bool isSelected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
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
        child: Center(
          child: Text(
            label,
            style: AppTheme.captionStyle.copyWith(
              fontWeight: FontWeight.bold,
              color: isSelected ? AppTheme.primaryBg : Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoSelector() {
    return InkWell(
      onTap: _isUploadingPhoto ? null : _pickParcelPhoto,
      child: Container(
        height: 120,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppTheme.inputBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.borderColor, width: 1.5),
        ),
        child: _parcelImage != null
            ? Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(
                      _parcelImage!,
                      width: double.infinity,
                      height: 120,
                      fit: BoxFit.cover,
                    ),
                  ),
                  if (_isUploadingPhoto)
                    Positioned.fill(
                      child: Container(
                        color: Colors.black45,
                        child: const Center(
                          child: CircularProgressIndicator(color: AppTheme.accentGold),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: InkWell(
                      onTap: () => setState(() {
                        _parcelImage = null;
                        _photoUrl = '';
                      }),
                      child: const CircleAvatar(
                        radius: 12,
                        backgroundColor: AppTheme.errorRed,
                        child: Icon(Icons.close, size: 14, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.camera_alt_outlined, color: AppTheme.accentBlue, size: 36),
                  const SizedBox(height: 8),
                  Text('Snap Photo of Parcel', style: AppTheme.captionStyle),
                ],
              ),
      ),
    );
  }

  Widget _buildPaymentSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('BILLING SUMMARY', style: AppTheme.labelStyle),
          const Divider(color: AppTheme.borderColor, height: 24),
          _billingRow('Delivery Charge', '₹${_deliveryCharge.toStringAsFixed(2)}'),
          const SizedBox(height: 8),
          _billingRow('Platform Fee (12%)', '₹${_platformFee.toStringAsFixed(2)}'),
          const SizedBox(height: 8),
          
          // Insurance Toggle
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text('Parcel Insurance', style: AppTheme.bodyStyle.copyWith(color: Colors.white70)),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          backgroundColor: AppTheme.cardBg,
                          title: const Text('Parcel Insurance'),
                          content: const Text('Covers up to ₹5,000 for lost or damaged parcels during transit for just ₹20.'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: const Text('Got it', style: TextStyle(color: AppTheme.accentGold)),
                            )
                          ],
                        ),
                      );
                    },
                    child: const Icon(Icons.info_outline, size: 14, color: AppTheme.accentBlue),
                  ),
                ],
              ),
              Switch.adaptive(
                value: _hasInsurance,
                activeColor: AppTheme.accentGold,
                onChanged: (val) => setState(() => _hasInsurance = val),
              ),
            ],
          ),
          const Divider(color: AppTheme.borderColor, height: 24),
          _billingRow('Total Amount', '₹${_totalAmount.toStringAsFixed(2)}', isTotal: true),
          
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppTheme.borderColor),
            ),
            child: Row(
              children: [
                const Icon(Icons.shield_outlined, color: AppTheme.accentGold, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Payment held safely in Escrow until OTP delivery confirmation',
                    style: AppTheme.captionStyle.copyWith(color: AppTheme.accentBlue),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _billingRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal 
              ? AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold) 
              : AppTheme.bodyStyle.copyWith(color: Colors.white70),
        ),
        Text(
          value,
          style: isTotal
              ? AppTheme.titleStyle.copyWith(fontSize: 18, color: AppTheme.accentGreen)
              : AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
