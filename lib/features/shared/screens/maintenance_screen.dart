import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/services/version_check_service.dart';
import 'package:parcel_mate/core/widgets/custom_button.dart';

class MaintenanceScreen extends StatefulWidget {
  final VersionCheckService versionCheckService;

  const MaintenanceScreen({
    super.key,
    required this.versionCheckService,
  });

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  Future<void> _checkMaintenanceStatus() async {
    setState(() => _isChecking = true);
    
    // Simulate network delay for a more premium, high-fidelity experience
    await Future.delayed(const Duration(seconds: 1));

    await widget.versionCheckService.initialize();
    final status = await widget.versionCheckService.checkVersionStatus();

    setState(() => _isChecking = false);

    if (status != VersionStatus.maintenance) {
      if (mounted) {
        // Maintenance is over, redirect to splash / main shell
        Navigator.of(context).pushReplacementNamed('/');
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'System is still undergoing upgrades. Please check back shortly!',
              style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w500),
            ),
            backgroundColor: AppTheme.errorRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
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

    return PopScope(
      canPop: false, // User cannot navigate back out of maintenance page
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
                    
                    // Rotating Animated Cog/Server Gear Graphic
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        // Outer glowing aura
                        Container(
                          width: 160,
                          height: 160,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: titleColor.withValues(alpha: 0.05),
                            boxShadow: [
                              BoxShadow(
                                color: titleColor.withValues(alpha: 0.1),
                                blurRadius: 40,
                                spreadRadius: 10,
                              )
                            ],
                          ),
                        ),
                        
                        // Animated rotating gear
                        RotationTransition(
                          turns: _rotationController,
                          child: Icon(
                            Icons.settings_suggest_rounded,
                            size: 110,
                            color: titleColor,
                          ),
                        ),
                        
                        // Inner pulsing lock icon
                        Positioned(
                          child: CircleAvatar(
                            radius: 24,
                            backgroundColor: cardBgColor,
                            child: Icon(
                              Icons.construction_rounded,
                              size: 24,
                              color: titleColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 48),

                    // Headings
                    Text(
                      'SYSTEM UPGRADES',
                      style: AppTheme.labelStyle.copyWith(
                        color: titleColor,
                        fontSize: 14,
                        letterSpacing: 2.0,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Scheduled Maintenance',
                      style: GoogleFonts.poppins(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    
                    // Container wrapping body text
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: cardBgColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: borderColor, width: 0.5),
                      ),
                      child: Column(
                        children: [
                          Text(
                            "We are currently polishing things up and performing scheduled system maintenance to bring you a faster and more secure experience.",
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: textColor,
                              height: 1.5,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            "Our services will resume shortly. Thank you for your patience and support!",
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: mutedTextColor,
                              height: 1.5,
                              fontStyle: FontStyle.italic,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    
                    const Spacer(),

                    // Action buttons
                    CustomButton(
                      text: _isChecking ? 'Checking System Status...' : 'Refresh Status',
                      isLoading: _isChecking,
                      onPressed: () => _checkMaintenanceStatus(),
                    ),
                    
                    const SizedBox(height: 16),
                    Text(
                      'Parcel Mate Operations Desk',
                      style: AppTheme.captionStyle.copyWith(color: mutedTextColor),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
