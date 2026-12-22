import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/config/app_config.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/custom_button.dart';
import '../core/widgets/custom_input.dart';
import '../core/widgets/snackbar_utils.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    try {
      if (AppConfig.isFirebaseAvailable) {
        // Authenticate with Firebase
        final credential = await fb.FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );

        if (credential.user != null) {
          // Verify admin role in Firestore 'admin_users' collection
          final doc = await FirebaseFirestore.instance
              .collection('admin_users')
              .doc(credential.user!.uid)
              .get();

          if (doc.exists) {
            final isActive = doc.data()?['isActive'] ?? false;
            if (isActive == true) {
              if (!mounted) return;
              SnackBarUtils.showSuccess(context, 'Super Admin authenticated successfully!');
              Navigator.of(context).pushReplacementNamed('/dashboard');
            } else {
              // Account is inactive, sign out immediately
              await fb.FirebaseAuth.instance.signOut();
              if (!mounted) return;
              SnackBarUtils.showError(context, 'Access denied. Account is inactive.');
            }
          } else {
            // Not an admin, sign out immediately
            await fb.FirebaseAuth.instance.signOut();
            if (!mounted) return;
            SnackBarUtils.showError(context, 'Access denied. Account is not a registered administrator.');
          }
        } else {
          throw Exception("Null user credential.");
        }
      } else {
        // Mock authentication fallback
        await Future.delayed(const Duration(seconds: 1));
        if (email == 'admin@parcelmate.com' && password == 'adminpassword123') {
          if (!mounted) return;
          SnackBarUtils.showSuccess(context, 'Mock Admin authenticated successfully!');
          Navigator.of(context).pushReplacementNamed('/dashboard');
        } else {
          if (!mounted) return;
          SnackBarUtils.showError(context, 'Invalid credentials. Try: admin@parcelmate.com / adminpassword123');
        }
      }
    } catch (e) {
      if (!mounted) return;
      SnackBarUtils.showError(context, 'Authentication failed: ${e.toString().split(']').last.trim()}');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showForgotPasswordDialog() {
    final emailController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool isSending = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            final cardColor = isDark ? AppTheme.cardBg : AppTheme.lightCardBg;
            final onSurfaceColor = isDark ? Colors.white : AppTheme.lightOnSurface;

            return AlertDialog(
              backgroundColor: cardColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text(
                'Reset Password',
                style: TextStyle(
                  color: onSurfaceColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: 400,
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Enter your registered email address below, and we will send you instructions to reset your password.',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? AppTheme.mutedText : AppTheme.lightMutedText,
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'EMAIL ADDRESS',
                          hintText: 'Enter your admin email',
                          prefixIcon: Icon(Icons.email_outlined, color: AppTheme.accentBlue),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Email is required';
                          }
                          if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v.trim())) {
                            return 'Enter a valid email';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSending ? null : () => Navigator.of(context).pop(),
                  child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentGold,
                    foregroundColor: AppTheme.primaryBg,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: isSending
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          setDialogState(() => isSending = true);

                          final email = emailController.text.trim();
                          try {
                            if (AppConfig.isFirebaseAvailable && !AppConfig.forceMockMode) {
                              await fb.FirebaseAuth.instance.sendPasswordResetEmail(email: email);
                            } else {
                              // Mock Mode Simulation
                              await Future.delayed(const Duration(seconds: 1));
                            }
                            if (context.mounted) {
                              Navigator.of(context).pop();
                              SnackBarUtils.showSuccess(
                                context,
                                'Password reset email sent to $email successfully.',
                              );
                            }
                          } catch (e) {
                            setDialogState(() => isSending = false);
                            if (context.mounted) {
                              SnackBarUtils.showError(
                                context,
                                'Failed to send reset email: ${e.toString().split(']').last.trim()}',
                              );
                            }
                          }
                        },
                  child: isSending
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBg),
                          ),
                        )
                      : const Text('Send Reset Link', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Glass styling colors
    final glassColor = isDark 
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.white.withValues(alpha: 0.45);
    final borderClr = isDark 
        ? Colors.white.withValues(alpha: 0.12) 
        : Colors.white.withValues(alpha: 0.65);
    final labelClr = isDark ? AppTheme.accentBlue : AppTheme.lightLabelCaps;

    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient (Vibrant & Deep for Glass visibility)
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [const Color(0xFF0F172A), const Color(0xFF1E1E38), const Color(0xFF0D0D1E)]
                    : [const Color(0xFFEEF2F6), const Color(0xFFE2E8F0), const Color(0xFFCBD5E1)],
              ),
            ),
          ),
          
          // Decorative background circles (larger and colorful to make the blur look beautiful)
          Positioned(
            top: -80,
            left: -80,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.accentBlue.withValues(alpha: isDark ? 0.2 : 0.25),
              ),
            ),
          ),
          Positioned(
            bottom: -100,
            right: -100,
            child: Container(
              width: 420,
              height: 420,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.accentGold.withValues(alpha: isDark ? 0.15 : 0.2),
              ),
            ),
          ),

          // Main Login Content
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 440),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.1),
                      blurRadius: 40,
                      offset: const Offset(0, 16),
                    )
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 16.0, sigmaY: 16.0),
                    child: Container(
                      padding: const EdgeInsets.all(40),
                      decoration: BoxDecoration(
                        color: glassColor,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: borderClr, width: 1.5),
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header Brand
                            Center(
                              child: Column(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppTheme.accentGold.withValues(alpha: 0.12),
                                      border: Border.all(
                                        color: AppTheme.accentGold.withValues(alpha: 0.3),
                                        width: 2,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.admin_panel_settings,
                                      size: 40,
                                      color: AppTheme.accentGold,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'PARCEL MATE',
                                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 2.0,
                                          color: isDark ? Colors.white : AppTheme.lightOnSurface,
                                        ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'SUPER ADMIN PORTAL',
                                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                          letterSpacing: 1.5,
                                          color: labelClr,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 40),

                            // Email input
                            CustomInput(
                              controller: _emailController,
                              labelText: 'EMAIL ADDRESS',
                              hintText: 'Enter admin email',
                              keyboardType: TextInputType.emailAddress,
                              prefixIcon: const Icon(Icons.email_outlined, color: AppTheme.accentBlue),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter email address';
                                }
                                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                                  return 'Please enter a valid email address';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),

                            // Password input
                            CustomInput(
                              controller: _passwordController,
                              labelText: 'PASSWORD',
                              hintText: 'Enter account password',
                              obscureText: _obscurePassword,
                              prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.accentBlue),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: AppTheme.accentBlue,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter password';
                                }
                                if (value.length < 6) {
                                  return 'Password must be at least 6 characters';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: _showForgotPasswordDialog,
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(0, 0),
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: const Text(
                                  'Forgot Password?',
                                  style: TextStyle(
                                    color: AppTheme.accentGold,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Mock Database Toggle (only if Firebase is configured)
                            if (AppConfig.isFirebaseConfigured) ...[
                              Row(
                                children: [
                                  Checkbox(
                                    value: AppConfig.forceMockMode,
                                    activeColor: AppTheme.accentGold,
                                    checkColor: AppTheme.primaryBg,
                                    onChanged: (val) {
                                      setState(() {
                                        AppConfig.forceMockMode = val ?? false;
                                      });
                                    },
                                  ),
                                  Expanded(
                                    child: Text(
                                      'Use Mock Database for testing',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: isDark ? Colors.white70 : AppTheme.lightOnSurface,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                            ] else
                              const SizedBox(height: 16),

                            // Submit Button
                            CustomButton(
                              text: 'Sign In to Dashboard',
                              isLoading: _isLoading,
                              onPressed: _login,
                            ),
                            const SizedBox(height: 16),

                            // Info text
                            Center(
                              child: Text(
                                AppConfig.isFirebaseAvailable
                                    ? 'Connected to Firebase Production Auth'
                                    : 'Offline Mode: Use admin@parcelmate.com / adminpassword123',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontSize: 11,
                                      color: isDark ? AppTheme.mutedText : AppTheme.lightMutedText,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
