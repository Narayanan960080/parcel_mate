import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/widgets/stat_badge.dart';
import 'package:parcel_mate/features/auth/presentation/blocs/auth_cubit.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notificationsEnabled = true;
  String _selectedLanguage = 'English'; // 'English' | 'தமிழ்'

  void _showDummyPaymentMethods() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Payment Methods',
                style: AppTheme.titleStyle.copyWith(color: AppTheme.accentGold),
              ),
              const SizedBox(height: 20),
              _buildPaymentCardTile('HDFC Credit Card', '•••• •••• •••• 4321', Icons.credit_card),
              const SizedBox(height: 12),
              _buildPaymentCardTile('Google Pay / UPI', 'parcelmate@okaxis', Icons.account_balance_wallet_outlined),
              const SizedBox(height: 24),
              Text(
                'Parcel Mate Escrow Wallet',
                style: AppTheme.labelStyle,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primaryBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Escrow Balance (Locked)', style: AppTheme.bodyStyle.copyWith(fontSize: 13)),
                    Text('₹540.00', style: AppTheme.bodyStyle.copyWith(color: AppTheme.accentGold, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPaymentCardTile(String title, String subtitle, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.inputBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.accentGold),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(subtitle, style: AppTheme.captionStyle),
            ],
          ),
        ],
      ),
    );
  }

  void _showFaqDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Support & FAQ', style: AppTheme.titleStyle.copyWith(color: AppTheme.accentGold)),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('How does Escrow work?', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.accentBlue)),
              SizedBox(height: 4),
              Text('The sender pays the delivery charges upfront. We hold it securely. Once the receiver confirms using the correct OTP, the payment is instantly released to the traveller.', style: TextStyle(fontSize: 13, color: Colors.white70)),
              SizedBox(height: 16),
              Text('What if a parcel is lost?', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.accentBlue)),
              SizedBox(height: 4),
              Text('You can opt-in to parcel insurance (₹20) when booking, which covers damage or loss up to ₹5,000.', style: TextStyle(fontSize: 13, color: Colors.white70)),
              SizedBox(height: 16),
              Text('Support Hotline', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.accentBlue)),
              SizedBox(height: 4),
              Text('Email: support@parcelmate.in\nPhone: +91 800-PARCELMATE', style: TextStyle(fontSize: 13, color: Colors.white70)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close', style: TextStyle(color: AppTheme.accentGold)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                    // Avatar & Basic Info
                    Center(
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 46,
                            backgroundColor: AppTheme.accentGold.withOpacity(0.15),
                            child: Text(
                              user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                              style: AppTheme.displayStyle.copyWith(fontSize: 36),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            user.name,
                            style: AppTheme.titleStyle.copyWith(fontSize: 22),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '+91 ${user.phone}',
                            style: AppTheme.captionStyle.copyWith(fontSize: 14),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.location_on, size: 14, color: AppTheme.accentBlue),
                              const SizedBox(width: 4),
                              Text(
                                user.city,
                                style: AppTheme.captionStyle.copyWith(color: AppTheme.accentBlue),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.accentGold.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.star, color: AppTheme.accentGold, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  '${user.rating.toStringAsFixed(1)} Rating',
                                  style: AppTheme.captionStyle.copyWith(color: AppTheme.accentGold, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Sender Stats Group
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('SENDER ACTIVITY', style: AppTheme.labelStyle.copyWith(fontSize: 11, color: AppTheme.accentBlue)),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: const [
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
                    const SizedBox(height: 24),

                    // Traveller Stats Group
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('TRAVELLER ACTIVITY', style: AppTheme.labelStyle.copyWith(fontSize: 11, color: AppTheme.accentBlue)),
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
                    const SizedBox(height: 24),

                    // Menu Settings Tiles
                    _buildSettingsTile('My Parcels / Deliveries', Icons.backpack_outlined, () {
                      Navigator.of(context).pushNamed('/my-bookings');
                    }),
                    _buildSettingsTile('Payment Methods & Wallets', Icons.wallet_outlined, _showDummyPaymentMethods),
                    
                    // Notifications Toggle
                    _buildToggleTile('Receive Notifications', Icons.notifications_none, _notificationsEnabled, (val) {
                      setState(() => _notificationsEnabled = val);
                    }),

                    // Language Selector Dropdown
                    _buildDropdownLanguageTile(),

                    _buildSettingsTile('Rate Parcel Mate App', Icons.star_border, () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Thank you for rating Parcel Mate! ⭐⭐⭐⭐⭐'), backgroundColor: AppTheme.accentGreen),
                      );
                    }),
                    _buildSettingsTile('Support & Help FAQs', Icons.help_outline, _showFaqDialog),
                    
                    const Divider(color: AppTheme.borderColor, height: 40),
                    
                    // Sign out
                    ListTile(
                      leading: const Icon(Icons.logout, color: AppTheme.errorRed),
                      title: Text(
                        'Sign Out',
                        style: AppTheme.bodyStyle.copyWith(color: AppTheme.errorRed, fontWeight: FontWeight.bold),
                      ),
                      onTap: () {
                        context.read<AuthCubit>().signOut();
                      },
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

  Widget _buildSettingsTile(String title, IconData icon, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: ListTile(
        leading: Icon(icon, color: AppTheme.accentBlue),
        title: Text(title, style: AppTheme.bodyStyle),
        trailing: const Icon(Icons.chevron_right, color: AppTheme.mutedText),
        onTap: onTap,
      ),
    );
  }

  Widget _buildToggleTile(String title, IconData icon, bool val, Function(bool) onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: SwitchListTile.adaptive(
        secondary: Icon(icon, color: AppTheme.accentBlue),
        title: Text(title, style: AppTheme.bodyStyle),
        value: val,
        activeColor: AppTheme.accentGold,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildDropdownLanguageTile() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.language, color: AppTheme.accentBlue),
              const SizedBox(width: 16),
              Text('Language preference', style: AppTheme.bodyStyle),
            ],
          ),
          DropdownButton<String>(
            value: _selectedLanguage,
            dropdownColor: AppTheme.cardBg,
            underline: const SizedBox(),
            icon: const Icon(Icons.arrow_drop_down, color: AppTheme.accentGold),
            style: AppTheme.bodyStyle.copyWith(color: AppTheme.accentGold, fontWeight: FontWeight.bold),
            items: const [
              DropdownMenuItem(value: 'English', child: Text('English')),
              DropdownMenuItem(value: 'தமிழ்', child: Text('தமிழ்')),
            ],
            onChanged: (val) {
              if (val != null) {
                setState(() => _selectedLanguage = val);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Language preference set to $val'), backgroundColor: AppTheme.accentGreen),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
