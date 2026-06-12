import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/widgets/custom_button.dart';
import 'package:parcel_mate/features/auth/presentation/blocs/auth_cubit.dart';
import 'package:parcel_mate/features/auth/presentation/screens/profile_setup_screen.dart';

class OtpScreen extends StatefulWidget {
  final String phone;

  const OtpScreen({super.key, required this.phone});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<TextEditingController> _controllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  bool _isError = false;

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  String get _otpCode {
    return _controllers.map((c) => c.text).join();
  }

  void _verifyOtp() {
    final code = _otpCode;
    if (code.length == 6) {
      setState(() => _isError = false);
      context.read<AuthCubit>().verifyOtp(widget.phone, code);
    } else {
      setState(() => _isError = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter the complete 6-digit OTP code."),
          backgroundColor: AppTheme.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthProfileSetupRequired) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (context) => ProfileSetupScreen(
                userId: state.userId,
                phone: state.phone,
              ),
            ),
            (route) => false,
          );
        } else if (state is AuthAuthenticated) {
          Navigator.of(context).pushNamedAndRemoveUntil('/shell', (route) => false);
        } else if (state is AuthError) {
          setState(() => _isError = true);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: AppTheme.errorRed),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('OTP Verification'),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    Text(
                      'Enter Code',
                      style: AppTheme.titleStyle.copyWith(fontSize: 26, color: AppTheme.accentGold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'We have sent a verification code to ${widget.phone}. (If running in mock mode, use static bypass code 123456).',
                      style: AppTheme.captionStyle.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: 40),
                    // 6 OTP Input Boxes
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(6, (index) {
                        return SizedBox(
                          width: 48,
                          height: 56,
                          child: TextField(
                            controller: _controllers[index],
                            focusNode: _focusNodes[index],
                            autofocus: index == 0,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            maxLength: 1,
                            style: AppTheme.titleStyle.copyWith(fontSize: 22, color: AppTheme.accentGold),
                            cursorColor: AppTheme.accentGold,
                            decoration: InputDecoration(
                              counterText: '',
                              filled: true,
                              fillColor: AppTheme.inputBg,
                              contentPadding: EdgeInsets.zero,
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(
                                  color: _isError ? AppTheme.errorRed : AppTheme.borderColor,
                                  width: 1.5,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: AppTheme.accentGold,
                                  width: 2,
                                ),
                              ),
                            ),
                            onChanged: (value) {
                              if (value.isNotEmpty) {
                                if (index < 5) {
                                  _focusNodes[index + 1].requestFocus();
                                } else {
                                  _focusNodes[index].unfocus();
                                  _verifyOtp();
                                }
                              } else {
                                if (index > 0) {
                                  _focusNodes[index - 1].requestFocus();
                                }
                              }
                            },
                          ),
                        );
                      }),
                    ),
                    _buildEscrowSafetyCard(),
                  ],
                ),
                BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, state) {
                    return CustomButton(
                      text: 'Verify & Proceed',
                      isLoading: state is AuthLoading,
                      onPressed: _verifyOtp,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEscrowSafetyCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(top: 32),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.shield_outlined, color: AppTheme.accentGold, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '100% Safe Escrow Payments',
                  style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold, color: AppTheme.accentGold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Parcel Mate holds payments securely. Funds are only released to travellers after delivery confirmation with a secure OTP.',
                  style: AppTheme.captionStyle.copyWith(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
