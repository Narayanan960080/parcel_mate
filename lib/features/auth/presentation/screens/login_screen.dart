import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/widgets/custom_button.dart';
import 'package:parcel_mate/core/widgets/custom_input.dart';
import 'package:parcel_mate/features/auth/presentation/blocs/auth_cubit.dart';
import 'package:parcel_mate/features/auth/presentation/screens/otp_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login'),
      ),
      body: SafeArea(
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
              log(state.message);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppTheme.errorRed,
                ),
              );
            }
          },
          builder: (context, state) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        Text(
                          'Verification Code',
                          style: AppTheme.titleStyle.copyWith(fontSize: 26, color: AppTheme.accentGold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Enter your mobile number to receive a verification OTP code.',
                          style: AppTheme.captionStyle.copyWith(fontSize: 14),
                        ),
                        const SizedBox(height: 32),
                        CustomInput(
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
                              style: AppTheme.bodyStyle.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.accentBlue,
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
                        ),
                        _buildMarketingCard(),
                      ],
                    ),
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
    );
  }

  Widget _buildMarketingCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(vertical: 24),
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
              const Icon(Icons.rocket_launch, color: AppTheme.accentGold, size: 20),
              const SizedBox(width: 8),
              Text(
                'Why Parcel Mate?',
                style: AppTheme.titleStyle.copyWith(fontSize: 15, color: AppTheme.accentGold),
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('✓ ', style: TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold, fontSize: 13)),
        Expanded(
          child: Text(
            text,
            style: AppTheme.captionStyle.copyWith(fontSize: 13, color: Colors.white70),
          ),
        ),
      ],
    );
  }
}
