import 'dart:async' show Timer;
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/widgets/custom_button.dart';
import 'package:parcel_mate/features/auth/presentation/blocs/auth_cubit.dart';
import 'package:parcel_mate/features/auth/presentation/screens/profile_setup_screen.dart';
import 'package:parcel_mate/core/widgets/snackbar_utils.dart';
import 'package:smart_auth/smart_auth.dart';
import 'package:parcel_mate/core/services/deep_link_service.dart';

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

  final _smartAuth = SmartAuth.instance;
  Timer? _resendTimer;
  int _resendCountdown = 30;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
    if (Platform.isAndroid) {
      _startOtpListener();
    }
  }

  Future<void> _startOtpListener() async {
    try {
      final res = await _smartAuth.getSmsWithUserConsentApi();
      if (res.hasData && res.requireData.code != null) {
        final code = res.requireData.code!;
        _fillOtp(code);
      }
    } catch (e) {
      debugPrint('Error listening for SMS: $e');
    }
  }

  void _fillOtp(String code) {
    if (code.length == 6) {
      setState(() {
        for (int i = 0; i < 6; i++) {
          _controllers[i].text = code[i];
        }
        _isError = false;
      });
      _verifyOtp();
    }
  }

  void _startResendTimer() {
    setState(() {
      _resendCountdown = 30;
      _canResend = false;
    });
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_resendCountdown > 0) {
          _resendCountdown--;
        } else {
          _canResend = true;
          _resendTimer?.cancel();
        }
      });
    });
  }

  void _resendOtp() {
    context.read<AuthCubit>().sendOtp(widget.phone);
    _startResendTimer();
    if (Platform.isAndroid) {
      _startOtpListener();
    }
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    if (Platform.isAndroid) {
      _smartAuth.removeUserConsentApiListener();
    }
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
      SnackBarUtils.showError(context, "Please enter the complete 6-digit OTP code.");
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
          final pending = DeepLinkService.pendingRoute;
          if (pending != null) {
            DeepLinkService.clearPendingRoute();
            Navigator.of(context).pushNamedAndRemoveUntil(pending, (route) => false);
          } else {
            Navigator.of(context).pushNamedAndRemoveUntil('/shell', (route) => false);
          }
        } else if (state is AuthError) {
          setState(() => _isError = true);
          SnackBarUtils.showError(context, state.message);
        }
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          appBar: AppBar(
            title: const Text('OTP Verification'),
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 20),
                          Text(
                            'Enter Code',
                            style: Theme.of(context).textTheme.titleLarge!.copyWith(fontSize: 26, color: AppTheme.accentGold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'We have sent a verification code to ${widget.phone}. (If running in mock mode, use static bypass code 123456).',
                            style: Theme.of(context).textTheme.bodySmall!.copyWith(fontSize: 14),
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
                                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                                    fontSize: 22,
                                    color: AppTheme.accentGold,
                                  ),
                                  cursorColor: AppTheme.accentGold,
                                  decoration: InputDecoration(
                                    counterText: '',
                                    filled: true,
                                    fillColor: Theme.of(context).brightness == Brightness.dark ? AppTheme.inputBg : AppTheme.lightCardBg,
                                    contentPadding: EdgeInsets.zero,
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(
                                        color: _isError
                                            ? AppTheme.errorRed
                                            : (Theme.of(context).brightness == Brightness.dark ? AppTheme.borderColor : AppTheme.lightBorderColor),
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
                          const SizedBox(height: 24),
                          Center(
                            child: _canResend
                                ? TextButton(
                                    onPressed: _resendOtp,
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppTheme.accentGold,
                                      textStyle: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    child: const Text('Resend OTP'),
                                  )
                                : Text(
                                    'Resend OTP in $_resendCountdown seconds',
                                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                                          fontSize: 14,
                                          color: Theme.of(context).brightness == Brightness.dark
                                              ? Colors.white70
                                              : AppTheme.lightMutedText,
                                        ),
                                  ),
                          ),
                          _buildEscrowSafetyCard(),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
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
      ),
    );
  }

  Widget _buildEscrowSafetyCard() {
    return Builder(builder: (context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final cardBg = isDark ? AppTheme.cardBg      : AppTheme.lightCardBg;
      final border = isDark ? AppTheme.borderColor : AppTheme.lightBorderColor;
      final bodyTxt= isDark ? Colors.white70       : AppTheme.lightMutedText;
      return Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(top: 32),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border, width: 0.5),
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
                    style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.accentGold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Parcel Mate holds payments securely. Funds are only released to travellers after delivery confirmation with a secure OTP.',
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(fontSize: 12, color: bodyTxt),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}
