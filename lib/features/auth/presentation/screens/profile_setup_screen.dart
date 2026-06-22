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
import 'package:parcel_mate/core/widgets/snackbar_utils.dart';

class ProfileSetupScreen extends StatefulWidget {
  final String userId;
  final String phone;

  const ProfileSetupScreen({
    super.key,
    required this.userId,
    required this.phone,
  });

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _panController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  
  String? _selectedCity;
  late String _selectedRole;
  File? _imageFile;
  bool _isUploadingPhoto = false;
  String _photoUrl = '';
  bool _acceptedTerms = false;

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
    _selectedRole = 'both';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _pincodeController.dispose();
    _panController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    try {
      final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
          _isUploadingPhoto = true;
        });

        // Upload to Storage (simulated or real)
        final storage = StorageService();
        final url = await storage.uploadParcelPhoto(widget.userId, _imageFile!);
        
        setState(() {
          _photoUrl = url;
          _isUploadingPhoto = false;
        });
      }
    } catch (e) {
      setState(() => _isUploadingPhoto = false);
      SnackBarUtils.showError(context, 'Failed to upload photo: $e');
    }
  }

  void _saveProfile() {
    if (!_acceptedTerms) {
      SnackBarUtils.showError(context, 'Please accept the Terms & Conditions to proceed');
      return;
    }

    if (_formKey.currentState!.validate()) {
      if (_selectedCity == null) {
        SnackBarUtils.showError(context, 'Please select your city');
        return;
      }
      
      context.read<AuthCubit>().saveProfile(
            userId: widget.userId,
            name: _nameController.text.trim(),
            phone: widget.phone,
            city: _selectedCity!,
            role: _selectedRole,
            email: _emailController.text.trim(),
            pincode: _pincodeController.text.trim(),
            panNumber: _panController.text.trim().toUpperCase(),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          Navigator.of(context).pushNamedAndRemoveUntil('/shell', (route) => false);
        } else if (state is AuthError) {
          SnackBarUtils.showError(context, state.message);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Setup Profile'),
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Almost There!',
                    style: Theme.of(context).textTheme.titleLarge!.copyWith(fontSize: 24, color: AppTheme.accentGold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Fill in your details to create your peer-to-peer parcel profile.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 32),

                  // Avatar Picker
                  Builder(builder: (context) {
                    final isDark = Theme.of(context).brightness == Brightness.dark;
                    final avatarBg = isDark ? AppTheme.cardBg : AppTheme.lightCardBg;
                    final iconColor = isDark ? AppTheme.accentBlue : AppTheme.lightLabelCaps;
                    return Center(
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 54,
                            backgroundColor: avatarBg,
                            backgroundImage: _imageFile != null
                                ? FileImage(_imageFile!)
                                : null,
                            child: _imageFile == null
                                ? Icon(Icons.person, size: 54, color: iconColor)
                                : null,
                          ),
                          if (_isUploadingPhoto)
                            const Positioned.fill(
                              child: CircleAvatar(
                                radius: 54,
                                backgroundColor: Colors.black45,
                                child: CircularProgressIndicator(color: AppTheme.accentGold),
                              ),
                            ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: InkWell(
                              onTap: _isUploadingPhoto ? null : _pickImage,
                              child: const CircleAvatar(
                                radius: 18,
                                backgroundColor: AppTheme.accentGold,
                                child: Icon(Icons.camera_alt, size: 18, color: AppTheme.primaryBg),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 32),

                  CustomInput(
                    controller: _nameController,
                    labelText: 'FULL NAME',
                    hintText: 'Enter your full name',
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // City Dropdown
                  Builder(builder: (context) {
                    final isDark  = Theme.of(context).brightness == Brightness.dark;
                    final labelClr = isDark ? AppTheme.accentBlue   : AppTheme.lightLabelCaps;
                    final fillClr  = isDark ? AppTheme.inputBg      : AppTheme.lightCardBg;
                    final bdrClr   = isDark ? AppTheme.borderColor  : AppTheme.lightBorderColor;
                    final popupBg  = isDark ? AppTheme.cardBg       : AppTheme.lightCardBg;
                    final hintClr  = isDark ? AppTheme.mutedText    : AppTheme.lightHintText;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CITY / LOCATION',
                          style: Theme.of(context).textTheme.labelLarge!.copyWith(
                            fontSize: 11,
                            letterSpacing: 0.8,
                            color: labelClr,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: _selectedCity,
                          hint: Text(
                            'Select your city',
                            style: Theme.of(context).textTheme.bodySmall!.copyWith(color: hintClr),
                          ),
                          style: Theme.of(context).textTheme.bodyLarge,
                          dropdownColor: popupBg,
                          selectedItemBuilder: (ctx) => _cities.map((city) =>
                            Text(city, style: Theme.of(context).textTheme.bodyLarge!.copyWith(color: AppTheme.accentGold))
                          ).toList(),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: fillClr,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: bdrClr, width: 1.5),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(color: AppTheme.accentGold, width: 1.5),
                            ),
                          ),
                          items: _cities.map((city) {
                            return DropdownMenuItem<String>(
                              value: city,
                              child: Text(
                                city,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedCity = value;
                            });
                          },
                        ),
                      ],
                    );
                  }),
                  const SizedBox(height: 24),

                  CustomInput(
                    controller: _emailController,
                    labelText: 'EMAIL ADDRESS',
                    hintText: 'Enter your email address',
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your email';
                      }
                      final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                      if (!regex.hasMatch(value)) {
                        return 'Enter a valid email address';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  CustomInput(
                    controller: _pincodeController,
                    labelText: 'PINCODE / POSTAL CODE',
                    hintText: 'Enter 6-digit code',
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your pincode';
                      }
                      if (value.length != 6) {
                        return 'Pincode must be exactly 6 digits';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  CustomInput(
                    controller: _panController,
                    labelText: 'PAN NUMBER (OPTIONAL)',
                    hintText: 'Enter 10-digit PAN (e.g. ABCDE1234F)',
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(10),
                      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
                      TextInputFormatter.withFunction((oldValue, newValue) {
                        return TextEditingValue(
                          text: newValue.text.toUpperCase(),
                          selection: newValue.selection,
                        );
                      }),
                    ],
                    validator: (value) {
                      if (value != null && value.trim().isNotEmpty) {
                        final regex = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$');
                        if (!regex.hasMatch(value.toUpperCase())) {
                          return 'Enter a valid 10-digit PAN card number';
                        }
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  Builder(builder: (context) {
                    final isDark = Theme.of(context).brightness == Brightness.dark;
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 24,
                          width: 24,
                          child: Checkbox(
                            value: _acceptedTerms,
                            activeColor: AppTheme.accentGold,
                            checkColor: isDark ? AppTheme.primaryBg : Colors.white,
                            onChanged: (val) {
                              setState(() {
                                _acceptedTerms = val ?? false;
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
                                    _acceptedTerms = !_acceptedTerms;
                                  });
                                },
                                child: Text(
                                  'I accept and agree to the Terms & Conditions and Peer-to-Peer Escrow Settlement guidelines of Parcel Mate.',
                                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                                    fontSize: 13,
                                    color: isDark ? Colors.white70 : AppTheme.lightOnSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }),
                  const SizedBox(height: 32),

                  BlocBuilder<AuthCubit, AuthState>(
                    builder: (context, state) {
                      return CustomButton(
                        text: 'Save & Get Started',
                        isLoading: state is AuthLoading,
                        onPressed: _saveProfile,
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
}

