import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/widgets/custom_button.dart';
import 'package:parcel_mate/core/widgets/custom_input.dart';
import 'package:parcel_mate/core/services/storage_service.dart';
import 'package:parcel_mate/features/auth/presentation/blocs/auth_cubit.dart';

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
  final _formKey = GlobalKey<FormState>();
  
  String? _selectedCity;
  late String _selectedRole;
  File? _imageFile;
  bool _isUploadingPhoto = false;
  String _photoUrl = '';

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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to upload photo: $e'), backgroundColor: AppTheme.errorRed),
      );
    }
  }

  void _saveProfile() {
    if (_formKey.currentState!.validate()) {
      if (_selectedCity == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select your city'), backgroundColor: AppTheme.errorRed),
        );
        return;
      }
      
      context.read<AuthCubit>().saveProfile(
            userId: widget.userId,
            name: _nameController.text.trim(),
            phone: widget.phone,
            city: _selectedCity!,
            role: _selectedRole,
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
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: AppTheme.errorRed),
          );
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
                    style: AppTheme.titleStyle.copyWith(fontSize: 24, color: AppTheme.accentGold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Fill in your details to create your peer-to-peer parcel profile.',
                    style: AppTheme.captionStyle,
                  ),
                  const SizedBox(height: 32),

                  // Avatar Picker
                  Center(
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 54,
                          backgroundColor: AppTheme.cardBg,
                          backgroundImage: _imageFile != null
                              ? FileImage(_imageFile!)
                              : null,
                          child: _imageFile == null
                              ? const Icon(Icons.person, size: 54, color: AppTheme.accentBlue)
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
                      Text('CITY / LOCATION', style: AppTheme.labelStyle),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _selectedCity,
                        hint: Text(
                          'Select your city',
                          style: AppTheme.captionStyle.copyWith(color: AppTheme.mutedText.withOpacity(0.6)),
                        ),
                        style: AppTheme.bodyStyle,
                        dropdownColor: AppTheme.cardBg,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: AppTheme.inputBg,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: AppTheme.borderColor, width: 1.5),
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
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  const SizedBox(height: 24),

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

