import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/widgets/stat_badge.dart';
import 'package:parcel_mate/features/auth/presentation/blocs/auth_cubit.dart';
import 'package:parcel_mate/core/widgets/snackbar_utils.dart';
import 'package:parcel_mate/features/profile/presentation/screens/payments_hub_screen.dart';
import 'package:parcel_mate/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:parcel_mate/features/profile/presentation/screens/settings_screen.dart';
import 'package:parcel_mate/features/profile/presentation/screens/legal_screen.dart';
import 'package:parcel_mate/features/profile/presentation/screens/support_faq_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Theme-adaptive colors
    final cardColor    = isDark ? AppTheme.cardBg       : AppTheme.lightCardBg;
    final borderColor  = isDark ? AppTheme.borderColor  : AppTheme.lightBorderColor;
    final iconColor    = isDark ? AppTheme.accentBlue   : AppTheme.lightAccentBlue;
    final mutedColor   = isDark ? AppTheme.mutedText    : AppTheme.lightMutedText;
    final onSurface    = isDark ? Colors.white          : AppTheme.lightOnSurface;
    final labelColor   = isDark ? AppTheme.accentBlue   : AppTheme.lightAccentBlue;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, state) {
            if (state is AuthAuthenticated) {
              final user = state.user;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    // ──── Avatar & Basic Info with Verification Badge ────
                    Center(
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 46,
                            backgroundColor: AppTheme.accentGold.withValues(alpha: 0.15),
                            child: Text(
                              user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                              style: Theme.of(context).textTheme.displayLarge!.copyWith(fontSize: 36),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                user.name,
                                style: Theme.of(context).textTheme.titleLarge!.copyWith(fontSize: 22),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                user.isVerified ? Icons.verified : Icons.error_outline,
                                color: user.isVerified ? AppTheme.accentGreen : AppTheme.errorRed,
                                size: 20,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '+91 ${user.phone}',
                            style: Theme.of(context).textTheme.bodySmall!.copyWith(fontSize: 14),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.location_on, size: 14, color: iconColor),
                              const SizedBox(width: 4),
                              Text(
                                user.city,
                                style: Theme.of(context).textTheme.bodySmall!.copyWith(color: iconColor),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Verification badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: user.isVerified
                                  ? AppTheme.accentGreen.withValues(alpha: 0.12)
                                  : AppTheme.errorRed.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: user.isVerified
                                    ? AppTheme.accentGreen.withValues(alpha: 0.3)
                                    : AppTheme.errorRed.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  user.isVerified ? Icons.check_circle_outline : Icons.warning_amber_rounded,
                                  color: user.isVerified ? AppTheme.accentGreen : AppTheme.errorRed,
                                  size: 14,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  user.isVerified ? 'VERIFIED PROFILE' : 'UNVERIFIED PROFILE',
                                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                                    color: user.isVerified ? AppTheme.accentGreen : AppTheme.errorRed,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // const SizedBox(height: 16),

                          // // User Metadata Card
                          // _buildUserMetadataCard(
                          //   context,
                          //   user.email,
                          //   user.pincode,
                          //   user.panNumber,
                          //   cardColor: cardColor,
                          //   borderColor: borderColor,
                          //   mutedColor: mutedColor,
                          //   onSurface: onSurface,
                          // ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),

                    // ──── Sender Stats Group ────
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'SENDER ACTIVITY',
                        style: Theme.of(context).textTheme.labelLarge!.copyWith(
                          fontSize: 11,
                          color: labelColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Row(
                      children: [
                        Expanded(
                          child: StatBadge(
                            label: 'Parcels Sent',
                            value: '14',
                            icon: Icons.card_travel,
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: StatBadge(
                            label: 'Money Saved',
                            value: '₹1,240',
                            icon: Icons.savings_outlined,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),

                    // ──── Traveller Stats Group ────
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'TRAVELLER ACTIVITY',
                        style: Theme.of(context).textTheme.labelLarge!.copyWith(
                          fontSize: 11,
                          color: labelColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: StatBadge(
                            label: 'Trips Completed',
                            value: '${user.totalTrips}',
                            icon: Icons.directions_bus_outlined,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatBadge(
                            label: 'Deliveries Made',
                            value: '${user.totalDeliveries}',
                            icon: Icons.check_circle_outline,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),

                    // ──── Settings Tiles ────

                    // Edit Profile
                    _buildSettingsTile(
                      context,
                      'Edit Profile Details',
                      Icons.edit_outlined,
                      cardColor: cardColor,
                      borderColor: borderColor,
                      iconColor: iconColor,
                      mutedColor: mutedColor,
                      onSurface: onSurface,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => EditProfileScreen(user: user),
                          ),
                        );
                      },
                    ),

                    // Payments Hub
                    _buildSettingsTile(
                      context,
                      'Payments & Payout Wallet',
                      Icons.wallet_outlined,
                      cardColor: cardColor,
                      borderColor: borderColor,
                      iconColor: iconColor,
                      mutedColor: mutedColor,
                      onSurface: onSurface,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const PaymentsHubScreen(),
                          ),
                        );
                      },
                    ),

                    // My Parcels
                    _buildSettingsTile(
                      context,
                      'My Parcels / Deliveries',
                      Icons.backpack_outlined,
                      cardColor: cardColor,
                      borderColor: borderColor,
                      iconColor: iconColor,
                      mutedColor: mutedColor,
                      onSurface: onSurface,
                      onTap: () => Navigator.of(context).pushNamed('/my-bookings'),
                    ),

                    // ──── Settings ────
                    _buildSettingsTile(
                      context,
                      'Settings',
                      Icons.settings_outlined,
                      cardColor: cardColor,
                      borderColor: borderColor,
                      iconColor: iconColor,
                      mutedColor: mutedColor,
                      onSurface: onSurface,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const SettingsScreen(),
                        ),
                      ),
                    ),

                    // Rate App
                    _buildSettingsTile(
                      context,
                      'Rate Parcel Mate App',
                      Icons.star_border,
                      cardColor: cardColor,
                      borderColor: borderColor,
                      iconColor: iconColor,
                      mutedColor: mutedColor,
                      onSurface: onSurface,
                      onTap: () => SnackBarUtils.showSuccess(
                        context,
                        'Thank you for rating Parcel Mate! ⭐⭐⭐⭐⭐',
                      ),
                    ),

                    // FAQ
                    _buildSettingsTile(
                      context,
                      'Support & Help FAQs',
                      Icons.help_outline,
                      cardColor: cardColor,
                      borderColor: borderColor,
                      iconColor: iconColor,
                      mutedColor: mutedColor,
                      onSurface: onSurface,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const SupportFaqScreen(),
                          ),
                        );
                      },
                    ),

                    // ──── LEGAL SECTION LABEL ────
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 4, bottom: 10),
                        child: Text(
                          'LEGAL',
                          style: Theme.of(context).textTheme.labelLarge!.copyWith(
                            fontSize: 11,
                            color: labelColor,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ),
                    ),

                    // Privacy Policy
                    _buildSettingsTile(
                      context,
                      'Privacy Policy',
                      Icons.privacy_tip_outlined,
                      cardColor: cardColor,
                      borderColor: borderColor,
                      iconColor: iconColor,
                      mutedColor: mutedColor,
                      onSurface: onSurface,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const LegalScreen(
                            type: LegalDocumentType.privacyPolicy,
                          ),
                        ),
                      ),
                    ),

                    // Terms & Conditions
                    _buildSettingsTile(
                      context,
                      'Terms & Conditions',
                      Icons.gavel_rounded,
                      cardColor: cardColor,
                      borderColor: borderColor,
                      iconColor: iconColor,
                      mutedColor: mutedColor,
                      onSurface: onSurface,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const LegalScreen(
                            type: LegalDocumentType.termsAndConditions,
                          ),
                        ),
                      ),
                    ),

                    Divider(color: borderColor, height: 40),

                    // Sign out
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Material(
                        color: cardColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: AppTheme.errorRed.withValues(alpha: 0.3)),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          leading: const Icon(Icons.logout, color: AppTheme.errorRed),
                          title: Text(
                            'Sign Out',
                            style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                              color: AppTheme.errorRed,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          onTap: () => context.read<AuthCubit>().signOut(),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }
            return const Center(child: Text('Please log in.'));
          },
        ),
      ),
    );
  }

  // ──── Helper Widgets ────

  Widget _buildUserMetadataCard(
    BuildContext context,
    String email,
    String pincode,
    String pan, {
    required Color cardColor,
    required Color borderColor,
    required Color mutedColor,
    required Color onSurface,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _metadataRow(context, 'Email Address', email.isNotEmpty ? email : 'Not provided', mutedColor: mutedColor, onSurface: onSurface),
          const SizedBox(height: 8),
          _metadataRow(context, 'Postal Pincode', pincode.isNotEmpty ? pincode : 'Not provided', mutedColor: mutedColor, onSurface: onSurface),
          const SizedBox(height: 8),
          _metadataRow(context, 'PAN Card Number', pan.isNotEmpty ? pan : 'Optional (Not added)', mutedColor: mutedColor, onSurface: onSurface),
        ],
      ),
    );
  }

  Widget _metadataRow(
    BuildContext context,
    String label,
    String value, {
    required Color mutedColor,
    required Color onSurface,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall!.copyWith(fontSize: 12, color: mutedColor)),
        Text(value, style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.bold, fontSize: 13, color: onSurface)),
      ],
    );
  }

  Widget _buildSettingsTile(
    BuildContext context,
    String title,
    IconData icon, {
    required Color cardColor,
    required Color borderColor,
    required Color iconColor,
    required Color mutedColor,
    required Color onSurface,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: Icon(icon, color: iconColor),
          title: Text(title, style: Theme.of(context).textTheme.bodyLarge!.copyWith(color: onSurface)),
          trailing: Icon(Icons.chevron_right, color: mutedColor),
          onTap: onTap,
        ),
      ),
    );
  }

}
