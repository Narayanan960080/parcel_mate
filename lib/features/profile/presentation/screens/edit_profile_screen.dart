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
import 'package:parcel_mate/features/auth/domain/entities/user_entity.dart';

class EditProfileScreen extends StatefulWidget {
  final UserEntity user;

  const EditProfileScreen({
    super.key,
    required this.user,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _panController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  
  String? _selectedCity;
  File? _imageFile;
  bool _isUploadingPhoto = false;
  bool _isSaving = false;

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
    _nameController.text = widget.user.name;
    _emailController.text = widget.user.email;
    _pincodeController.text = widget.user.pincode;
    _panController.text = widget.user.panNumber;
    
    // Ensure selected city is part of the list, otherwise default to null
    if (_cities.contains(widget.user.city)) {
      _selectedCity = widget.user.city;
    } else if (widget.user.city.isNotEmpty) {
      _cities.add(widget.user.city);
      _selectedCity = widget.user.city;
    }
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
        await storage.uploadParcelPhoto(widget.user.id, _imageFile!);
        
        if (!mounted) return;
        setState(() {
          _isUploadingPhoto = false;
        });
        SnackBarUtils.showSuccess(context, 'Profile picture uploaded successfully!');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isUploadingPhoto = false);
      SnackBarUtils.showError(context, 'Failed to upload photo: $e');
    }
  }

  void _updateProfile() {
    if (_formKey.currentState!.validate()) {
      if (_selectedCity == null) {
        SnackBarUtils.showError(context, 'Please select your city');
        return;
      }
      
      setState(() {
        _isSaving = true;
      });

      context.read<AuthCubit>().saveProfile(
            userId: widget.user.id,
            name: _nameController.text.trim(),
            phone: widget.user.phone,
            city: _selectedCity!,
            role: widget.user.role,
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
        if (_isSaving) {
          if (state is AuthAuthenticated) {
            setState(() {
              _isSaving = false;
            });
            SnackBarUtils.showSuccess(context, 'Profile updated successfully!');
            Navigator.of(context).pop();
          } else if (state is AuthError) {
            setState(() {
              _isSaving = false;
            });
            SnackBarUtils.showError(context, state.message);
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Edit Profile'),
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Theme.of(context).appBarTheme.foregroundColor ?? (Theme.of(context).brightness == Brightness.dark ? Colors.white : AppTheme.lightOnSurface)),
            onPressed: () => Navigator.of(context).pop(),
          ),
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
                    'Update Your Details',
                    style: Theme.of(context).textTheme.titleLarge!.copyWith(fontSize: 22, color: AppTheme.accentGold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Modify your personal and registration details here.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 32),

                  // Avatar Picker
                  Center(
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 54,
                          backgroundColor: Theme.of(context).cardColor,
                          backgroundImage: _imageFile != null ? FileImage(_imageFile!) : null,
                          child: _imageFile == null
                              ? Icon(Icons.person, size: 54, color: Theme.of(context).brightness == Brightness.dark ? AppTheme.accentBlue : AppTheme.lightLabelCaps)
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
                  ),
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CITY / LOCATION',
                        style: Theme.of(context).textTheme.labelLarge!.copyWith(
                          fontSize: 11,
                          letterSpacing: 0.8,
                          color: Theme.of(context).brightness == Brightness.dark ? AppTheme.accentBlue : AppTheme.lightLabelCaps,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Builder(builder: (context) {
                        final isDark  = Theme.of(context).brightness == Brightness.dark;
                        final fillClr = isDark ? AppTheme.inputBg     : AppTheme.lightCardBg;
                        final bdrClr  = isDark ? AppTheme.borderColor : AppTheme.lightBorderColor;
                        final popupBg = isDark ? AppTheme.cardBg      : AppTheme.lightCardBg;
                        final hintClr = isDark ? AppTheme.mutedText   : AppTheme.lightHintText;
                        return DropdownButtonFormField<String>(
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
                              child: Text(city),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedCity = value;
                            });
                          },
                        );
                      }),
                    ],
                  ),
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
                  const SizedBox(height: 32),

                  BlocBuilder<AuthCubit, AuthState>(
                    builder: (context, state) {
                      return CustomButton(
                        text: 'Save Changes',
                        isLoading: _isSaving || state is AuthLoading,
                        onPressed: _updateProfile,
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
