import 'dart:developer';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/widgets/custom_button.dart';
import 'package:parcel_mate/core/widgets/custom_input.dart';
import 'package:parcel_mate/core/widgets/glass_container.dart';
import 'package:parcel_mate/features/auth/presentation/blocs/auth_cubit.dart';
import 'package:parcel_mate/features/auth/presentation/screens/otp_screen.dart';
import 'package:parcel_mate/core/widgets/snackbar_utils.dart';
import 'package:smart_auth/smart_auth.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _smartAuth = SmartAuth.instance;

  @override
  void initState() {
    super.initState();
    if (Platform.isAndroid) {
      _requestPhoneNumberHint();
    }
  }

  Future<void> _requestPhoneNumberHint() async {
    try {
      final res = await _smartAuth.requestPhoneNumberHint();
      if (res.hasData && res.data != null) {
        String phone = res.data!;
        // Extract 10-digit mobile number by removing country code
        if (phone.startsWith('+91')) {
          phone = phone.substring(3);
        } else if (phone.startsWith('91') && phone.length == 12) {
          phone = phone.substring(2);
        }
        phone = phone.replaceAll(RegExp(r'\D'), ''); // Only digits
        if (phone.length > 10) {
          phone = phone.substring(phone.length - 10);
        }
        if (phone.length == 10) {
          setState(() {
            _phoneController.text = phone;
          });
          _submitPhone();
        }
      }
    } catch (e) {
      log('Error requesting phone number hint: $e');
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _submitPhone() {
    if (_formKey.currentState!.validate()) {
      final phone = '+91${_phoneController.text.trim()}';
      context.read<AuthCubit>().sendOtp(phone);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Login'),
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
              top: 100,
              right: -50,
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.accentGold.withValues(alpha: isDark ? 0.08 : 0.15),
                ),
              ),
            ),
            Positioned(
              bottom: 100,
              left: -50,
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.accentGreen.withValues(alpha: isDark ? 0.05 : 0.1),
                ),
              ),
            ),
            SafeArea(
              child: BlocConsumer<AuthCubit, AuthState>(
                listener: (context, state) {
                  if (state is AuthOtpSent) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => OtpScreen(
                          phone: '+91${_phoneController.text.trim()}',
                        ),
                      ),
                    );
                  } else if (state is AuthError) {
                    SnackBarUtils.showError(context, state.message);
                  }
                },
                builder: (context, state) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 20),
                                  GlassContainer(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Verification Code',
                                          style: Theme.of(context).textTheme.titleLarge!.copyWith(
                                                fontSize: 24,
                                                fontWeight: FontWeight.bold,
                                                color: AppTheme.accentGold,
                                              ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Enter your mobile number to receive a verification OTP code.',
                                          style: Theme.of(context).textTheme.bodySmall!.copyWith(fontSize: 13),
                                        ),
                                        const SizedBox(height: 24),
                                        Builder(builder: (context) {
                                          final isDark = Theme.of(context).brightness == Brightness.dark;
                                          return CustomInput(
                                            controller: _phoneController,
                                            labelText: 'MOBILE NUMBER',
                                            hintText: 'Enter 10-digit number',
                                            keyboardType: TextInputType.phone,
                                            autofocus: true,
                                            inputFormatters: [
                                              FilteringTextInputFormatter.digitsOnly,
                                              LengthLimitingTextInputFormatter(10),
                                            ],
                                            onChanged: (value) {
                                              if (value.length == 10) {
                                                _submitPhone();
                                              }
                                            },
                                            prefixIcon: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                                              child: Text(
                                                '+91 ',
                                                style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                                                      fontWeight: FontWeight.bold,
                                                      color: isDark ? AppTheme.accentBlue : AppTheme.lightLabelCaps,
                                                    ),
                                              ),
                                            ),
                                            validator: (value) {
                                              if (value == null || value.isEmpty) {
                                                return 'Please enter mobile number';
                                              }
                                              if (value.length != 10 || int.tryParse(value) == null) {
                                                return 'Please enter a valid 10-digit number';
                                              }
                                              return null;
                                            },
                                          );
                                        }),
                                      ],
                                    ),
                                  ),
                                  _buildMarketingCard(),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          CustomButton(
                            text: 'Send OTP',
                            isLoading: state is AuthLoading,
                            onPressed: _submitPhone,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMarketingCard() {
    final textTheme = Theme.of(context).textTheme;

    return GlassContainer(
      margin: const EdgeInsets.symmetric(vertical: 20),
      padding: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.rocket_launch, color: AppTheme.accentGold, size: 20),
              const SizedBox(width: 8),
              Text(
                'Why Parcel Mate?',
                style: textTheme.titleLarge!.copyWith(fontSize: 15, color: AppTheme.accentGold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _marketingBullet('Send parcels up to 5x cheaper than standard couriers.'),
          const SizedBox(height: 6),
          _marketingBullet('Earn extra income on your trips by carrying packages.'),
          const SizedBox(height: 6),
          _marketingBullet('Secure escrow payments with delivery OTP verification.'),
        ],
      ),
    );
  }

  Widget _marketingBullet(String text) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white70 : AppTheme.lightOnSurface;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('✓ ', style: TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold, fontSize: 13)),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(fontSize: 13, color: textColor),
          ),
        ),
      ],
    );
  }
}
