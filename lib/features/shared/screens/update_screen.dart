import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/widgets/custom_button.dart';
import 'package:parcel_mate/features/auth/presentation/blocs/auth_cubit.dart';
import 'package:parcel_mate/features/auth/presentation/screens/profile_setup_screen.dart';

class UpdateScreen extends StatefulWidget {
  final bool isForceUpdate;
  final String latestVersion;
  final String minimumVersion;

  const UpdateScreen({
    super.key,
    required this.isForceUpdate,
    required this.latestVersion,
    required this.minimumVersion,
  });

  @override
  State<UpdateScreen> createState() => _UpdateScreenState();
}

class _UpdateScreenState extends State<UpdateScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  String _currentVersion = '1.0.0';
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentVersion();
    
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      setState(() {
        _currentVersion = info.version;
      });
    } catch (_) {}
  }

  Future<void> _triggerUpdate() async {
    setState(() => _isUpdating = true);

    if (Platform.isAndroid) {
      try {
        final info = await InAppUpdate.checkForUpdate();
        if (info.updateAvailability == UpdateAvailability.updateAvailable) {
          if (widget.isForceUpdate) {
            await InAppUpdate.performImmediateUpdate();
          } else {
            await InAppUpdate.startFlexibleUpdate();
            await InAppUpdate.completeFlexibleUpdate();
          }
          setState(() => _isUpdating = false);
          return;
        }
      } catch (e) {
        debugPrint('Native in-app update failed or unavailable: $e. Falling back to Store URL.');
      }
    }

    // Fallback Store URL Redirection
    final Uri storeUri = Platform.isAndroid
        ? Uri.parse('market://details?id=com.google.android.youtube') // Fallback demo target or play store
        : Uri.parse('https://apps.apple.com');
        
    try {
      if (await canLaunchUrl(storeUri)) {
        await launchUrl(storeUri, mode: LaunchMode.externalApplication);
      } else {
        // Fallback to standard HTTP browser URL
        final fallbackWebUrl = Platform.isAndroid 
            ? Uri.parse('https://play.google.com/store')
            : Uri.parse('https://www.apple.com/app-store/');
        await launchUrl(fallbackWebUrl, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('Could not launch app store URL: $e');
    }

    setState(() => _isUpdating = false);
  }

  void _skipUpdateAndRedirect() {
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticated) {
      Navigator.of(context).pushReplacementNamed('/shell');
    } else if (authState is AuthUnauthenticated) {
      Navigator.of(context).pushReplacementNamed('/login');
    } else if (authState is AuthProfileSetupRequired) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => ProfileSetupScreen(
            userId: authState.userId,
            phone: authState.phone,
          ),
        ),
        (route) => false,
      );
    } else {
      // Fallback
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryBgColor = isDark ? AppTheme.primaryBg : AppTheme.lightPrimaryBg;
    final cardBgColor = isDark ? AppTheme.cardBg : AppTheme.lightCardBg;
    final borderColor = isDark ? AppTheme.borderColor : AppTheme.lightBorderColor;
    final titleColor = isDark ? AppTheme.accentGold : AppTheme.lightAccentGold;
    final textColor = isDark ? Colors.white : AppTheme.lightOnSurface;
    final mutedTextColor = isDark ? AppTheme.mutedText : AppTheme.lightMutedText;
    final successColor = isDark ? AppTheme.accentGreen : AppTheme.lightAccentGreen;

    return PopScope(
      canPop: !widget.isForceUpdate, // Disable Android back button if forced update
      child: Scaffold(
        backgroundColor: primaryBgColor,
        body: Container(
          decoration: BoxDecoration(
            gradient: isDark
                ? AppTheme.backgroundGradient
                : AppTheme.lightBackgroundGradient,
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(),

                    // Pulsing Rocket / Update Icon
                    ScaleTransition(
                      scale: _pulseAnimation,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: titleColor.withValues(alpha: 0.05),
                              boxShadow: [
                                BoxShadow(
                                  color: titleColor.withValues(alpha: 0.15),
                                  blurRadius: 40,
                                  spreadRadius: 10,
                                )
                              ],
                            ),
                          ),
                          Icon(
                            Icons.system_update_rounded,
                            size: 90,
                            color: titleColor,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Title
                    Text(
                      widget.isForceUpdate ? 'CRITICAL UPDATE REQUIRED' : 'NEW VERSION AVAILABLE',
                      style: AppTheme.labelStyle.copyWith(
                        color: widget.isForceUpdate ? AppTheme.errorRed : titleColor,
                        fontSize: 13,
                        letterSpacing: 1.8,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.isForceUpdate ? 'Please update to continue' : 'Upgrade to the latest version',
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),

                    // Version comparison row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildVersionBadge('Current', _currentVersion, isDark, cardBgColor, borderColor, mutedTextColor),
                        const SizedBox(width: 16),
                        Icon(Icons.arrow_forward_rounded, color: successColor, size: 24),
                        const SizedBox(width: 16),
                        _buildVersionBadge('Latest', widget.latestVersion, isDark, cardBgColor, borderColor, successColor),
                      ],
                    ),


                    const Spacer(),

                    // Actions
                    CustomButton(
                      text: _isUpdating ? 'Preparing Update...' : 'Update Now',
                      isLoading: _isUpdating,
                      onPressed: () => _triggerUpdate(),
                    ),

                    if (!widget.isForceUpdate) ...[
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: _skipUpdateAndRedirect,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                        ),
                        child: Text(
                          'Update Later',
                          style: GoogleFonts.poppins(
                            color: titleColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVersionBadge(String title, String version, bool isDark, Color cardBg, Color border, Color versionColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border, width: 0.5),
      ),
      child: Column(
        children: [
          Text(
            title.toUpperCase(),
            style: GoogleFonts.poppins(fontSize: 9, fontWeight: FontWeight.bold, color: isDark ? AppTheme.mutedText : AppTheme.lightMutedText),
          ),
          const SizedBox(height: 4),
          Text(
            'v$version',
            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: versionColor),
          ),
        ],
      ),
    );
  }


}
